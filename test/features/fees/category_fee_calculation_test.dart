import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_payment_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/student_fee_override_model.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/repositories/fee_repository.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

class _FakeCategoryFeeRepository implements FeeRepository {
  final List<FeeCategory> categories;
  final List<FeeStructure> structures;
  final List<StudentFeeOverride> overrides;
  final List<FeePayment> payments;

  _FakeCategoryFeeRepository({
    required this.categories,
    required this.structures,
    required this.overrides,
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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final now = DateTime(2026, 5, 1);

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

  final admissionCat = FeeCategoryModel(
    id: 'cat_admission',
    nameEn: 'Admission',
    nameUr: 'داخلہ',
    nameAr: 'القبول',
    isRecurring: false,
    isActive: true,
    institutionId: 'inst_1',
    createdAt: now,
  );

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
    Student(
      id: 'stu_2',
      name: 'Bilal',
      fatherName: 'Umar',
      classId: 'cls_1',
      rollNumber: '102',
      isActive: true,
      createdAt: now,
    ),
  ];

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
    FeeStructureModel(
      id: 'cls_1_cat_admission',
      institutionId: 'inst_1',
      classId: 'cls_1',
      categoryId: 'cat_admission',
      amount: 2000,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  group('Phase 4B Category-wise Fee Calculations', () {
    test('computes multiple categories and applies studentId+categoryId discounts and exemptions', () {
      final provider = AdminFeeProvider();
      final overrides = [
        // 300 discount on Monthly Tuition for stu_1 -> 1000 - 300 = 700
        StudentFeeOverrideModel(
          id: 'stu_1_cat_monthly',
          institutionId: 'inst_1',
          studentId: 'stu_1',
          categoryId: 'cat_monthly',
          discountAmount: 300,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
        // Full exemption on Books for stu_1 -> 0
        StudentFeeOverrideModel(
          id: 'stu_1_cat_books',
          institutionId: 'inst_1',
          studentId: 'stu_1',
          categoryId: 'cat_books',
          customAmount: 0,
          discountAmount: 0,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      provider.computeFees(
        classId: 'cls_1',
        students: students,
        feeCategories: [monthlyCat, booksCat, admissionCat],
        feeStructures: structures,
        allStudentOverrides: overrides,
        firestorePayments: const [],
      );

      final stu1 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_1');
      expect(stu1.categoryBalances, hasLength(3));

      final m1 = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      expect(m1.baseFee, 1000);
      expect(m1.effectiveFee, 700);
      expect(m1.remainingAmount, 700);
      expect(m1.status, StudentFeeStatus.unpaid);

      final b1 = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_books');
      expect(b1.baseFee, 500);
      expect(b1.effectiveFee, 0);
      expect(b1.remainingAmount, 0);
      expect(b1.status, StudentFeeStatus.paid);

      final a1 = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_admission');
      expect(a1.effectiveFee, 2000);
      expect(a1.remainingAmount, 2000);

      // stu_1 totalFee = 700 + 0 + 2000 = 2700
      expect(stu1.totalFee, 2700);
      expect(stu1.remainingAmount, 2700);
      expect(stu1.status, StudentFeeStatus.unpaid);

      // stu_2 has no overrides: 1000 + 500 + 2000 = 3500
      final stu2 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_2');
      expect(stu2.totalFee, 3500);
    });

    test('scopes recurring categories by billing month and one-time categories across lifetime', () {
      final provider = AdminFeeProvider();
      final payments = [
        // Monthly payment in May
        FeePaymentModel(
          id: 'p1',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 1000,
          date: '2026-05-05',
          createdAt: now,
          categoryId: 'cat_monthly',
          billingMonth: '2026-05',
        ),
        // Partial Admission (one-time) payment in April
        FeePaymentModel(
          id: 'p2',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 800,
          date: '2026-04-12',
          createdAt: now,
          categoryId: 'cat_admission',
        ),
        // Full Books (one-time) payment in April
        FeePaymentModel(
          id: 'p3',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 500,
          date: '2026-04-15',
          createdAt: now,
          categoryId: 'cat_books',
        ),
      ];

      provider.computeFees(
        classId: 'cls_1',
        students: [students.first],
        feeCategories: [monthlyCat, booksCat, admissionCat],
        feeStructures: structures,
        allStudentOverrides: const [],
        firestorePayments: payments,
      );

      // Default isAllTime == true
      expect(provider.isAllTime, isTrue);
      var stu1 = provider.filteredFeeRecords.first;
      expect(stu1.totalFee, 3500);
      expect(stu1.paidAmount, 2300); // 1000 + 800 + 500
      expect(stu1.remainingAmount, 1200);
      expect(stu1.status, StudentFeeStatus.partial);

      // Switch to May 2026: Monthly Tuition is paid (1000), Admission & Books retain April lifetime payments
      provider.setMonthYear(2026, 5);
      stu1 = provider.filteredFeeRecords.first;
      final mayMonthly = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      final mayAdmission = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_admission');
      final mayBooks = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_books');

      expect(mayMonthly.paidAmount, 1000);
      expect(mayMonthly.remainingAmount, 0);
      expect(mayMonthly.status, StudentFeeStatus.paid);

      expect(mayAdmission.paidAmount, 800);
      expect(mayAdmission.remainingAmount, 1200);
      expect(mayAdmission.status, StudentFeeStatus.partial);

      expect(mayBooks.paidAmount, 500);
      expect(mayBooks.remainingAmount, 0);
      expect(mayBooks.status, StudentFeeStatus.paid);

      expect(stu1.paidAmount, 2300);
      expect(stu1.remainingAmount, 1200);

      // Switch to June 2026: Monthly Tuition resets to 0 paid / 1000 remaining,
      // while Admission still shows 800 paid / 1200 remaining!
      provider.setMonthYear(2026, 6);
      stu1 = provider.filteredFeeRecords.first;
      final juneMonthly = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      final juneAdmission = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_admission');

      expect(juneMonthly.paidAmount, 0);
      expect(juneMonthly.remainingAmount, 1000);
      expect(juneMonthly.status, StudentFeeStatus.unpaid);

      expect(juneAdmission.paidAmount, 800);
      expect(juneAdmission.remainingAmount, 1200);
      expect(juneAdmission.status, StudentFeeStatus.partial);

      expect(stu1.paidAmount, 1300); // 0 + 500 (books) + 800 (admission)
      expect(stu1.remainingAmount, 2200); // 1000 + 0 + 1200
    });

    test('maps historical payments without categoryId to Monthly Tuition using billingMonth or date', () {
      final provider = AdminFeeProvider();
      final legacyPayments = [
        // No categoryId, no billingMonth -> extract 2026-05 from date
        FeePayment(
          id: 'old_1',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 400,
          date: '2026-05-03',
          createdAt: now,
        ),
        // No categoryId, explicit billingMonth 2026-05 despite June date
        FeePayment(
          id: 'old_2',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 600,
          date: '2026-06-01',
          createdAt: now,
          billingMonth: '2026-05',
        ),
      ];

      provider.computeFees(
        classId: 'cls_1',
        students: [students.first],
        feeCategories: [monthlyCat, booksCat],
        feeStructures: [structures[0], structures[1]],
        allStudentOverrides: const [],
        firestorePayments: legacyPayments,
      );

      provider.setMonthYear(2026, 5);
      final stu1 = provider.filteredFeeRecords.first;
      final monthly = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      expect(monthly.paidAmount, 1000);
      expect(monthly.remainingAmount, 0);
      expect(monthly.status, StudentFeeStatus.paid);
    });

    test('preserves legacy monthlyFee and customMonthlyFee fallback when no active Monthly Tuition FeeStructure exists', () {
      final provider = AdminFeeProvider();
      final customStudent = Student(
        id: 'stu_custom',
        name: 'Zaid',
        fatherName: 'Hassan',
        classId: 'cls_1',
        rollNumber: '103',
        customMonthlyFee: 800,
        isActive: true,
        createdAt: now,
      );

      provider.computeFees(
        classId: 'cls_1',
        students: [students.first, customStudent],
        feeCategories: [monthlyCat, booksCat],
        // Only Books has a FeeStructure; Monthly Tuition has NO FeeStructure
        feeStructures: [structures[1]],
        defaultClassMonthlyFee: 1200,
        firestorePayments: [
          FeePayment(
            id: 'p_legacy',
            studentId: 'stu_custom',
            classId: 'cls_1',
            amount: 500,
            date: '2026-05-10',
            createdAt: now,
          ),
        ],
      );

      final stu1 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_1');
      // 1200 (defaultClassMonthlyFee) + 500 (books) = 1700
      expect(stu1.totalFee, 1700);
      expect(stu1.categoryBalances.first.categoryId, 'cat_monthly');
      expect(stu1.categoryBalances.first.effectiveFee, 1200);

      final stuCustom = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_custom');
      // 800 (customMonthlyFee) + 500 (books) = 1300
      expect(stuCustom.totalFee, 1300);
      expect(stuCustom.paidAmount, 500);
      expect(stuCustom.remainingAmount, 800);
      expect(provider.getStudentMonthlyFee('stu_custom'), 800);
    });

    test('fetchClassPayments loads active fee structures for the selected class', () async {
      final repo = _FakeCategoryFeeRepository(
        categories: [monthlyCat, booksCat, admissionCat],
        structures: structures,
        overrides: const [],
        payments: [
          FeePaymentModel(
            id: 'p1',
            studentId: 'stu_1',
            classId: 'cls_1',
            amount: 500,
            date: '2026-05-10',
            createdAt: now,
            categoryId: 'cat_books',
          ),
        ],
      );
      final provider = AdminFeeProvider(feeRepository: repo);

      await provider.fetchClassPayments(
        classId: 'cls_1',
        students: [students.first],
      );

      expect(provider.feeStructures, hasLength(3));
      final stu1 = provider.filteredFeeRecords.first;
      expect(stu1.totalFee, 3500);
      expect(stu1.categoryBalances, hasLength(3));
    });

    test('identifies unclassified legacy payments without double counting or moving to other categories', () {
      final provider = AdminFeeProvider();
      final payments = [
        // Legacy payment with null categoryId
        FeePayment(
          id: 'p_unclassified',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 500,
          date: '2026-05-05',
          createdAt: now,
        ),
        // Explicit Books payment
        FeePayment(
          id: 'p_books',
          studentId: 'stu_1',
          classId: 'cls_1',
          amount: 200,
          date: '2026-05-06',
          createdAt: now,
          categoryId: 'cat_books',
          billingMonth: '2026-05',
        ),
      ];

      provider.computeFees(
        classId: 'cls_1',
        students: [students.first],
        feeCategories: [monthlyCat, booksCat, admissionCat],
        feeStructures: structures,
        allStudentOverrides: const [],
        firestorePayments: payments,
      );

      final stu1 = provider.filteredFeeRecords.single;
      // Unclassified legacy metadata is tracked for Admin review
      expect(stu1.hasUnclassifiedLegacyPayments, isTrue);
      expect(stu1.unclassifiedLegacyPaymentCount, 1);
      expect(stu1.unclassifiedLegacyPaidAmount, 500.0);

      // Legacy payment is NOT moved to Books or Admission and NOT double-counted
      final monthly = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_monthly');
      final books = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_books');
      final admission = stu1.categoryBalances.firstWhere((b) => b.categoryId == 'cat_admission');
      expect(monthly.paidAmount, 500.0);
      expect(books.paidAmount, 200.0);
      expect(admission.paidAmount, 0.0);

      // Aggregate paid is 500 + 200 = 700 (never 1200)
      expect(stu1.paidAmount, 700.0);
      expect(stu1.allTimePaidAmount, 700.0);
      expect(stu1.remainingAmount, 2800.0); // 3500 - 700
    });
  });
}
