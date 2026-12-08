import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subject_model.dart';

abstract class SubjectRemoteDataSource {
  Future<List<SubjectModel>> getSubjects();
  Future<SubjectModel> getSubjectById(String id);
  Future<void> addSubject(SubjectModel subject);
  Future<void> updateSubject(SubjectModel subject);
  Future<void> deleteSubject(String id);
}

class SubjectRemoteDataSourceImpl implements SubjectRemoteDataSource {
  final FirebaseFirestore firestore;
  final String? Function()? institutionIdResolver;

  SubjectRemoteDataSourceImpl({
    required this.firestore,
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
  Future<List<SubjectModel>> getSubjects() async {
    final instId = _requireInstitutionId();
    final snapshot = await firestore
        .collection('subjects')
        .where('institutionId', isEqualTo: instId)
        .get();
    final list =
        snapshot.docs.map((doc) => SubjectModel.fromFirestore(doc)).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<SubjectModel> getSubjectById(String id) async {
    final instId = _requireInstitutionId();
    final doc = await firestore.collection('subjects').doc(id).get();
    if (!doc.exists) {
      throw Exception('Subject not found');
    }
    final subject = SubjectModel.fromFirestore(doc);
    if (subject.institutionId != instId) {
      throw StateError('Subject does not belong to the current institution');
    }
    return subject;
  }

  @override
  Future<void> addSubject(SubjectModel subject) async {
    final instId = _requireInstitutionId();
    final subjectWithTenant = SubjectModel(
      id: subject.id,
      nameEn: subject.nameEn,
      nameUr: subject.nameUr,
      nameAr: subject.nameAr,
      isActive: subject.isActive,
      createdAt: subject.createdAt,
      institutionId: instId,
    );
    final docRef = subjectWithTenant.id.isEmpty
        ? firestore.collection('subjects').doc()
        : firestore.collection('subjects').doc(subjectWithTenant.id);
    await docRef.set(subjectWithTenant.toFirestore());
  }

  @override
  Future<void> updateSubject(SubjectModel subject) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('subjects').doc(subject.id);
    final doc = await docRef.get();
    if (!doc.exists) {
      throw Exception('Subject not found');
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot update subject belonging to another institution');
    }

    final updatedSubject = SubjectModel(
      id: subject.id,
      nameEn: subject.nameEn,
      nameUr: subject.nameUr,
      nameAr: subject.nameAr,
      isActive: subject.isActive,
      createdAt: subject.createdAt,
      institutionId: instId,
    );
    await docRef.update(updatedSubject.toFirestore());
  }

  @override
  Future<void> deleteSubject(String id) async {
    final instId = _requireInstitutionId();
    final docRef = firestore.collection('subjects').doc(id);
    final doc = await docRef.get();
    if (!doc.exists) {
      return;
    }
    final existingData = doc.data() as Map<String, dynamic>? ?? {};
    final docInstitutionId = existingData['institutionId'] as String?;
    if (docInstitutionId != instId) {
      throw StateError('Cannot delete subject belonging to another institution');
    }
    await docRef.delete();
  }
}
