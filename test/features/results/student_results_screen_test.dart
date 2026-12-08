import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/repositories/subject_repository.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/add_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/delete_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/get_subjects.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/update_subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/features/results/domain/entities/exam.dart';
import 'package:madrasa_soffa/features/results/domain/entities/mark.dart';
import 'package:madrasa_soffa/features/results/domain/repositories/exam_repository.dart';
import 'package:madrasa_soffa/features/results/domain/repositories/marks_repository.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/add_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/delete_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_exams.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_and_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_subject_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_student.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/save_marks.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/update_exam.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/exam_provider.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/marks_provider.dart';
import 'package:madrasa_soffa/features/results/presentation/screens/student/student_results_screen.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class MockExamRepository implements ExamRepository {
  final List<Exam> exams;
  MockExamRepository(this.exams);

  @override
  Future<List<Exam>> getExams({bool onlyActive = false}) async => exams;
  @override
  Future<Exam?> getExamById(String id) async => exams.firstWhere((e) => e.id == id);
  @override
  Future<void> addExam(Exam exam) async {}
  @override
  Future<void> updateExam(Exam exam) async {}
  @override
  Future<void> deleteExam(String id) async {}
}

class MockSubjectRepository implements SubjectRepository {
  final List<Subject> subjects;
  MockSubjectRepository(this.subjects);

  @override
  Future<List<Subject>> getSubjects() async => subjects;
  @override
  Future<Subject> getSubjectById(String id) async => subjects.firstWhere((s) => s.id == id);
  @override
  Future<void> addSubject(Subject subject) async {}
  @override
  Future<void> updateSubject(Subject subject) async {}
  @override
  Future<void> deleteSubject(String id) async {}
}

class MockMarksRepository implements MarksRepository {
  final List<Mark> marks;
  MockMarksRepository(this.marks);

  @override
  Future<List<Mark>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  }) async => marks;

  @override
  Future<List<Mark>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  }) async => marks;

  @override
  Future<List<Mark>> getMarksForStudent(String studentId) async => marks;

  @override
  Future<void> saveMarks(List<Mark> marksToSave) async {}
}

class MockAuthProvider extends ChangeNotifier implements AuthProvider {
  final AppUser? _appUser;
  MockAuthProvider(this._appUser);

  @override
  AppUser? get appUser => _appUser;

  @override
  bool get isLoading => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('StudentResultsScreen layout does not overflow on narrow 320px screen', (tester) async {
    final exam = Exam(
      id: 'exam_term1',
      nameEn: '1term',
      nameUr: 'پہلی سہ ماہی',
      nameAr: 'الفترة الأولى',
      examType: 'Term 1',
      academicYear: '2026-2027',
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 3, 10),
      totalMarks: 100,
      passingMarks: 40,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );

    final subject = Subject(
      id: 'subject_fiqa',
      nameEn: 'fiqa',
      nameUr: 'فقہ',
      nameAr: 'فقه',
      createdAt: DateTime(2026, 1, 1),
    );

    final mark = Mark(
      id: 'mark_student1_fiqa_term1',
      studentId: 'student_123',
      examId: 'exam_term1',
      subjectId: 'subject_fiqa',
      classId: 'class_3',
      teacherId: 'teacher_1',
      obtainedMarks: 80,
      totalMarks: 100,
      isAbsent: false,
      createdAt: DateTime(2026, 3, 15),
      updatedAt: DateTime(2026, 3, 15),
    );

    final appUser = AppUser(
      uid: 'user_123',
      name: 'Test Student',
      email: 'student@example.com',
      role: 'student',
      isActive: true,
      studentId: 'student_123',
      classId: 'class_3',
    );

    final examRepo = MockExamRepository([exam]);
    final subjectRepo = MockSubjectRepository([subject]);
    final marksRepo = MockMarksRepository([mark]);

    final examProvider = ExamProvider(
      getExams: GetExams(examRepo),
      addExam: AddExam(examRepo),
      updateExam: UpdateExam(examRepo),
      deleteExam: DeleteExam(examRepo),
    );

    final subjectProvider = SubjectProvider(
      getSubjects: GetSubjects(subjectRepo),
      addSubject: AddSubject(subjectRepo),
      updateSubject: UpdateSubject(subjectRepo),
      deleteSubject: DeleteSubject(subjectRepo),
    );

    final marksProvider = MarksProvider(
      getMarksForClassSubjectExam: GetMarksForClassSubjectExam(marksRepo),
      getMarksForClassAndExam: GetMarksForClassAndExam(marksRepo),
      getMarksForStudent: GetMarksForStudent(marksRepo),
      saveMarks: SaveMarks(marksRepo),
    );

    final authProvider = MockAuthProvider(appUser);

    // Set screen size to 320x640 (very narrow phone)
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<ExamProvider>.value(value: examProvider),
          ChangeNotifierProvider<SubjectProvider>.value(value: subjectProvider),
          ChangeNotifierProvider<MarksProvider>.value(value: marksProvider),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudentResultsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify no RenderFlex overflow exception
    expect(tester.takeException(), isNull);

    // Verify key content is displayed
    expect(find.text('fiqa'), findsOneWidget);
    expect(find.text('Passed'), findsWidgets);
    expect(find.text('80 / 100'), findsWidgets);
    expect(find.text('80.0%'), findsWidgets);
    expect(find.text('A'), findsWidgets);
  });
}
