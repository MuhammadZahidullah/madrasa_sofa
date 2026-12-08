import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/fees/data/datasources/fee_remote_data_source.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_category_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_payment_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/fee_structure_model.dart';
import 'package:madrasa_soffa/features/fees/data/models/student_fee_override_model.dart';
import 'package:madrasa_soffa/features/fees/data/repositories/fee_repository_impl.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';

class FakeFeeStructureRemoteDataSource implements FeeRemoteDataSource {
  final List<FeeStructureModel> structures = [];
  String? lastToggledId;
  bool? lastToggledActive;

  @override
  Future<List<FeeStructureModel>> getFeeStructures({String? classId}) async {
    if (classId != null && classId.isNotEmpty) {
      return structures.where((s) => s.classId == classId).toList();
    }
    return List<FeeStructureModel>.from(structures);
  }

  @override
  Future<FeeStructureModel> createFeeStructure(
    FeeStructureModel structure,
  ) async {
    final docId = FeeStructure.buildId(
      classId: structure.classId,
      categoryId: structure.categoryId,
    );
    if (structures.any((s) => s.id == docId)) {
      throw StateError(
        'Fee structure already exists for this class and fee category',
      );
    }
    final created = FeeStructureModel(
      id: docId,
      institutionId: structure.institutionId ?? 'inst_1',
      classId: structure.classId.trim(),
      categoryId: structure.categoryId.trim(),
      amount: structure.amount,
      isActive: structure.isActive,
      createdAt: structure.createdAt,
      updatedAt: structure.updatedAt,
    );
    structures.add(created);
    return created;
  }

  @override
  Future<void> updateFeeStructure(FeeStructureModel structure) async {
    final idx = structures.indexWhere((s) => s.id == structure.id);
    if (idx != -1) {
      structures[idx] = structure;
    }
  }

  @override
  Future<void> setFeeStructureActive(String structureId, bool isActive) async {
    lastToggledId = structureId;
    lastToggledActive = isActive;
    final idx = structures.indexWhere((s) => s.id == structureId);
    if (idx != -1) {
      final existing = structures[idx];
      structures[idx] = FeeStructureModel(
        id: existing.id,
        institutionId: existing.institutionId,
        classId: existing.classId,
        categoryId: existing.categoryId,
        amount: existing.amount,
        isActive: isActive,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }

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
  Future<List<FeePaymentModel>> getPaymentsByClassId(String classId) async => [];

  @override
  Future<List<FeePaymentModel>> getPaymentsByStudentId(String studentId) async =>
      [];

  @override
  Future<void> recordPayment(FeePaymentModel payment) async {}

  @override
  Future<void> deletePayment(String paymentId) async {}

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
  group('FeeStructure & FeeStructureModel', () {
    test('buildId generates deterministic {classId}_{categoryId} ID', () {
      expect(
        FeeStructure.buildId(classId: ' class_1 ', categoryId: ' cat_tuition '),
        'class_1_cat_tuition',
      );
    });

    test('toFirestore serializes all required fields and Timestamps', () {
      final createdAt = DateTime(2026, 12, 1, 9, 0);
      final updatedAt = DateTime(2026, 12, 2, 10, 0);
      final model = FeeStructureModel(
        id: 'class_1_cat_1',
        institutionId: 'inst_1',
        classId: ' class_1 ',
        categoryId: ' cat_1 ',
        amount: 1500.0,
        isActive: true,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final map = model.toFirestore();
      expect(map['institutionId'], 'inst_1');
      expect(map['classId'], 'class_1');
      expect(map['categoryId'], 'cat_1');
      expect(map['amount'], 1500.0);
      expect(map['isActive'], true);
      expect((map['createdAt'] as Timestamp).toDate(), createdAt);
      expect((map['updatedAt'] as Timestamp).toDate(), updatedAt);
    });
  });

  group('FeeRepositoryImpl FeeStructure delegation', () {
    late FakeFeeStructureRemoteDataSource fakeDataSource;
    late FeeRepositoryImpl repository;

    setUp(() {
      fakeDataSource = FakeFeeStructureRemoteDataSource();
      repository = FeeRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('create, fetch (all & by class), update, toggle active, and reject duplicate', () async {
      final now = DateTime(2026, 12, 1);
      final created = await repository.createFeeStructure(
        FeeStructure(
          id: '',
          classId: 'class_1',
          categoryId: 'cat_tuition',
          amount: 1200.0,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(created.id, 'class_1_cat_tuition');
      expect(created.institutionId, 'inst_1');

      // Duplicate class + category must throw
      await expectLater(
        () => repository.createFeeStructure(
          FeeStructure(
            id: '',
            classId: 'class_1',
            categoryId: 'cat_tuition',
            amount: 1400.0,
            isActive: true,
            createdAt: now,
            updatedAt: now,
          ),
        ),
        throwsStateError,
      );

      final all = await repository.getFeeStructures();
      expect(all.length, 1);

      final byClass1 = await repository.getFeeStructures(classId: 'class_1');
      expect(byClass1.length, 1);
      final byClass2 = await repository.getFeeStructures(classId: 'class_2');
      expect(byClass2, isEmpty);

      await repository.updateFeeStructure(created.copyWith(amount: 1350.0));
      final afterUpdate = await repository.getFeeStructures(classId: 'class_1');
      expect(afterUpdate.first.amount, 1350.0);

      await repository.setFeeStructureActive(created.id, false);
      expect(fakeDataSource.lastToggledId, 'class_1_cat_tuition');
      expect(fakeDataSource.lastToggledActive, false);
      final afterDeactivate = await repository.getFeeStructures();
      expect(afterDeactivate.first.isActive, false);
    });
  });

  group('FeeRemoteDataSourceImpl createFeeStructure regression', () {
    test('does not read non-existent docId before set and writes valid fields', () async {
      final store = <String, Map<String, dynamic>>{};
      final firestore = _FakeFeeStructureFirestore(store);
      final dataSource = FeeRemoteDataSourceImpl(
        firestore: firestore,
        institutionIdResolver: () => 'inst_1',
      );
      final now = DateTime(2026, 12, 8);

      final created = await dataSource.createFeeStructure(
        FeeStructureModel(
          id: 'class_1_cat_tuition',
          classId: 'class_1',
          categoryId: 'cat_tuition',
          amount: 1500.0,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(created.id, 'class_1_cat_tuition');
      expect(created.institutionId, 'inst_1');
      expect(store.containsKey('class_1_cat_tuition'), isTrue);
      expect(store['class_1_cat_tuition']!.keys.toSet(), {
        'institutionId',
        'classId',
        'categoryId',
        'amount',
        'isActive',
        'createdAt',
        'updatedAt',
      });

      // Second create for same class + category still rejects duplicates via query.
      await expectLater(
        () => dataSource.createFeeStructure(
          FeeStructureModel(
            id: 'class_1_cat_tuition',
            classId: 'class_1',
            categoryId: 'cat_tuition',
            amount: 1800.0,
            isActive: true,
            createdAt: now,
            updatedAt: now,
          ),
        ),
        throwsStateError,
      );
    });
  });
}

// ignore: subtype_of_sealed_class
class _FakeFeeStructureFirestore implements FirebaseFirestore {
  final Map<String, Map<String, dynamic>> store;
  _FakeFeeStructureFirestore(this.store);

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    return _FakeCollectionRef(store);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollectionRef extends _FakeQuery
    implements CollectionReference<Map<String, dynamic>> {
  _FakeCollectionRef(super.store);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    return _FakeDocRef(store, path!);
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
    if (!store.containsKey(id)) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'Simulated rule denial on non-existent document get()',
      );
    }
    return _FakeQueryDocSnapshot(id, store[id]!);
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
  bool get exists => true;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
