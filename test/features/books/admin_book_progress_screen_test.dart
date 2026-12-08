import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';
import 'package:madrasa_soffa/features/books/presentation/screens/admin_book_progress_screen.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/domain/repositories/class_repository.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/add_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/check_class_has_students.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/delete_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/get_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/seed_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/update_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/repositories/subject_repository.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/add_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/delete_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/get_subjects.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/update_subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/providers/lesson_provider.dart';

class MockClassRepository implements ClassRepository {
  final List<MadrasaClass> classes;
  MockClassRepository(this.classes);

  @override
  Future<List<MadrasaClass>> getClasses() async => classes;
  @override
  Future<void> addClass(MadrasaClass madrasaClass) async {}
  @override
  Future<void> updateClass(MadrasaClass madrasaClass) async {}
  @override
  Future<void> deleteClass(String classId) async {}
  @override
  Future<void> seedClasses() async {}
  @override
  Future<bool> hasStudentsInClass(String classId) async => false;
}

class MockStudentRepository implements StudentRepository {
  final List<Student> students;
  MockStudentRepository(this.students);

  @override
  Future<List<Student>> getStudents() async => students;
  @override
  Future<List<Student>> getStudentsByClassId(String classId) async =>
      students.where((s) => s.classId == classId).toList();
  @override
  Future<Student> getStudentById(String id) async =>
      students.firstWhere((s) => s.id == id);
  @override
  Future<void> addStudent(Student student) async {}
  @override
  Future<void> updateStudent(Student student) async {}
  @override
  Future<void> deleteStudent(String studentId) async {}
  @override
  Future<void> createStudentWithAccount({
    required Student student,
    required String email,
    required String password,
  }) async {}
  @override
  Future<List<Student>> getPendingStudents() async => [];
  @override
  Future<void> approveStudentAccount({
    required Student student,
    required String password,
  }) async {}
}

class MockSubjectRepository implements SubjectRepository {
  final List<Subject> subjects;
  MockSubjectRepository(this.subjects);

  @override
  Future<List<Subject>> getSubjects() async => subjects;
  @override
  Future<Subject> getSubjectById(String id) async =>
      subjects.firstWhere((s) => s.id == id);
  @override
  Future<void> addSubject(Subject subject) async {}
  @override
  Future<void> updateSubject(Subject subject) async {}
  @override
  Future<void> deleteSubject(String id) async {}
}

void main() {
  final testClasses = [
    MadrasaClass(
      id: 'class_1',
      nameEn: 'Class 1',
      nameUr: 'کلاس اول',
      nameAr: 'الفصل الأول',
      sortOrder: 1,
      createdAt: DateTime.now(),
    ),
  ];

  final testStudents = [
    Student(
      id: 'student_1',
      name: 'Ahmad Raza',
      fatherName: 'Muhammad Raza',
      classId: 'class_1',
      rollNumber: '001',
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Student(
      id: 'student_2',
      name: 'Hassan Ali',
      fatherName: 'Ali Raza',
      classId: 'class_1',
      rollNumber: '002',
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  final testSubjects = [
    Subject(
      id: 'subject_1',
      nameEn: 'Quran & Tajweed',
      nameUr: 'قرآن و تجوید',
      nameAr: 'القرآن والتجويد',
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Subject(
      id: 'subject_2',
      nameEn: 'Islamic Studies',
      nameUr: 'اسلامیات',
      nameAr: 'الدراسات الإسلامية',
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  Widget createTestWidget({Locale locale = const Locale('en')}) {
    final classRepo = MockClassRepository(testClasses);
    final studentRepo = MockStudentRepository(testStudents);
    final subjectRepo = MockSubjectRepository(testSubjects);

    final classProvider = MadrasaClassProvider(
      getClassesUseCase: GetClasses(classRepo),
      seedClassesUseCase: SeedClasses(classRepo),
      addClassUseCase: AddClass(classRepo),
      updateClassUseCase: UpdateClass(classRepo),
      deleteClassUseCase: DeleteClass(classRepo),
      checkClassHasStudentsUseCase: CheckClassHasStudents(classRepo),
    );

    final studentProvider = StudentProvider(
      getStudents: GetStudents(studentRepo),
      getStudentsByClassId: GetStudentsByClassId(studentRepo),
      addStudent: AddStudent(studentRepo),
      updateStudent: UpdateStudent(studentRepo),
      deleteStudent: DeleteStudent(studentRepo),
      createStudentWithAccount: CreateStudentWithAccount(studentRepo),
    );

    final subjectProvider = SubjectProvider(
      getSubjects: GetSubjects(subjectRepo),
      addSubject: AddSubject(subjectRepo),
      updateSubject: UpdateSubject(subjectRepo),
      deleteSubject: DeleteSubject(subjectRepo),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MadrasaClassProvider>.value(value: classProvider),
        ChangeNotifierProvider<StudentProvider>.value(value: studentProvider),
        ChangeNotifierProvider<SubjectProvider>.value(value: subjectProvider),
        ChangeNotifierProvider<LessonProvider>(create: (_) => LessonProvider()),
        ChangeNotifierProvider<BookProgressProvider>(create: (_) => BookProgressProvider()),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('ur'),
          Locale('ar'),
        ],
        home: const AdminBookProgressScreen(),
      ),
    );
  }

  group('AdminBookProgressScreen Widget Tests', () {
    testWidgets('Renders screen title, tabs, and filters in English', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('Book Progress Management'), findsOneWidget);
      expect(find.text('Progress Overview'), findsOneWidget);
      expect(find.text('Student Progress'), findsOneWidget);
      expect(find.text('Class 1'), findsOneWidget);
      expect(find.text('All Sections'), findsOneWidget);
      expect(find.text('Book-wise Progress'), findsOneWidget);
      expect(find.text('Quran & Tajweed'), findsOneWidget);
      expect(find.text('Islamic Studies'), findsOneWidget);
    });

    testWidgets('Switches to Student Progress tab and shows enrolled students', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // Tap on Student Progress tab
      await tester.tap(find.text('Student Progress'));
      await tester.pumpAndSettle();

      expect(find.text('Ahmad Raza'), findsOneWidget);
      expect(find.text('Hassan Ali'), findsOneWidget);
      expect(find.text('Roll #001 • Muhammad Raza'), findsOneWidget);
      expect(find.text('Roll #002 • Ali Raza'), findsOneWidget);
    });

    testWidgets('Search input filters student list correctly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Student Progress'));
      await tester.pumpAndSettle();

      // Enter search query
      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'Hassan');
      await tester.pumpAndSettle();

      expect(find.text('Hassan Ali'), findsOneWidget);
      expect(find.text('Ahmad Raza'), findsNothing);

      // Clear search
      await tester.enterText(searchField, '');
      await tester.pumpAndSettle();

      expect(find.text('Hassan Ali'), findsOneWidget);
      expect(find.text('Ahmad Raza'), findsOneWidget);
    });

    testWidgets('Tapping a student opens student progress details modal', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Student Progress'));
      await tester.pumpAndSettle();

      // Tap on Ahmad Raza card
      await tester.tap(find.text('Ahmad Raza'));
      await tester.pumpAndSettle();

      expect(find.text('Student Progress Details'), findsOneWidget);
      expect(find.text('Class 1 • Roll #001'), findsOneWidget);
      expect(find.text('Lesson breakdown not yet recorded'), findsWidgets);
    });

    testWidgets('Renders properly in Urdu (RTL)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('ur')));
      await tester.pumpAndSettle();

      expect(find.text('کتاب کی پیشرفت کا انتظام'), findsOneWidget);
      expect(find.text('پیشرفت کا جائزہ'), findsOneWidget);
      expect(find.text('طلباء کی پیشرفت'), findsOneWidget);
      expect(find.text('کلاس اول'), findsOneWidget);
      expect(find.text('تمام سیکشنز'), findsOneWidget);
      expect(find.text('کتاب وار پیشرفت'), findsOneWidget);
      expect(find.text('قرآن و تجوید'), findsOneWidget);
    });

    testWidgets('Renders properly in Arabic (RTL)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createTestWidget(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(find.text('إدارة تقدم الكتب'), findsOneWidget);
      expect(find.text('نظرة عامة على التقدم'), findsOneWidget);
      expect(find.text('تقدم الطلاب'), findsOneWidget);
      expect(find.text('الفصل الأول'), findsOneWidget);
      expect(find.text('جميع الأقسام'), findsOneWidget);
      expect(find.text('التقدم حسب الكتاب'), findsOneWidget);
      expect(find.text('القرآن والتجويد'), findsOneWidget);
    });
  });
}
