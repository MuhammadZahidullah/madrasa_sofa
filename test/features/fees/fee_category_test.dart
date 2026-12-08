import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/data/datasources/fee_remote_data_source.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_payment_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/student_fee_override_model.dart';
import 'package:madrasa_soffa/features/fees/data/repositories/fee_repository_impl.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';

class FakeFeeRemoteDataSource implements FeeRemoteDataSource {
  final List<FeeCategoryModel> categories = [];
  String? lastUpdatedActiveId;
  bool? lastUpdatedActiveValue;

  @override
  Future<List<FeeCategoryModel>> getFeeCategories() async =>
      List<FeeCategoryModel>.from(categories);

  @override
  Future<FeeCategoryModel> createFeeCategory(FeeCategoryModel category) async {
    final created = FeeCategoryModel(
      id: category.id.isEmpty ? 'cat_generated' : category.id,
      nameEn: category.nameEn.trim(),
      nameUr: category.nameUr.trim(),
      nameAr: category.nameAr.trim(),
      isRecurring: category.isRecurring,
      isActive: category.isActive,
      institutionId: category.institutionId ?? 'inst_1',
      createdAt: category.createdAt,
    );
    categories.add(created);
    return created;
  }

  @override
  Future<void> updateFeeCategory(FeeCategoryModel category) async {
    final idx = categories.indexWhere((c) => c.id == category.id);
    if (idx != -1) {
      categories[idx] = category;
    }
  }

  @override
  Future<void> setFeeCategoryActive(String categoryId, bool isActive) async {
    lastUpdatedActiveId = categoryId;
    lastUpdatedActiveValue = isActive;
    final idx = categories.indexWhere((c) => c.id == categoryId);
    if (idx != -1) {
      final existing = categories[idx];
      categories[idx] = FeeCategoryModel(
        id: existing.id,
        nameEn: existing.nameEn,
        nameUr: existing.nameUr,
        nameAr: existing.nameAr,
        isRecurring: existing.isRecurring,
        isActive: isActive,
        institutionId: existing.institutionId,
        createdAt: existing.createdAt,
      );
    }
  }

  @override
  Future<List<FeePaymentModel>> getPaymentsByClassId(String classId) async => [];

  @override
  Future<List<FeePaymentModel>> getPaymentsByStudentId(String studentId) async =>
      [];

  @override
  Future<void> recordPayment(FeePaymentModel payment) async {}

  @override
  Future<void> deletePayment(String paymentId) async {}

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

  @override
  Future<List<StudentFeeOverrideModel>> getStudentFeeOverrides({
    String? studentId,
  }) async =>
      [];

  @override
  Future<StudentFeeOverrideModel> createStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async =>
      override;

  @override
  Future<void> updateStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async {}

  @override
  Future<void> setStudentFeeOverrideActive(
    String overrideId,
    bool isActive,
  ) async {}
}

void main() {
  group('FeeCategory & FeeCategoryModel', () {
    test('copyWith preserves unmodified fields and updates specified fields', () {
      final createdAt = DateTime(2026, 12, 1);
      final category = FeeCategory(
        id: 'cat_1',
        nameEn: 'Admission Fee',
        nameUr: 'داخلہ فیس',
        nameAr: 'رسوم التسجيل',
        isRecurring: false,
        isActive: true,
        institutionId: 'inst_1',
        createdAt: createdAt,
      );

      final updated = category.copyWith(isActive: false, nameEn: 'Admission');

      expect(updated.id, 'cat_1');
      expect(updated.nameEn, 'Admission');
      expect(updated.nameUr, 'داخلہ فیس');
      expect(updated.nameAr, 'رسوم التسجيل');
      expect(updated.isRecurring, false);
      expect(updated.isActive, false);
      expect(updated.institutionId, 'inst_1');
      expect(updated.createdAt, createdAt);
    });

    test('toFirestore serializes trimmed fields and Timestamp', () {
      final createdAt = DateTime(2026, 12, 1, 10, 30);
      final model = FeeCategoryModel(
        id: 'cat_1',
        nameEn: '  Exam Fee  ',
        nameUr: '  امتحانی فیس  ',
        nameAr: '  رسوم الامتحان  ',
        isRecurring: false,
        isActive: true,
        institutionId: 'inst_1',
        createdAt: createdAt,
      );

      final map = model.toFirestore();
      expect(map['nameEn'], 'Exam Fee');
      expect(map['nameUr'], 'امتحانی فیس');
      expect(map['nameAr'], 'رسوم الامتحان');
      expect(map['isRecurring'], false);
      expect(map['isActive'], true);
      expect(map['institutionId'], 'inst_1');
      expect(map['createdAt'], isA<Timestamp>());
      expect((map['createdAt'] as Timestamp).toDate(), createdAt);
    });
  });

  group('FeeRepositoryImpl FeeCategory delegation', () {
    late FakeFeeRemoteDataSource fakeDataSource;
    late FeeRepositoryImpl repository;

    setUp(() {
      fakeDataSource = FakeFeeRemoteDataSource();
      repository = FeeRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('create, fetch, update, and activate/deactivate fee category', () async {
      final created = await repository.createFeeCategory(
        FeeCategory(
          id: '',
          nameEn: 'Monthly Tuition',
          nameUr: 'ماہانہ فیس',
          nameAr: 'الرسوم الشهرية',
          isRecurring: true,
          isActive: true,
          createdAt: DateTime(2026, 12, 1),
        ),
      );

      expect(created.id, 'cat_generated');
      expect(created.institutionId, 'inst_1');

      final fetched = await repository.getFeeCategories();
      expect(fetched.length, 1);
      expect(fetched.first.nameEn, 'Monthly Tuition');

      await repository.updateFeeCategory(
        created.copyWith(nameEn: 'Tuition Fee', isRecurring: true),
      );
      final afterUpdate = await repository.getFeeCategories();
      expect(afterUpdate.first.nameEn, 'Tuition Fee');

      await repository.setFeeCategoryActive(created.id, false);
      expect(fakeDataSource.lastUpdatedActiveId, created.id);
      expect(fakeDataSource.lastUpdatedActiveValue, false);
      final afterDeactivate = await repository.getFeeCategories();
      expect(afterDeactivate.first.isActive, false);
    });
  });
}
