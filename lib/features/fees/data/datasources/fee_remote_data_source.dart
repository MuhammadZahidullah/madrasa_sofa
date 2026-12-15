import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../../domain/entities/student_fee_report.dart';
import '../../domain/entities/fee_structure.dart';
import '../../domain/entities/student_fee_override.dart';
import '../models/fee_category_model.dart';
import '../models/fee_payment_model.dart';
import '../models/fee_structure_model.dart';
import '../models/student_fee_override_model.dart';

abstract class FeeRemoteDataSource {
  Future<List<FeePaymentModel>> getPaymentsByClassId(String classId);
  Future<List<FeePaymentModel>> getPaymentsByStudentId(String studentId);
  Future<void> recordPayment(FeePaymentModel payment);
  Future<void> deletePayment(String paymentId);

  Future<List<FeeCategoryModel>> getFeeCategories();
  Future<FeeCategoryModel> createFeeCategory(FeeCategoryModel category);
  Future<void> updateFeeCategory(FeeCategoryModel category);
  Future<void> setFeeCategoryActive(String categoryId, bool isActive);

  Future<List<FeeStructureModel>> getFeeStructures({String? classId});
  Future<FeeStructureModel> createFeeStructure(FeeStructureModel structure);
  Future<void> updateFeeStructure(FeeStructureModel structure);
  Future<void> setFeeStructureActive(String structureId, bool isActive);

  Future<List<StudentFeeOverrideModel>> getStudentFeeOverrides({
    String? studentId,
  });
  Future<StudentFeeOverrideModel> createStudentFeeOverride(
    StudentFeeOverrideModel override,
  );
  Future<void> updateStudentFeeOverride(StudentFeeOverrideModel override);
  Future<void> setStudentFeeOverrideActive(String overrideId, bool isActive);
}

/// Server-only reads for the single-student fee report; throws on failure.
abstract class StudentFeeReportRemoteDataSource {
  Future<StudentFeeReportData> getStudentFeeReportData({
    required String studentId,
    required String classId,
  });
}

class FeeRemoteDataSourceImpl
    implements FeeRemoteDataSource, StudentFeeReportRemoteDataSource {
  final FirebaseFirestore firestore;
  final String? Function()? institutionIdResolver;

  FeeRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    this.institutionIdResolver,
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  String _requireInstitutionId() {
    final id = institutionIdResolver != null ? institutionIdResolver!() : null;
    if (id == null || id.trim().isEmpty) {
      throw StateError('Missing institution context');
    }
    return id.trim();
  }

  @override
  Future<List<FeePaymentModel>> getPaymentsByClassId(String classId) async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('feePayments')
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .get();

    final payments = snapshot.docs
        .map((doc) => FeePaymentModel.fromFirestore(doc))
        .toList();

    payments.sort((a, b) => b.date.compareTo(a.date));
    return payments;
  }

  @override
  Future<List<FeePaymentModel>> getPaymentsByStudentId(String studentId) async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('feePayments')
        .where('institutionId', isEqualTo: instId)
        .where('studentId', isEqualTo: studentId)
        .get();

    final payments = snapshot.docs
        .map((doc) => FeePaymentModel.fromFirestore(doc))
        .toList();

    payments.sort((a, b) => b.date.compareTo(a.date));
    return payments;
  }

  @override
  Future<void> recordPayment(FeePaymentModel payment) async {
    final instId = _requireInstitutionId();
    final paymentWithTenant = FeePaymentModel(
      id: payment.id,
      studentId: payment.studentId,
      classId: payment.classId,
      amount: payment.amount,
      date: payment.date,
      createdAt: payment.createdAt,
      recordedBy: payment.recordedBy,
      institutionId: instId,
      categoryId: payment.categoryId,
      billingMonth: payment.billingMonth,
    );

    if (paymentWithTenant.id.isNotEmpty) {
      final docRef = firestore.collection('feePayments').doc(paymentWithTenant.id);
      final existingDoc = await docRef.get();
      if (existingDoc.exists) {
        final existingData = existingDoc.data() ?? {};
        final existingInstId = existingData['institutionId'] as String?;
        if (existingInstId != null && existingInstId.isNotEmpty && existingInstId != instId) {
          throw StateError('Cannot update fee payment belonging to another institution');
        }
      }
      await docRef.set(paymentWithTenant.toFirestore());
    } else {
      await firestore
          .collection('feePayments')
          .add(paymentWithTenant.toFirestore());
    }
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('feePayments').doc(paymentId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      return;
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null && existingInstId.isNotEmpty && existingInstId != instId) {
      throw StateError('Cannot delete fee payment belonging to another institution');
    }
    await docRef.delete();
  }

  @override
  Future<List<FeeCategoryModel>> getFeeCategories() async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('feeCategories')
        .where('institutionId', isEqualTo: instId)
        .get();

    final categories = snapshot.docs
        .map((doc) => FeeCategoryModel.fromFirestore(doc))
        .toList();

    categories.sort(
      (a, b) => a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase()),
    );
    return categories;
  }

  @override
  Future<FeeCategoryModel> createFeeCategory(FeeCategoryModel category) async {
    final instId = _requireInstitutionId();
    if (category.nameEn.trim().isEmpty) {
      throw ArgumentError('Fee category English name is required');
    }

    final collection = firestore.collection('feeCategories');
    final docRef = category.id.trim().isNotEmpty
        ? collection.doc(category.id.trim())
        : collection.doc();

    final categoryWithTenant = FeeCategoryModel(
      id: docRef.id,
      nameEn: category.nameEn.trim(),
      nameUr: category.nameUr.trim(),
      nameAr: category.nameAr.trim(),
      isRecurring: category.isRecurring,
      isActive: category.isActive,
      institutionId: instId,
      createdAt: category.createdAt,
    );

    await docRef.set(categoryWithTenant.toFirestore());
    return categoryWithTenant;
  }

  @override
  Future<void> updateFeeCategory(FeeCategoryModel category) async {
    final instId = _requireInstitutionId();
    final categoryId = category.id.trim();
    if (categoryId.isEmpty) {
      throw ArgumentError('Fee category ID is required for update');
    }
    if (category.nameEn.trim().isEmpty) {
      throw ArgumentError('Fee category English name is required');
    }

    final docRef = firestore.collection('feeCategories').doc(categoryId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Fee category not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError('Cannot update fee category belonging to another institution');
    }

    await docRef.update({
      'nameEn': category.nameEn.trim(),
      'nameUr': category.nameUr.trim(),
      'nameAr': category.nameAr.trim(),
      'isRecurring': category.isRecurring,
      'isActive': category.isActive,
    });
  }

  @override
  Future<void> setFeeCategoryActive(String categoryId, bool isActive) async {
    final instId = _requireInstitutionId();
    final trimmedId = categoryId.trim();
    if (trimmedId.isEmpty) {
      throw ArgumentError('Fee category ID is required');
    }

    final docRef = firestore.collection('feeCategories').doc(trimmedId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Fee category not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError('Cannot update fee category belonging to another institution');
    }

    await docRef.update({'isActive': isActive});
  }

  @override
  Future<List<FeeStructureModel>> getFeeStructures({String? classId}) async {
    final instId = _requireInstitutionId();
    Query<Map<String, dynamic>> query = firestore
        .collection('feeStructures')
        .where('institutionId', isEqualTo: instId);

    final trimmedClassId = classId?.trim();
    if (trimmedClassId != null && trimmedClassId.isNotEmpty) {
      query = query.where('classId', isEqualTo: trimmedClassId);
    }

    final snapshot = await query.get();
    final structures = snapshot.docs
        .map((doc) => FeeStructureModel.fromFirestore(doc))
        .toList();

    structures.sort((a, b) {
      final classCmp = a.classId.compareTo(b.classId);
      if (classCmp != 0) return classCmp;
      return a.categoryId.compareTo(b.categoryId);
    });
    return structures;
  }

  @override
  Future<FeeStructureModel> createFeeStructure(
    FeeStructureModel structure,
  ) async {
    final instId = _requireInstitutionId();
    final classId = structure.classId.trim();
    final categoryId = structure.categoryId.trim();

    if (classId.isEmpty) {
      throw ArgumentError('Class ID is required');
    }
    if (categoryId.isEmpty) {
      throw ArgumentError('Fee category ID is required');
    }
    if (structure.amount < 0) {
      throw ArgumentError('Fee structure amount must be >= 0');
    }

    final deterministicId = FeeStructure.buildId(
      classId: classId,
      categoryId: categoryId,
    );
    final existingStructures = await getFeeStructures(classId: classId);
    if (existingStructures.any(
      (s) => s.id == deterministicId || s.categoryId.trim() == categoryId,
    )) {
      throw StateError(
        'Fee structure already exists for this class and fee category',
      );
    }

    final docRef = firestore.collection('feeStructures').doc(deterministicId);
    final now = DateTime.now();
    final structureWithTenant = FeeStructureModel(
      id: deterministicId,
      institutionId: instId,
      classId: classId,
      categoryId: categoryId,
      amount: structure.amount,
      isActive: structure.isActive,
      createdAt: structure.createdAt,
      updatedAt: now,
    );

    await docRef.set(structureWithTenant.toFirestore());
    return structureWithTenant;
  }

  @override
  Future<void> updateFeeStructure(FeeStructureModel structure) async {
    final instId = _requireInstitutionId();
    final classId = structure.classId.trim();
    final categoryId = structure.categoryId.trim();
    final structureId = structure.id.trim().isNotEmpty
        ? structure.id.trim()
        : FeeStructure.buildId(classId: classId, categoryId: categoryId);

    if (structureId.isEmpty) {
      throw ArgumentError('Fee structure ID is required for update');
    }
    if (structure.amount < 0) {
      throw ArgumentError('Fee structure amount must be >= 0');
    }

    final docRef = firestore.collection('feeStructures').doc(structureId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Fee structure not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError(
        'Cannot update fee structure belonging to another institution',
      );
    }

    await docRef.update({
      'amount': structure.amount,
      'isActive': structure.isActive,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<void> setFeeStructureActive(String structureId, bool isActive) async {
    final instId = _requireInstitutionId();
    final trimmedId = structureId.trim();
    if (trimmedId.isEmpty) {
      throw ArgumentError('Fee structure ID is required');
    }

    final docRef = firestore.collection('feeStructures').doc(trimmedId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Fee structure not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError(
        'Cannot update fee structure belonging to another institution',
      );
    }

    await docRef.update({
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> _verifyStudentAndCategoryTenant({
    required String institutionId,
    required String studentId,
    required String categoryId,
  }) async {
    final studentDoc =
        await firestore.collection('students').doc(studentId).get();
    if (!studentDoc.exists) {
      throw StateError('Student not found');
    }
    final studentInstId = (studentDoc.data() ?? {})['institutionId'] as String?;
    if (studentInstId != institutionId) {
      throw StateError('Student does not belong to the current institution');
    }

    final categoryDoc =
        await firestore.collection('feeCategories').doc(categoryId).get();
    if (!categoryDoc.exists) {
      throw StateError('Fee category not found');
    }
    final categoryInstId =
        (categoryDoc.data() ?? {})['institutionId'] as String?;
    if (categoryInstId != institutionId) {
      throw StateError(
        'Fee category does not belong to the current institution',
      );
    }
  }

  @override
  Future<List<StudentFeeOverrideModel>> getStudentFeeOverrides({
    String? studentId,
  }) async {
    final instId = _requireInstitutionId();
    Query<Map<String, dynamic>> query = firestore
        .collection('studentFeeOverrides')
        .where('institutionId', isEqualTo: instId);

    final trimmedStudentId = studentId?.trim();
    if (trimmedStudentId != null && trimmedStudentId.isNotEmpty) {
      query = query.where('studentId', isEqualTo: trimmedStudentId);
    }

    final snapshot = await query.get();
    final overrides = snapshot.docs
        .map((doc) => StudentFeeOverrideModel.fromFirestore(doc))
        .toList();

    overrides.sort((a, b) {
      final studentCmp = a.studentId.compareTo(b.studentId);
      if (studentCmp != 0) return studentCmp;
      return a.categoryId.compareTo(b.categoryId);
    });
    return overrides;
  }

  @override
  Future<StudentFeeOverrideModel> createStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async {
    final instId = _requireInstitutionId();
    final studentId = override.studentId.trim();
    final categoryId = override.categoryId.trim();

    if (studentId.isEmpty) {
      throw ArgumentError('Student ID is required');
    }
    if (categoryId.isEmpty) {
      throw ArgumentError('Fee category ID is required');
    }
    if (override.customAmount != null && override.customAmount! < 0) {
      throw ArgumentError('Custom amount must be >= 0');
    }
    if (override.discountAmount < 0) {
      throw ArgumentError('Discount amount must be >= 0');
    }

    await _verifyStudentAndCategoryTenant(
      institutionId: instId,
      studentId: studentId,
      categoryId: categoryId,
    );

    final deterministicId = StudentFeeOverride.buildId(
      studentId: studentId,
      categoryId: categoryId,
    );
    final docRef =
        firestore.collection('studentFeeOverrides').doc(deterministicId);
    final existingDoc = await docRef.get();
    if (existingDoc.exists) {
      throw StateError(
        'Fee override already exists for this student and fee category',
      );
    }

    final now = DateTime.now();
    final overrideWithTenant = StudentFeeOverrideModel(
      id: deterministicId,
      institutionId: instId,
      studentId: studentId,
      categoryId: categoryId,
      customAmount: override.customAmount,
      discountAmount: override.discountAmount,
      isActive: override.isActive,
      createdAt: override.createdAt,
      updatedAt: now,
    );

    await docRef.set(overrideWithTenant.toFirestore());
    return overrideWithTenant;
  }

  @override
  Future<void> updateStudentFeeOverride(
    StudentFeeOverrideModel override,
  ) async {
    final instId = _requireInstitutionId();
    final studentId = override.studentId.trim();
    final categoryId = override.categoryId.trim();
    final overrideId = override.id.trim().isNotEmpty
        ? override.id.trim()
        : StudentFeeOverride.buildId(
            studentId: studentId,
            categoryId: categoryId,
          );

    if (overrideId.isEmpty) {
      throw ArgumentError('Fee override ID is required for update');
    }
    if (override.customAmount != null && override.customAmount! < 0) {
      throw ArgumentError('Custom amount must be >= 0');
    }
    if (override.discountAmount < 0) {
      throw ArgumentError('Discount amount must be >= 0');
    }

    final docRef = firestore.collection('studentFeeOverrides').doc(overrideId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Student fee override not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError(
        'Cannot update student fee override belonging to another institution',
      );
    }

    await docRef.update({
      'customAmount': override.customAmount,
      'discountAmount': override.discountAmount,
      'isActive': override.isActive,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<void> setStudentFeeOverrideActive(
    String overrideId,
    bool isActive,
  ) async {
    final instId = _requireInstitutionId();
    final trimmedId = overrideId.trim();
    if (trimmedId.isEmpty) {
      throw ArgumentError('Fee override ID is required');
    }

    final docRef = firestore.collection('studentFeeOverrides').doc(trimmedId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      throw StateError('Student fee override not found');
    }
    final existingData = existingDoc.data() ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null &&
        existingInstId.isNotEmpty &&
        existingInstId != instId) {
      throw StateError(
        'Cannot update student fee override belonging to another institution',
      );
    }

    await docRef.update({
      'isActive': isActive,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  static const Duration _reportReadTimeout = Duration(seconds: 15);
  static const GetOptions _serverOnly = GetOptions(source: Source.server);

  /// Reads the same queries the admin Fees screen uses (institution-scoped,
  /// admin-only by the Firestore rules), from the server only, so an offline
  /// or denied read fails instead of returning cached or empty data.
  @override
  Future<StudentFeeReportData> getStudentFeeReportData({
    required String studentId,
    required String classId,
  }) async {
    final instId = _requireInstitutionId();
    final sid = studentId.trim();
    final cid = classId.trim();
    if (sid.isEmpty || cid.isEmpty) {
      throw ArgumentError('studentId and classId are required');
    }
    Future<QuerySnapshot<Map<String, dynamic>>> read(
      Query<Map<String, dynamic>> query,
    ) =>
        query.get(_serverOnly).timeout(_reportReadTimeout);

    final results = await Future.wait([
      read(firestore
          .collection('feeCategories')
          .where('institutionId', isEqualTo: instId)),
      read(firestore
          .collection('feeStructures')
          .where('institutionId', isEqualTo: instId)
          .where('classId', isEqualTo: cid)),
      read(firestore
          .collection('studentFeeOverrides')
          .where('institutionId', isEqualTo: instId)
          .where('studentId', isEqualTo: sid)),
      read(firestore
          .collection('feePayments')
          .where('institutionId', isEqualTo: instId)
          .where('studentId', isEqualTo: sid)),
    ]);

    return StudentFeeReportData(
      categories:
          results[0].docs.map(FeeCategoryModel.fromFirestore).toList(),
      structures:
          results[1].docs.map(FeeStructureModel.fromFirestore).toList(),
      overrides:
          results[2].docs.map(StudentFeeOverrideModel.fromFirestore).toList(),
      payments: results[3].docs.map(FeePaymentModel.fromFirestore).toList(),
    );
  }
}
