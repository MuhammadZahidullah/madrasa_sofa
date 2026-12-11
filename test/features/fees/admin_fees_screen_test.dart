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
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/repositories/fee_repository.dart';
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

class _FakeFeeRepo implements FeeRepository {
  final List<FeeCategory> categories;
  final List<FeeStructure> structures;
  final List<FeePayment> payments;

  _FakeFeeRepo({
    required this.categories,
    required this.structures,
    required this.payments,
  });

  @override
  Future<List<FeeCategory>> getFeeCategories() async => categories;

  @override
  Future<List<FeeStructure>> getFeeStructures({String? classId}) async {
    if (classId != null && classId.isNotEmpty) {
      return structures.where((s) => s.classId == classId).toList();
    }
    return structures;
  }

  @override
  Future<List<StudentFeeOverride>> getStudentFeeOverrides({
    String? studentId,
  }) async =>
      const [];

  @override
  Future<List<FeePayment>> getPaymentsByClassId(String classId) async {
    return payments.where((p) => p.classId == classId).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('Zain Ul Abideen'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 250));
      await tester.pumpAndSettle();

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
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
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

    testWidgets('Student Fees tab displays labeled management actions, class status counts, and category breakdown without overflow on 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final now = DateTime(2026, 5, 10);
      final monthlyCat = FeeCategoryModel(
        id: 'cat_monthly',
        nameEn: 'Monthly Tuition',
        nameUr: 'ماہانہ فیس',
        nameAr: 'الرسوم الشهرية',
        isRecurring: true,
        isActive: true,
        institutionId: 'inst_1',
        createdAt: now,
      );
      final booksCat = FeeCategoryModel(
        id: 'cat_books',
        nameEn: 'Books',
        nameUr: 'کتب',
        nameAr: 'الكتب',
        isRecurring: false,
        isActive: true,
        institutionId: 'inst_1',
        createdAt: now,
      );
      final structures = [
        FeeStructureModel(
          id: 'class_1_cat_monthly',
          institutionId: 'inst_1',
          classId: 'class_1',
          categoryId: 'cat_monthly',
          amount: 1000,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        FeeStructureModel(
          id: 'class_1_cat_books',
          institutionId: 'inst_1',
          classId: 'class_1',
          categoryId: 'cat_books',
          amount: 500,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final fakeRepo = _FakeFeeRepo(
        categories: [monthlyCat, booksCat],
        structures: structures,
        payments: [
          FeePayment(
            id: 'p1',
            studentId: '1',
            classId: 'class_1',
            amount: 1000,
            date: '2026-05-05',
            createdAt: now,
            categoryId: 'cat_monthly',
            billingMonth: '2026-05',
          ),
        ],
      );
      final customProvider = AdminFeeProvider(feeRepository: fakeRepo);

      await tester.pumpWidget(
        createTestWidget(customAdminFeeProvider: customProvider),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Student Fees'));
      await tester.pumpAndSettle();

      // Clearly labeled management actions
      expect(find.byKey(const ValueKey('manage_fee_categories_btn')), findsOneWidget);
      expect(find.text('Manage Fee Categories'), findsOneWidget);
      expect(find.byKey(const ValueKey('manage_class_structures_btn')), findsOneWidget);
      expect(find.text('Manage Class Fee Structures'), findsOneWidget);

      // Compact class-level summary counts (0 Paid, 1 Partial, 1 Unpaid)
      expect(find.text('Paid: 0'), findsOneWidget);
      expect(find.text('Partial: 1'), findsOneWidget);
      expect(find.text('Unpaid: 1'), findsOneWidget);

      // Visible category-wise breakdown on student cards
      expect(find.textContaining('Monthly Tuition'), findsWidgets);
      expect(find.textContaining('Books'), findsWidgets);
      expect(find.text('Paid'), findsWidgets);
      expect(find.text('Unpaid'), findsWidgets);
    });

    testWidgets('Student Fees tab renders category breakdown and unclassified legacy notice in Arabic RTL on narrow 320x640 screen without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final now = DateTime(2026, 5, 10);
      final monthlyCat = FeeCategoryModel(
        id: 'cat_monthly',
        nameEn: 'Monthly Tuition',
        nameUr: 'ماہانہ فیس',
        nameAr: 'الرسوم الشهرية',
        isRecurring: true,
        isActive: true,
        institutionId: 'inst_1',
        createdAt: now,
      );
      final structures = [
        FeeStructureModel(
          id: 'class_1_cat_monthly',
          institutionId: 'inst_1',
          classId: 'class_1',
          categoryId: 'cat_monthly',
          amount: 1200,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final fakeRepo = _FakeFeeRepo(
        categories: [monthlyCat],
        structures: structures,
        payments: [
          FeePayment(
            id: 'p_legacy',
            studentId: '1',
            classId: 'class_1',
            amount: 600,
            date: '2026-05-05',
            createdAt: now,
          ),
        ],
      );
      final customProvider = AdminFeeProvider(feeRepository: fakeRepo);

      await tester.pumpWidget(
        createTestWidget(
          locale: const Locale('ar'),
          customAdminFeeProvider: customProvider,
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Student Fees tab in Arabic
      await tester.tap(find.text('رسوم الطلاب'));
      await tester.pumpAndSettle();

      expect(
        Directionality.of(tester.element(find.byType(AdminFeesScreen))),
        TextDirection.rtl,
      );
      expect(find.textContaining('الرسوم الشهرية'), findsWidgets);
      expect(find.byKey(const Key('unclassified_legacy_notice_1')), findsOneWidget);
    });
  });
}
