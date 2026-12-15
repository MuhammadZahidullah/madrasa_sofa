import 'package:flutter/foundation.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../institutions/domain/entities/institution.dart';
import '../../../institutions/domain/usecases/get_institution_by_id.dart';
import '../../../students/domain/entities/student.dart';
import '../../../subjects/domain/usecases/get_subjects.dart';
import '../../../teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/student_book_progress_report.dart';
import '../../domain/usecases/get_student_progress_strict.dart';

enum StudentBookProgressReportError {
  /// Student has no class; progress is stored per class.
  noClass,

  /// Current user is not an active admin or teacher.
  notAuthorized,

  /// Teacher has no active assignment (book) in the student's class.
  noAssignedBooks,

  /// The user's institution document could not be read.
  institutionUnavailable,

  /// Progress, subjects or assignments could not be loaded.
  loadFailed,
}

/// Loads one student's book/lesson progress report.
///
/// Access is institution-scoped and enforced by Firestore rules; the queries
/// are shaped so the rules can authorize them:
/// - Admin: progress for the student in their class.
/// - Teacher: one query per subject the teacher is actively assigned to in the
///   student's class (the read rule requires an authorized class + subject).
///   Other teachers' books are not requested.
/// All progress reads are server-only and throw on failure, so a failed read
/// is reported as an error rather than as "no progress".
class StudentBookProgressReportProvider extends ChangeNotifier {
  final GetStudentProgressStrict _getStudentProgress;
  final GetSubjects _getSubjects;
  final GetAssignmentsByTeacher _getAssignmentsByTeacher;
  final GetInstitutionById _getInstitutionById;
  final String? Function() _institutionIdResolver;
  final AppUser? Function() _currentUserResolver;

  StudentBookProgressReportProvider({
    required GetStudentProgressStrict getStudentProgress,
    required GetSubjects getSubjects,
    required GetAssignmentsByTeacher getAssignmentsByTeacher,
    required GetInstitutionById getInstitutionById,
    required String? Function() institutionIdResolver,
    required AppUser? Function() currentUserResolver,
  })  : _getStudentProgress = getStudentProgress,
        _getSubjects = getSubjects,
        _getAssignmentsByTeacher = getAssignmentsByTeacher,
        _getInstitutionById = getInstitutionById,
        _institutionIdResolver = institutionIdResolver,
        _currentUserResolver = currentUserResolver;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StudentBookProgressReportError? _error;
  StudentBookProgressReportError? get error => _error;

  StudentBookProgressReport? _report;
  StudentBookProgressReport? get report => _report;

  int _requestId = 0;

  Future<void> loadReport({
    required Student student,
    required String className,
  }) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _error = null;
    _report = null;
    notifyListeners();

    StudentBookProgressReport? result;
    StudentBookProgressReportError? error;
    try {
      final user = _currentUserResolver();
      final institutionId = _institutionIdResolver()?.trim();
      final teacherId = user?.teacherId?.trim();
      final isAdmin = user != null && user.isActive && user.isAdmin;
      final isTeacher = user != null &&
          user.isActive &&
          user.isTeacher &&
          teacherId != null &&
          teacherId.isNotEmpty;

      if (!isAdmin && !isTeacher) {
        error = StudentBookProgressReportError.notAuthorized;
      } else if (student.classId.trim().isEmpty) {
        error = StudentBookProgressReportError.noClass;
      } else if (institutionId == null ||
          institutionId.isEmpty ||
          (student.institutionId != null &&
              student.institutionId!.isNotEmpty &&
              student.institutionId != institutionId)) {
        error = StudentBookProgressReportError.institutionUnavailable;
      } else {
        final institution = await _loadInstitution(institutionId);
        if (institution == null) {
          error = StudentBookProgressReportError.institutionUnavailable;
        } else {
          List<LessonProgress>? records;
          if (isAdmin) {
            records = await _getStudentProgress.execute(
              classId: student.classId,
              studentId: student.id,
            );
          } else {
            final assignments =
                await _getAssignmentsByTeacher.execute(teacherId!);
            final subjectIds = assignments
                .where((a) =>
                    a.isActive &&
                    a.classId == student.classId &&
                    a.subjectId.trim().isNotEmpty)
                .map((a) => a.subjectId)
                .toSet();
            if (subjectIds.isEmpty) {
              error = StudentBookProgressReportError.noAssignedBooks;
            } else {
              final perSubject = await Future.wait(subjectIds.map(
                (subjectId) => _getStudentProgress.execute(
                  classId: student.classId,
                  studentId: student.id,
                  subjectId: subjectId,
                ),
              ));
              records = [for (final list in perSubject) ...list]
                  .where((r) => subjectIds.contains(r.subjectId))
                  .toList();
            }
          }

          if (records != null) {
            final subjects = await _getSubjects.execute();
            result = StudentBookProgressReport.build(
              institution: institution,
              student: student,
              className: className,
              records: records,
              subjects: subjects,
              limitedToTeacherBooks: !isAdmin,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('[StudentBookProgressReportProvider] load failed: $e');
      error = StudentBookProgressReportError.loadFailed;
      result = null;
    }

    if (requestId != _requestId) return; // superseded
    _report = result;
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  Future<Institution?> _loadInstitution(String institutionId) async {
    try {
      return await _getInstitutionById.execute(institutionId);
    } catch (e) {
      debugPrint('[StudentBookProgressReportProvider] institution read failed: $e');
      return null;
    }
  }
}
