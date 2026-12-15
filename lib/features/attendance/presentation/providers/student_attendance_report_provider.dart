import 'package:flutter/foundation.dart';
import '../../../calendar/domain/entities/academic_calendar.dart';
import '../../../calendar/domain/repositories/calendar_repository.dart';
import '../../../institutions/domain/entities/institution.dart';
import '../../../institutions/domain/usecases/get_institution_by_id.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/student_attendance_report.dart';
import '../../domain/services/smart_attendance_calculator.dart';
import '../../domain/usecases/get_attendance_for_class_and_date_range.dart';

enum StudentAttendanceReportError {
  /// Student has no class, so no class-scoped attendance query is possible.
  noClass,

  /// The current user's institution document could not be read.
  institutionUnavailable,

  /// Attendance (or another required read) failed.
  loadFailed,
}

/// Loads the data for a single student's attendance PDF report.
///
/// Attendance is read with the strict (server-only, throwing) class +
/// date-range query, so a failed read becomes [StudentAttendanceReportError.loadFailed]
/// instead of an empty report. The class-scoped query is
/// the query shape Firestore rules allow for both admins (same institution)
/// and teachers (authorized class via teacherClassAccess).
class StudentAttendanceReportProvider extends ChangeNotifier {
  final GetAttendanceForClassAndDateRangeStrict _getAttendanceForClassAndDateRange;
  final GetInstitutionById _getInstitutionById;
  final CalendarRepository? _calendarRepository;
  final String? Function() _institutionIdResolver;

  StudentAttendanceReportProvider({
    required GetAttendanceForClassAndDateRangeStrict getAttendanceForClassAndDateRange,
    required GetInstitutionById getInstitutionById,
    required String? Function() institutionIdResolver,
    CalendarRepository? calendarRepository,
  })  : _getAttendanceForClassAndDateRange = getAttendanceForClassAndDateRange,
        _getInstitutionById = getInstitutionById,
        _institutionIdResolver = institutionIdResolver,
        _calendarRepository = calendarRepository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StudentAttendanceReportError? _error;
  StudentAttendanceReportError? get error => _error;

  StudentAttendanceReport? _report;
  StudentAttendanceReport? get report => _report;

  int _requestId = 0;

  void clear() {
    _requestId++;
    _isLoading = false;
    _error = null;
    _report = null;
    notifyListeners();
  }

  Future<void> loadReport({
    required Student student,
    required String className,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _error = null;
    _report = null;
    notifyListeners();

    StudentAttendanceReport? result;
    StudentAttendanceReportError? error;
    try {
      final institutionId = _institutionIdResolver()?.trim();
      if (student.classId.trim().isEmpty) {
        error = StudentAttendanceReportError.noClass;
      } else if (institutionId == null || institutionId.isEmpty) {
        error = StudentAttendanceReportError.institutionUnavailable;
      } else {
        final institution = await _loadInstitution(institutionId);
        if (institution == null) {
          error = StudentAttendanceReportError.institutionUnavailable;
        } else {
          final calendar = await _resolveCalendar();
          final records = await _getAttendanceForClassAndDateRange.execute(
            student.classId,
            SmartAttendanceCalculator.formatDateKey(startDate),
            SmartAttendanceCalculator.formatDateKey(endDate),
          );
          result = StudentAttendanceReport.build(
            institution: institution,
            student: student,
            className: className,
            startDate: startDate,
            endDate: endDate,
            records: records,
            calendar: calendar,
          );
        }
      }
    } catch (e) {
      debugPrint('[StudentAttendanceReportProvider] load failed: $e');
      error = StudentAttendanceReportError.loadFailed;
    }

    if (requestId != _requestId) return; // superseded by a newer request
    _report = result;
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  Future<Institution?> _loadInstitution(String institutionId) async {
    try {
      return await _getInstitutionById.execute(institutionId);
    } catch (e) {
      debugPrint('[StudentAttendanceReportProvider] institution read failed: $e');
      return null;
    }
  }

  Future<AcademicCalendar> _resolveCalendar() async {
    if (_calendarRepository == null) {
      return SmartAttendanceCalculator.defaultFallbackCalendar;
    }
    try {
      return await _calendarRepository.getCalendar();
    } catch (e) {
      debugPrint('[StudentAttendanceReportProvider] calendar fallback: $e');
      return SmartAttendanceCalculator.defaultFallbackCalendar;
    }
  }
}
