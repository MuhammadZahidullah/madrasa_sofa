import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/domain/repositories/class_repository.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/add_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/check_class_has_students.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/delete_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/get_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/seed_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/update_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/fees/data/datasources/fee_remote_data_source.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/data/repositories/fee_repository_impl.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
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
import 'package:provider/provider.dart';

class _FakeFeeRepo implements FeeRepository {
  final List<FeeCategory> categories;
  final List<FeeStructure> structures;
  final List<StudentFeeOverride> overrides;
  final List<FeePayment> payments;

  _FakeFeeRepo({
    required this.categories,
    required this.structures,
    List<FeePayment>? payments,
  })  : overrides = const [],
        payments = payments ?? [];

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
  }) async {
    if (studentId != null && studentId.isNotEmpty) {
      return overrides.where((o) => o.studentId == studentId).toList();
    }
    return overrides;
  }

  @override
  Future<List<FeePayment>> getPaymentsByClassId(String classId) async {
    return payments.where((p) => p.classId == classId).toList();
  }

  @override
  Future<List<FeePayment>> getPaymentsByStudentId(String studentId) async {
    return payments.where((p) => p.studentId == studentId).toList();
  }

  @override
  Future<void> recordPayment(FeePayment payment) async {
    payments.add(payment);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClassRepo implements ClassRepository {
  final List<MadrasaClass> classes;
  _FakeClassRepo(this.classes);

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

class _FakeStudentRepo implements StudentRepository {
  final List<Student> students;
  _FakeStudentRepo(this.students);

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

class _FakeAuthProvider extends ChangeNotifier implements AuthProvider {
  @override
  AppUser? get appUser => null;

  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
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
      id: 'cls_1_cat_monthly',
      institutionId: 'inst_1',
      classId: 'cls_1',
      categoryId: 'cat_monthly',
      amount: 1000,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    ),
    FeeStructureModel(
      id: 'cls_1_cat_books',
      institutionId: 'inst_1',
      classId: 'cls_1',
      categoryId: 'cat_books',
      amount: 500,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final classes = [
    MadrasaClass(
      id: 'cls_1',
      nameEn: 'Class 1',
      nameUr: 'کلاس 1',
      nameAr: 'الصف 1',
      sortOrder: 1,
      createdAt: now,
    ),
  ];

  final students = [
    Student(
      id: 'stu_1',
      name: 'Ahmad',
      fatherName: 'Ali',
      classId: 'cls_1',
      rollNumber: '101',
      isActive: true,
      createdAt: now,
    ),
  ];

  group('Phase 4C Category-wise Payment Recording & Validation', () {
    test('records payment with categoryId and billingMonth and prevents category overpayment', () async {
      final repo = _FakeFeeRepo(
        categories: [monthlyCat, booksCat],
        structures: structures,
      );
      final provider = AdminFeeProvider(feeRepository: repo);

      await provider.fetchClassPayments(
        classId: 'cls_1',
        students: students,
      );

      // Record partial Books (one-time) payment of 300 in April
      final booksPayment = FeePayment(
        id: 'p_books_1',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 300,
        date: '2026-04-15',
        createdAt: now,
        categoryId: 'cat_books',
        billingMonth: '2026-04',
      );
      expect(await provider.recordPayment(booksPayment), isTrue);
      expect(repo.payments.single.categoryId, 'cat_books');
      expect(repo.payments.single.billingMonth, '2026-04');

      // Books remaining is 200 across all months; paying 250 in May must fail as overpayment
      final booksOverpay = FeePayment(
        id: 'p_books_2',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 250,
        date: '2026-05-10',
        createdAt: now,
        categoryId: 'cat_books',
        billingMonth: '2026-05',
      );
      expect(await provider.recordPayment(booksOverpay), isFalse);
      expect(provider.errorMessage, 'overpayment:200.00');

      // Paying exact remaining 200 for Books succeeds
      final booksFinal = booksOverpay.copyWith(amount: 200);
      expect(await provider.recordPayment(booksFinal), isTrue);
      expect(
        provider.getStudentCategoryRemaining(
          'stu_1',
          'cat_books',
          billingMonth: '2026-06',
        ),
        0.0,
      );

      // Monthly Tuition (recurring) still has full 1000 remaining in May
      expect(
        provider.getStudentCategoryRemaining(
          'stu_1',
          'cat_monthly',
          billingMonth: '2026-05',
        ),
        1000.0,
      );
    });

    test('preserves legacy payment recording without categoryId', () async {
      final repo = _FakeFeeRepo(
        categories: const [],
        structures: const [],
      );
      final provider = AdminFeeProvider(feeRepository: repo);

      provider.computeFees(
        classId: 'cls_1',
        students: students,
        defaultClassMonthlyFee: 1200,
        firestorePayments: const [],
      );

      final legacyPayment = FeePayment(
        id: 'p_legacy',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 700,
        date: '2026-05-05',
        createdAt: now,
      );
      expect(await provider.recordPayment(legacyPayment), isTrue);
      expect(repo.payments.single.categoryId, isNull);

      final overpayLegacy = FeePayment(
        id: 'p_legacy_2',
        studentId: 'stu_1',
        classId: 'cls_1',
        amount: 600,
        date: '2026-05-20',
        createdAt: now,
      );
      expect(await provider.recordPayment(overpayLegacy), isFalse);
      expect(provider.errorMessage, 'overpayment:500.00');
    });

    testWidgets('Record Payment dialog supports category selection, displays balance, and prevents overpayment', (tester) async {
      final repo = _FakeFeeRepo(
        categories: [monthlyCat, booksCat],
        structures: structures,
        payments: [
          FeePayment(
            id: 'p1',
            studentId: 'stu_1',
            classId: 'cls_1',
            amount: 200,
            date: '2026-04-10',
            createdAt: now,
            categoryId: 'cat_books',
            billingMonth: '2026-04',
          ),
        ],
      );

      final adminFeeProvider = AdminFeeProvider(feeRepository: repo);
      final classProvider = MadrasaClassProvider(
        getClassesUseCase: GetClasses(_FakeClassRepo(classes)),
        seedClassesUseCase: SeedClasses(_FakeClassRepo(classes)),
        addClassUseCase: AddClass(_FakeClassRepo(classes)),
        updateClassUseCase: UpdateClass(_FakeClassRepo(classes)),
        deleteClassUseCase: DeleteClass(_FakeClassRepo(classes)),
        checkClassHasStudentsUseCase: CheckClassHasStudents(_FakeClassRepo(classes)),
      );
      final studentProvider = StudentProvider(
        getStudents: GetStudents(_FakeStudentRepo(students)),
        getStudentsByClassId: GetStudentsByClassId(_FakeStudentRepo(students)),
        addStudent: AddStudent(_FakeStudentRepo(students)),
        updateStudent: UpdateStudent(_FakeStudentRepo(students)),
        deleteStudent: DeleteStudent(_FakeStudentRepo(students)),
        createStudentWithAccount: CreateStudentWithAccount(_FakeStudentRepo(students)),
        getPendingStudents: GetPendingStudents(_FakeStudentRepo(students)),
        approveStudentAccount: ApproveStudentAccount(_FakeStudentRepo(students)),
      );

      await adminFeeProvider.fetchClassPayments(
        classId: 'cls_1',
        students: students,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<MadrasaClassProvider>.value(value: classProvider),
            ChangeNotifierProvider<StudentProvider>.value(value: studentProvider),
            ChangeNotifierProvider<AdminFeeProvider>.value(value: adminFeeProvider),
            ChangeNotifierProvider<AuthProvider>.value(value: _FakeAuthProvider()),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('ur'), Locale('ar')],
            home: AdminFeesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Record Payment dialog
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Category dropdown is visible and defaults to Monthly Tuition
      final categoryDropdown = find.byKey(
        const ValueKey('record_payment_category_dropdown'),
      );
      expect(categoryDropdown, findsOneWidget);
      expect(find.textContaining('Monthly Tuition (Recurring Monthly)'), findsOneWidget);

      // Switch category to Books (One-Time) -> fee 500, paid 200, remaining 300
      await tester.tap(categoryDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Books (One-Time)').last);
      await tester.pumpAndSettle();

      expect(find.text('Books (One-Time)'), findsWidgets);
      expect(find.textContaining('500'), findsWidgets);
      expect(find.textContaining('200'), findsWidgets);
      expect(find.textContaining('300'), findsWidgets);

      // Enter overpayment amount > 300 and tap Save -> validation blocks submission
      await tester.enterText(find.byType(TextFormField).last, '400');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.textContaining('300'), findsWidgets);
      expect(repo.payments, hasLength(1));

      // Enter valid amount 150 and tap Save -> records payment with categoryId & billingMonth
      await tester.enterText(find.byType(TextFormField).last, '150');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repo.payments, hasLength(2));
      expect(repo.payments.last.categoryId, 'cat_books');
      expect(repo.payments.last.billingMonth, isNotEmpty);
      expect(repo.payments.last.amount, 150);
    });

    test('FeeRemoteDataSourceImpl preserves categoryId & billingMonth across Monthly Tuition (1200), Exam Fee (1000), and Uniform (5000)', () async {
      final collections = <String, Map<String, Map<String, dynamic>>>{
        'feeCategories': {
          'cat_monthly': {
            'nameEn': 'Monthly Tuition',
            'nameUr': 'ماہانہ فیس',
            'nameAr': 'الرسوم الشهرية',
            'isRecurring': true,
            'isActive': true,
            'institutionId': 'inst_1',
            'createdAt': Timestamp.fromDate(now),
          },
          'cat_exam': {
            'nameEn': 'Exam Fee',
            'nameUr': 'امتحانی فیس',
            'nameAr': 'رسوم الامتحان',
            'isRecurring': false,
            'isActive': true,
            'institutionId': 'inst_1',
            'createdAt': Timestamp.fromDate(now),
          },
          'cat_uniform': {
            'nameEn': 'Uniform',
            'nameUr': 'یونیفارم',
            'nameAr': 'الزي المدرسي',
            'isRecurring': false,
            'isActive': true,
            'institutionId': 'inst_1',
            'createdAt': Timestamp.fromDate(now),
          },
        },
        'feeStructures': {
          'cls_1_cat_monthly': {
            'institutionId': 'inst_1',
            'classId': 'cls_1',
            'categoryId': 'cat_monthly',
            'amount': 1200.0,
            'isActive': true,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          },
          'cls_1_cat_exam': {
            'institutionId': 'inst_1',
            'classId': 'cls_1',
            'categoryId': 'cat_exam',
            'amount': 1000.0,
            'isActive': true,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          },
          'cls_1_cat_uniform': {
            'institutionId': 'inst_1',
            'classId': 'cls_1',
            'categoryId': 'cat_uniform',
            'amount': 5000.0,
            'isActive': true,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          },
        },
        'studentFeeOverrides': {},
        'feePayments': {},
      };

      final firestore = _FakePaymentFirestore(collections);
      final dataSource = FeeRemoteDataSourceImpl(
        firestore: firestore,
        institutionIdResolver: () => 'inst_1',
      );
      final repository = FeeRepositoryImpl(remoteDataSource: dataSource);
      final provider = AdminFeeProvider(feeRepository: repository);

      await provider.fetchClassPayments(classId: 'cls_1', students: students);

      // Record separate payments for Monthly Tuition (1200), Exam Fee (1000), Uniform (3500)
      expect(
        await provider.recordPayment(
          FeePayment(
            id: '',
            studentId: 'stu_1',
            classId: 'cls_1',
            amount: 1200,
            date: '2026-05-05',
            createdAt: now,
            categoryId: 'cat_monthly',
            billingMonth: '2026-05',
          ),
        ),
        isTrue,
      );
      expect(
        await provider.recordPayment(
          FeePayment(
            id: '',
            studentId: 'stu_1',
            classId: 'cls_1',
            amount: 1000,
            date: '2026-04-20',
            createdAt: now,
            categoryId: 'cat_exam',
            billingMonth: '2026-04',
          ),
        ),
        isTrue,
      );
      expect(
        await provider.recordPayment(
          FeePayment(
            id: '',
            studentId: 'stu_1',
            classId: 'cls_1',
            amount: 3500,
            date: '2026-04-22',
            createdAt: now,
            categoryId: 'cat_uniform',
            billingMonth: '2026-04',
          ),
        ),
        isTrue,
      );

      // Reload fresh from simulated Firestore to verify serialization/deserialization
      final freshProvider = AdminFeeProvider(feeRepository: repository);
      await freshProvider.fetchClassPayments(classId: 'cls_1', students: students);
      freshProvider.setMonthYear(2026, 5);

      final record = freshProvider.filteredFeeRecords.single;
      expect(record.totalFee, 7200.0); // 1200 + 1000 + 5000
      expect(record.paidAmount, 5700.0); // 1200 + 1000 + 3500
      expect(record.remainingAmount, 1500.0); // 0 + 0 + 1500
      expect(record.status, StudentFeeStatus.partial);

      final monthly = record.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      expect(monthly.effectiveFee, 1200.0);
      expect(monthly.paidAmount, 1200.0);
      expect(monthly.remainingAmount, 0.0);
      expect(monthly.status, StudentFeeStatus.paid);

      final exam = record.categoryBalances.firstWhere((b) => b.categoryId == 'cat_exam');
      expect(exam.effectiveFee, 1000.0);
      expect(exam.paidAmount, 1000.0);
      expect(exam.remainingAmount, 0.0);
      expect(exam.status, StudentFeeStatus.paid);

      final uniform = record.categoryBalances.firstWhere((b) => b.categoryId == 'cat_uniform');
      expect(uniform.effectiveFee, 5000.0);
      expect(uniform.paidAmount, 3500.0);
      expect(uniform.remainingAmount, 1500.0);
      expect(uniform.status, StudentFeeStatus.partial);

      // Monthly helper must NOT include Exam/Uniform payments
      expect(
        freshProvider.getMonthlyPaidAmount('stu_1', '2026-04'),
        0.0,
      );
      expect(
        freshProvider.getMonthlyPaidAmount('stu_1', '2026-05'),
        1200.0,
      );

      // Switching to June resets recurring Monthly Tuition while retaining one-time Exam & Uniform
      freshProvider.setMonthYear(2026, 6);
      final juneRecord = freshProvider.filteredFeeRecords.single;
      final juneMonthly = juneRecord.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      final juneUniform = juneRecord.categoryBalances.firstWhere((b) => b.categoryId == 'cat_uniform');
      expect(juneMonthly.paidAmount, 0.0);
      expect(juneMonthly.remainingAmount, 1200.0);
      expect(juneUniform.paidAmount, 3500.0);
      expect(juneUniform.remainingAmount, 1500.0);
      expect(juneRecord.paidAmount, 4500.0); // 0 + 1000 + 3500
      expect(juneRecord.remainingAmount, 2700.0); // 1200 + 0 + 1500
    });
  });
}

// ignore: subtype_of_sealed_class
class _FakePaymentFirestore implements FirebaseFirestore {
  final Map<String, Map<String, Map<String, dynamic>>> collections;
  int _autoId = 0;

  _FakePaymentFirestore(this.collections);

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    final store = collections.putIfAbsent(collectionPath, () => {});
    return _FakeCollectionRef(store, () => 'doc_${++_autoId}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollectionRef extends _FakeQuery
    implements CollectionReference<Map<String, dynamic>> {
  final String Function() _nextId;

  _FakeCollectionRef(super.store, this._nextId);

  @override
  Future<DocumentReference<Map<String, dynamic>>> add(
    Map<String, dynamic> data,
  ) async {
    final id = _nextId();
    store[id] = Map<String, dynamic>.from(data);
    return _FakeDocRef(store, id);
  }

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    return _FakeDocRef(store, path ?? _nextId());
  }
}

// ignore: subtype_of_sealed_class
class _FakeQuery implements Query<Map<String, dynamic>> {
  final Map<String, Map<String, dynamic>> store;
  final Map<String, dynamic> filters;

  _FakeQuery(this.store, [this.filters = const {}]);

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) {
    return _FakeQuery(store, {...filters, field.toString(): isEqualTo});
  }

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    final docs = store.entries
        .where((e) => filters.entries.every((f) => e.value[f.key] == f.value))
        .map((e) => _FakeQueryDocSnapshot(e.key, e.value))
        .toList();
    return _FakeQuerySnapshot(docs);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocRef implements DocumentReference<Map<String, dynamic>> {
  final Map<String, Map<String, dynamic>> store;
  @override
  final String id;

  _FakeDocRef(this.store, this.id);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    return _FakeQueryDocSnapshot(id, store[id] ?? {});
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    store[id] = Map<String, dynamic>.from(data);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  _FakeQuerySnapshot(this.docs);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeQueryDocSnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic> _data;

  _FakeQueryDocSnapshot(this.id, this._data);

  @override
  bool get exists => _data.isNotEmpty;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
