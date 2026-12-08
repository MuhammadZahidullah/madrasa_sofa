import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/data/datasources/fee_remote_data_source.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_payment_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/student_fee_override_model.dart';
import 'package:madrasa_soffa/features/fees/data/repositories/fee_repository_impl.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/services/fee_calculator.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

class FakeStudentOverrideRemoteDataSource implements FeeRemoteDataSource {
  final List<StudentFeeOverrideModel> overrides = [];
  final List<FeePaymentModel> payments = [];
  bool recordPaymentCalled = false;

  @override
  Future<List<StudentFeeOverrideModel>> getStudentFeeOverrides({
    String? studentId,
  }) async {
    if (studentId != null && studentId.isNotEmpty) {
      return overrides.where((o) => o.studentId == studentId).toList();
    }
    return List<StudentFeeOverrideModel>.from(overrides);
  }

  @override
  Future<StudentFeeOverrideModel> createStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async {
    final docId = StudentFeeOverride.buildId(
      studentId: override.studentId,
      categoryId: override.categoryId,
    );
    if (overrides.any((o) => o.id == docId)) {
      throw StateError(
        'Fee override already exists for this student and fee category',
      );
    }
    final created = StudentFeeOverrideModel(
      id: docId,
      institutionId: override.institutionId ?? 'inst_1',
      studentId: override.studentId.trim(),
      categoryId: override.categoryId.trim(),
      customAmount: override.customAmount,
      discountAmount: override.discountAmount,
      isActive: override.isActive,
      createdAt: override.createdAt,
      updatedAt: override.updatedAt,
    );
    overrides.add(created);
    return created;
  }

  @override
  Future<void> updateStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async {
    final idx = overrides.indexWhere((o) => o.id == override.id);
    if (idx != -1) {
      overrides[idx] = override;
    }
  }

  @override
  Future<void> setStudentFeeOverrideActive(
    String overrideId,
    bool isActive,
  ) async {
    final idx = overrides.indexWhere((o) => o.id == overrideId);
    if (idx != -1) {
      final existing = overrides[idx];
      overrides[idx] = StudentFeeOverrideModel(
        id: existing.id,
        institutionId: existing.institutionId,
        studentId: existing.studentId,
        categoryId: existing.categoryId,
        customAmount: existing.customAmount,
        discountAmount: existing.discountAmount,
        isActive: isActive,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<List<FeePaymentModel>> getPaymentsByClassId(String classId) async =>
      payments.where((p) => p.classId == classId).toList();

  @override
  Future<List<FeePaymentModel>> getPaymentsByStudentId(
    String studentId,
  ) async =>
      payments.where((p) => p.studentId == studentId).toList();

  @override
  Future<void> recordPayment(FeePaymentModel payment) async {
    recordPaymentCalled = true;
    payments.add(payment);
  }

  @override
  Future<void> deletePayment(String paymentId) async {}

  @override
  Future<List<FeeCategoryModel>> getFeeCategories() async => [];

  @override
  Future<FeeCategoryModel> createFeeCategory(FeeCategoryModel category) async =>
      category;

  @override
  Future<void> updateFeeCategory(FeeCategoryModel category) async {}

  @override
  Future<void> setFeeCategoryActive(String categoryId, bool isActive) async {}

  @override
  Future<List<FeeStructureModel>> getFeeStructures({String? classId}) async =>
      [];

  @override
  Future<FeeStructureModel> createFeeStructure(
    FeeStructureModel structure,
  ) async =>
      structure;

  @override
  Future<void> updateFeeStructure(FeeStructureModel structure) async {}

  @override
  Future<void> setFeeStructureActive(String structureId, bool isActive) async {}
}

void main() {
  group('StudentFeeOverride & FeeCalculator.calculateEffectiveFee', () {
    final now = DateTime(2026, 12, 1);

    test('buildId generates deterministic {studentId}_{categoryId} ID', () {
      expect(
        StudentFeeOverride.buildId(
          studentId: ' stu_1 ',
          categoryId: ' cat_tuition ',
        ),
        'stu_1_cat_tuition',
      );
    });

    test('toFirestore serializes nullable customAmount and Timestamps', () {
      final model = StudentFeeOverrideModel(
        id: 'stu_1_cat_1',
        institutionId: 'inst_1',
        studentId: ' stu_1 ',
        categoryId: ' cat_1 ',
        customAmount: null,
        discountAmount: 300.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = model.toFirestore();
      expect(map['institutionId'], 'inst_1');
      expect(map['studentId'], 'stu_1');
      expect(map['categoryId'], 'cat_1');
      expect(map.containsKey('customAmount'), isTrue);
      expect(map['customAmount'], isNull);
      expect(map['discountAmount'], 300.0);
      expect(map['isActive'], true);
      expect((map['createdAt'] as Timestamp).toDate(), now);
    });

    test('calculateEffectiveFee uses customAmount when provided', () {
      final override = StudentFeeOverride(
        id: 'stu_1_cat_1',
        studentId: 'stu_1',
        categoryId: 'cat_1',
        customAmount: 750.0,
        discountAmount: 200.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      expect(
        FeeCalculator.calculateEffectiveFee(
          baseClassFee: 1200.0,
          override: override,
        ),
        750.0,
      );
    });

    test('calculateEffectiveFee subtracts discountAmount and clamps to 0', () {
      final partialDiscount = StudentFeeOverride(
        id: 'stu_1_cat_1',
        studentId: 'stu_1',
        categoryId: 'cat_1',
        customAmount: null,
        discountAmount: 400.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      expect(
        FeeCalculator.calculateEffectiveFee(
          baseClassFee: 1200.0,
          override: partialDiscount,
        ),
        800.0,
      );

      final excessiveDiscount = partialDiscount.copyWith(discountAmount: 2000.0);
      expect(
        FeeCalculator.calculateEffectiveFee(
          baseClassFee: 1200.0,
          override: excessiveDiscount,
        ),
        0.0,
      );
    });

    test('calculateEffectiveFee supports full exemption (0.0) and ignores inactive overrides', () {
      final fullExemption = StudentFeeOverride(
        id: 'stu_1_cat_1',
        studentId: 'stu_1',
        categoryId: 'cat_1',
        customAmount: 0.0,
        discountAmount: 0.0,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      expect(
        FeeCalculator.calculateEffectiveFee(
          baseClassFee: 1200.0,
          override: fullExemption,
        ),
        0.0,
      );

      final inactive = fullExemption.copyWith(isActive: false);
      expect(
        FeeCalculator.calculateEffectiveFee(
          baseClassFee: 1200.0,
          override: inactive,
        ),
        1200.0,
      );
    });
  });

  group('FeeRepositoryImpl StudentFeeOverride & AdminFeeProvider integration', () {
    late FakeStudentOverrideRemoteDataSource fakeDataSource;
    late FeeRepositoryImpl repository;

    setUp(() {
      fakeDataSource = FakeStudentOverrideRemoteDataSource();
      repository = FeeRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('repository create, fetch, update, toggle active, and reject duplicate', () async {
      final now = DateTime(2026, 12, 1);
      final created = await repository.createStudentFeeOverride(
        StudentFeeOverride(
          id: '',
          studentId: 'stu_1',
          categoryId: 'cat_tuition',
          discountAmount: 300.0,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(created.id, 'stu_1_cat_tuition');
      expect((await repository.getStudentFeeOverrides(studentId: 'stu_1')).length, 1);

      await expectLater(
        () => repository.createStudentFeeOverride(
          StudentFeeOverride(
            id: '',
            studentId: 'stu_1',
            categoryId: 'cat_tuition',
            discountAmount: 100.0,
            isActive: true,
            createdAt: now,
            updatedAt: now,
          ),
        ),
        throwsStateError,
      );

      await repository.updateStudentFeeOverride(
        created.copyWith(customAmount: 500.0),
      );
      expect(
        (await repository.getStudentFeeOverrides()).first.customAmount,
        500.0,
      );

      await repository.setStudentFeeOverrideActive(created.id, false);
      expect(
        (await repository.getStudentFeeOverrides()).first.isActive,
        isFalse,
      );
    });

    test('AdminFeeProvider applies StudentFeeOverride and enforces overpayment limit', () async {
      final now = DateTime(2026, 12, 1);
      final students = [
        Student(
          id: 'stu_1',
          name: 'Ali',
          fatherName: 'Ahmad',
          classId: 'class_1',
          rollNumber: '1',
          isActive: true,
          createdAt: now,
        ),
        Student(
          id: 'stu_exempt',
          name: 'Bilal',
          fatherName: 'Saeed',
          classId: 'class_1',
          rollNumber: '2',
          isActive: true,
          createdAt: now,
        ),
      ];

      final provider = AdminFeeProvider(feeRepository: repository);
      provider.setMonthYear(2026, 12);
      provider.computeFees(
        classId: 'class_1',
        students: students,
        classFeeStructure: {'class_1': 1200.0},
        firestorePayments: [
          FeePayment(
            id: 'pay_1',
            studentId: 'stu_1',
            classId: 'class_1',
            amount: 500.0,
            date: '2026-12-05',
            createdAt: now,
            institutionId: 'inst_1',
          ),
        ],
        studentOverrides: {
          'stu_1': StudentFeeOverride(
            id: 'stu_1_cat_tuition',
            studentId: 'stu_1',
            categoryId: 'cat_tuition',
            discountAmount: 400.0, // 1200 - 400 = 800
            isActive: true,
            createdAt: now,
            updatedAt: now,
          ),
          'stu_exempt': StudentFeeOverride(
            id: 'stu_exempt_cat_tuition',
            studentId: 'stu_exempt',
            categoryId: 'cat_tuition',
            customAmount: 0.0, // full exemption
            isActive: true,
            createdAt: now,
            updatedAt: now,
          ),
        },
      );

      final stu1 = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_1');
      expect(stu1.totalFee, 800.0);
      expect(stu1.paidAmount, 500.0);
      expect(stu1.remainingAmount, 300.0);
      expect(stu1.status, StudentFeeStatus.partial);

      final exempt = provider.filteredFeeRecords.firstWhere((r) => r.studentId == 'stu_exempt');
      expect(exempt.totalFee, 0.0);
      expect(exempt.remainingAmount, 0.0);
      expect(exempt.status, StudentFeeStatus.paid);

      // Overpayment above 300 remaining must be rejected without saving
      final overpayOk = await provider.recordPayment(
        FeePayment(
          id: '',
          studentId: 'stu_1',
          classId: 'class_1',
          amount: 350.0,
          date: '2026-12-06',
          createdAt: now,
        ),
      );
      expect(overpayOk, isFalse);
      expect(fakeDataSource.recordPaymentCalled, isFalse);

      // Exact remaining 300 must succeed
      final exactOk = await provider.recordPayment(
        FeePayment(
          id: '',
          studentId: 'stu_1',
          classId: 'class_1',
          amount: 300.0,
          date: '2026-12-06',
          createdAt: now,
        ),
      );
      expect(exactOk, isTrue);
      expect(fakeDataSource.recordPaymentCalled, isTrue);
    });
  });
}
