import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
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
import 'package:madrasa_soffa/features/results/presentation/screens/teacher/enter_marks_screen.dart';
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

class MockStudentProvider extends ChangeNotifier implements StudentProvider {
  final List<Student> _students;
  MockStudentProvider(this._students);

  @override
  List<Student> get students => _students;

  @override
  bool get isLoading => false;

  @override
  String? get error => null;

  @override
  Future<void> fetchStudentsByClassId(String classId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('EnterMarksScreen layout on narrow screen width 320px', (tester) async {
    final exam = Exam(
      id: 'exam_midterm_2026',
      nameEn: 'Midterm Examination 2026 - Very Long Name For Academic Session',
      nameUr: 'سہ ماہی امتحان ۲۰۲۶ برائے تعلیمی سال - انتہائی طویل عنوان',
      nameAr: 'امتحان منتصف العام الدراسي',
      examType: 'Midterm',
      academicYear: '2026-2027',
      startDate: DateTime(2026, 3, 1),
      endDate: DateTime(2026, 3, 10),
      totalMarks: 100,
      passingMarks: 40,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );

    final madrasaClass = MadrasaClass(
      id: 'class_3',
      nameEn: 'Class 3rd (Section A)',
      nameUr: 'درجہ سوم (الف)',
      nameAr: 'الصف الثالث',
      sortOrder: 3,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );

    final subject = Subject(
      id: 'fiqa',
      nameEn: 'Fiqa & Islamic Jurisprudence',
      nameUr: 'فقہ و اصول فقہ اسلامی جامع',
      nameAr: 'الفقه الإسلامي',
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );

    final student = Student(
      id: 'student_ali_doc',
      name: 'Muhammad Ali Ahmad Khan',
      fatherName: 'Hafiz Muhammad Ahmad',
      classId: 'class_3',
      rollNumber: '101-A',
      phone: '',
      address: '',
      isActive: true,
      accountStatus: 'active',
      createdAt: DateTime(2026, 1, 1),
    );

    final examRepo = MockExamRepository([exam]);
    final examProvider = ExamProvider(
      getExams: GetExams(examRepo),
      addExam: AddExam(examRepo),
      updateExam: UpdateExam(examRepo),
      deleteExam: DeleteExam(examRepo),
    );

    final marksRepo = MockMarksRepository([]);
    final marksProvider = MarksProvider(
      getMarksForClassSubjectExam: GetMarksForClassSubjectExam(marksRepo),
      getMarksForStudent: GetMarksForStudent(marksRepo),
      getMarksForClassAndExam: GetMarksForClassAndExam(marksRepo),
      saveMarks: SaveMarks(marksRepo),
    );

    final studentProvider = MockStudentProvider([student]);

    // Test on narrow screen: 320
    tester.view.physicalSize = const Size(320.0, 700.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ExamProvider>.value(value: examProvider),
          ChangeNotifierProvider<MarksProvider>.value(value: marksProvider),
          ChangeNotifierProvider<StudentProvider>.value(value: studentProvider),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ur'),
          home: EnterMarksScreen(
            madrasaClass: madrasaClass,
            subject: subject,
            teacherId: 'teacher_naveed_doc',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('درجہ سوم (الف)'), findsOneWidget);

    // Enter marks to show evaluation badge
    final marksField = find.byType(TextField).first;
    await tester.enterText(marksField, '88');
    await tester.pumpAndSettle();

    // Verify evaluation grade badge appears
    expect(find.textContaining('88.0%'), findsOneWidget);

    // Tap dropdown to open menu items
    await tester.tap(find.byType(DropdownButtonFormField<Exam>));
    await tester.pumpAndSettle();
  });
}
