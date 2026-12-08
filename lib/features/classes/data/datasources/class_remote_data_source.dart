import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/madrasa_class_model.dart';

abstract class ClassRemoteDataSource {
  Future<List<MadrasaClassModel>> getClasses();
  Future<void> addClass(MadrasaClassModel classModel);
  Future<void> updateClass(MadrasaClassModel classModel);
  Future<void> deleteClass(String classId);
  Future<void> seedClasses();
  Future<bool> hasStudentsInClass(String classId);
}

class ClassRemoteDataSourceImpl implements ClassRemoteDataSource {
  final FirebaseFirestore firestore;
  final String? Function()? institutionIdResolver;

  ClassRemoteDataSourceImpl(
    this.firestore, {
    this.institutionIdResolver,
  });

  String _requireInstitutionId() {
    final id = institutionIdResolver != null ? institutionIdResolver!() : null;
    if (id == null || id.trim().isEmpty) {
      throw StateError('Missing institution context');
    }
    return id.trim();
  }

  @override
  Future<List<MadrasaClassModel>> getClasses() async {
    final instId = _requireInstitutionId();
    final query = firestore
        .collection('classes')
        .where('institutionId', isEqualTo: instId);

    try {
      final snapshot = await query.get();
      final list = snapshot.docs
          .map((doc) => MadrasaClassModel.fromFirestore(doc))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    } catch (e) {
      if (e is StateError) rethrow;
      // Fallback to cache if server query failed or device is offline
      try {
        final fallback = await query.get(const GetOptions(source: Source.cache));
        if (fallback.docs.isNotEmpty) {
          final list = fallback.docs
              .map((doc) => MadrasaClassModel.fromFirestore(doc))
              .toList();
          list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          return list;
        }
      } catch (_) {}

      throw Exception('no-offline-data');
    }
  }

  @override
  Future<void> addClass(MadrasaClassModel classModel) async {
    final instId = _requireInstitutionId();
    final classWithTenant = MadrasaClassModel(
      id: classModel.id,
      nameEn: classModel.nameEn,
      nameUr: classModel.nameUr,
      nameAr: classModel.nameAr,
      sortOrder: classModel.sortOrder,
      isActive: classModel.isActive,
      monthlyFee: classModel.monthlyFee,
      createdAt: classModel.createdAt,
      institutionId: instId,
    );
    final docRef = classWithTenant.id.isEmpty
        ? firestore.collection('classes').doc()
        : firestore.collection('classes').doc(classWithTenant.id);
    await docRef.set(classWithTenant.toFirestore());
  }

  @override
  Future<void> updateClass(MadrasaClassModel classModel) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('classes').doc(classModel.id);
    final doc = await docRef.get();
    if (!doc.exists) {
      throw Exception('Class not found');
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot update class belonging to another institution');
    }

    final classWithTenant = MadrasaClassModel(
      id: classModel.id,
      nameEn: classModel.nameEn,
      nameUr: classModel.nameUr,
      nameAr: classModel.nameAr,
      sortOrder: classModel.sortOrder,
      isActive: classModel.isActive,
      monthlyFee: classModel.monthlyFee,
      createdAt: classModel.createdAt,
      institutionId: instId,
    );
    await docRef.update(classWithTenant.toFirestore());
  }

  @override
  Future<void> deleteClass(String classId) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('classes').doc(classId);
    final doc = await docRef.get();
    if (!doc.exists) {
      return;
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot delete class belonging to another institution');
    }
    await docRef.delete();
  }

  @override
  Future<bool> hasStudentsInClass(String classId) async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('students')
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  @override
  Future<void> seedClasses() async {
    final instId = _requireInstitutionId();
    final query = firestore
        .collection('classes')
        .where('institutionId', isEqualTo: instId)
        .limit(1);

    try {
      final existing = await query.get();
      if (existing.docs.isNotEmpty) {
        return; // Already seeded for this institution
      }
    } catch (_) {
      // If offline or network unavailable, check cache before attempting seed
      try {
        final cached = await query.get(const GetOptions(source: Source.cache));
        if (cached.docs.isNotEmpty) {
          return;
        }
      } catch (_) {}
      return;
    }

    final batch = firestore.batch();

    final defaultClasses = [
      {
        'id': 'class_1',
        'nameEn': 'Class 1st',
        'nameUr': 'درجہ اول',
        'nameAr': 'الدرجة الأولى',
        'sortOrder': 1,
      },
      {
        'id': 'class_2',
        'nameEn': 'Class 2nd',
        'nameUr': 'درجہ دوم',
        'nameAr': 'الدرجة الثانية',
        'sortOrder': 2,
      },
      {
        'id': 'class_3',
        'nameEn': 'Class 3rd',
        'nameUr': 'درجہ سوم',
        'nameAr': 'الدرجة الثالثة',
        'sortOrder': 3,
      },
      {
        'id': 'class_4',
        'nameEn': 'Class 4th',
        'nameUr': 'درجہ چہارم',
        'nameAr': 'الدرجة الرابعة',
        'sortOrder': 4,
      },
      {
        'id': 'class_5',
        'nameEn': 'Class 5th',
        'nameUr': 'درجہ پنجم',
        'nameAr': 'الدرجة الخامسة',
        'sortOrder': 5,
      },
      {
        'id': 'class_6',
        'nameEn': 'Class 6th',
        'nameUr': 'درجہ ششم',
        'nameAr': 'الدرجة السادسة',
        'sortOrder': 6,
      },
      {
        'id': 'class_7',
        'nameEn': 'Class 7th',
        'nameUr': 'درجہ ہفتم',
        'nameAr': 'الدرجة السابعة',
        'sortOrder': 7,
      },
      {
        'id': 'class_8',
        'nameEn': 'Class 8th',
        'nameUr': 'درجہ ہشتم',
        'nameAr': 'الدرجة الثامنة',
        'sortOrder': 8,
      },
    ];

    for (final cls in defaultClasses) {
      final docId = instId == 'inst_madrasa_soffa'
          ? (cls['id'] as String)
          : '${instId}_${cls['id']}';
      final docRef = firestore.collection('classes').doc(docId);
      batch.set(
        docRef,
        {
          'nameEn': cls['nameEn'],
          'nameUr': cls['nameUr'],
          'nameAr': cls['nameAr'],
          'sortOrder': cls['sortOrder'],
          'isActive': true,
          'institutionId': instId,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }
}
