import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/domain/repositories/class_repository.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/add_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/check_class_has_students.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/delete_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/get_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/seed_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/update_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/fees/presentation/screens/admin_fees_screen.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/approve_student_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_pending_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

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
    MadrasaClass(
      id: 'class_2',
      nameEn: 'Class 2',
      nameUr: 'کلاس دوم',
      nameAr: 'الفصل الثاني',
      sortOrder: 2,
      createdAt: DateTime.now(),
    ),
  ];

  final testStudents = [
    Student(
      id: '1',
      name: 'Muhammad Abdullah',
      fatherName: 'Rashid Khan',
      classId: 'class_1',
      rollNumber: '101',
      isActive: true,
      createdAt: DateTime.now(),
    ),
    Student(
      id: '2',
      name: 'Zain Ul Abideen',
      fatherName: 'Akhtar Ali',
      classId: 'class_1',
      rollNumber: '102',
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  Widget createTestWidget({
    Locale locale = const Locale('en'),
    AdminFeeProvider? customAdminFeeProvider,
  }) {
    final classRepo = MockClassRepository(testClasses);
    final studentRepo = MockStudentRepository(testStudents);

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
      getPendingStudents: GetPendingStudents(studentRepo),
      approveStudentAccount: ApproveStudentAccount(studentRepo),
    );

    final adminFeeProvider = customAdminFeeProvider ?? AdminFeeProvider();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MadrasaClassProvider>.value(value: classProvider),
        ChangeNotifierProvider<StudentProvider>.value(value: studentProvider),
        ChangeNotifierProvider<AdminFeeProvider>.value(value: adminFeeProvider),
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
        home: const AdminFeesScreen(),
      ),
    );
  }

  group('AdminFeesScreen Widget Tests', () {
    testWidgets('renders screen in English with tabs and KPI summary', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Check AppBar title
      expect(find.text('Fees Management'), findsOneWidget);

      // Check Tabs
      expect(find.text('Fee Overview'), findsOneWidget);
      expect(find.text('Student Fees'), findsOneWidget);

      // Check Class selection dropdown
      expect(find.text('Class 1'), findsWidgets);

      // Check KPI Summary cards
      expect(find.text('Total Students'), findsOneWidget);
      expect(find.text('Total Fees'), findsOneWidget);
      expect(find.text('Paid Amount'), findsOneWidget);
      expect(find.text('Remaining Amount'), findsOneWidget);
    });

    testWidgets('renders screen in Urdu with RTL layout and localized text', (tester) async {
      await tester.pumpWidget(createTestWidget(locale: const Locale('ur')));
      await tester.pumpAndSettle();

      // Check AppBar title in Urdu
      expect(find.text('فیس کا انتظام'), findsOneWidget);

      // Check Tabs in Urdu
      expect(find.text('فیس کا جائزہ'), findsOneWidget);
      expect(find.text('طلباء کی فیس'), findsOneWidget);

      // Check KPI metric titles in Urdu
      expect(find.text('کل طلباء'), findsOneWidget);
      expect(find.text('کل فیس'), findsOneWidget);
      expect(find.text('ادا شدہ رقم'), findsOneWidget);
      expect(find.text('باقی رقم'), findsOneWidget);

      // Verify RTL directionality
      final textDirection = Directionality.of(tester.element(find.byType(AdminFeesScreen)));
      expect(textDirection, TextDirection.rtl);
    });

    testWidgets('renders screen in Arabic with RTL layout and localized text', (tester) async {
      await tester.pumpWidget(createTestWidget(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      // Check AppBar title in Arabic
      expect(find.text('إدارة الرسوم'), findsOneWidget);

      // Check Tabs in Arabic
      expect(find.text('نظرة عامة على الرسوم'), findsOneWidget);
      expect(find.text('رسوم الطلاب'), findsOneWidget);

      // Check KPI metric titles in Arabic
      expect(find.text('إجمالي الطلاب'), findsOneWidget);
      expect(find.text('إجمالي الرسوم'), findsOneWidget);
      expect(find.text('المبلغ المدفوع'), findsOneWidget);
      expect(find.text('المبلغ المتبقي'), findsOneWidget);

      // Verify RTL directionality
      final textDirection = Directionality.of(tester.element(find.byType(AdminFeesScreen)));
      expect(textDirection, TextDirection.rtl);
    });

    testWidgets('switches to Student Fees tab, displays student list, and filters via search', (tester) async {
      final customProvider = AdminFeeProvider();
      customProvider.computeFees(
        classId: 'class_1',
        students: testStudents,
        classFeeStructure: {'class_1': 1500.0},
      );

      await tester.pumpWidget(createTestWidget(customAdminFeeProvider: customProvider));
      await tester.pumpAndSettle();

      // Switch to Student Fees Tab
      await tester.tap(find.text('Student Fees'));
      await tester.pumpAndSettle();

      // Check Search bar prompt
      expect(find.text('Search by student name or roll number...'), findsOneWidget);

      // Check both students appear
      expect(find.text('Muhammad Abdullah'), findsOneWidget);
      expect(find.text('Zain Ul Abideen'), findsOneWidget);

      // Enter search query
      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, 'Abdullah');
      await tester.pumpAndSettle();

      // Only Abdullah should be visible
      expect(find.text('Muhammad Abdullah'), findsOneWidget);
      expect(find.text('Zain Ul Abideen'), findsNothing);

      // Clear search query
      await tester.enterText(searchField, '');
      await tester.pumpAndSettle();

      expect(find.text('Muhammad Abdullah'), findsOneWidget);
      expect(find.text('Zain Ul Abideen'), findsOneWidget);
    });

    testWidgets('tapping student card opens student fee details modal', (tester) async {
      final customProvider = AdminFeeProvider();
      customProvider.computeFees(
        classId: 'class_1',
        students: testStudents,
        classFeeStructure: {'class_1': 2000.0},
      );

      await tester.pumpWidget(createTestWidget(customAdminFeeProvider: customProvider));
      await tester.pumpAndSettle();

      // Switch to Student Fees Tab
      await tester.tap(find.text('Student Fees'));
      await tester.pumpAndSettle();

      // Tap on Muhammad Abdullah's card
      await tester.tap(find.text('Muhammad Abdullah'));
      await tester.pumpAndSettle();

      // Bottom sheet details should be visible
      expect(find.text('Student Fee Details'), findsOneWidget);
      expect(find.textContaining('Rashid Khan'), findsWidgets); // Father name
      expect(find.textContaining('101'), findsWidgets); // Roll number
    });

    testWidgets('displays not set status safely when no fee structure is recorded', (tester) async {
      final customProvider = AdminFeeProvider();
      customProvider.computeFees(
        classId: 'class_1',
        students: testStudents,
        // No fee structure
      );

      await tester.pumpWidget(createTestWidget(customAdminFeeProvider: customProvider));
      await tester.pumpAndSettle();

      // Overview should show Not Set for Total Fees
      expect(find.text('Not Set'), findsWidgets);
      expect(find.text('Fee structure not set for this student'), findsWidgets);
    });

    testWidgets('works on narrow screen layout (320x640) without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Fees Management'), findsOneWidget);
      expect(find.text('Fee Overview'), findsOneWidget);
    });
  });
}
