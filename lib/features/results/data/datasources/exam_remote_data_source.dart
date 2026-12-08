import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exam_model.dart';

abstract class ExamRemoteDataSource {
  Future<List<ExamModel>> getExams({bool onlyActive = false});
  Future<ExamModel?> getExamById(String id);
  Future<void> addExam(ExamModel exam);
  Future<void> updateExam(ExamModel exam);
  Future<void> deleteExam(String id);
}

class ExamRemoteDataSourceImpl implements ExamRemoteDataSource {
  final FirebaseFirestore firestore;
  final String collectionPath = 'exams';
  final String? Function()? institutionIdResolver;

  ExamRemoteDataSourceImpl({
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
  Future<List<ExamModel>> getExams({bool onlyActive = false}) async {
    final instId = _requireInstitutionId();
    try {
      Query query = firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId);

      if (onlyActive) {
        query = query.where('isActive', isEqualTo: true);
      }

      final snapshot = await query.get();
      final exams = snapshot.docs.map((doc) => ExamModel.fromFirestore(doc)).toList();
      exams.sort((a, b) => b.startDate.compareTo(a.startDate));
      return exams;
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch exams: $e');
    }
  }

  @override
  Future<ExamModel?> getExamById(String id) async {
    final instId = _requireInstitutionId();
    try {
      final doc = await firestore.collection(collectionPath).doc(id).get();
      if (!doc.exists) return null;
      final exam = ExamModel.fromFirestore(doc);
      if (exam.institutionId != instId) {
        throw StateError('Exam does not belong to the current institution');
      }
      return exam;
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch exam $id: $e');
    }
  }

  @override
  Future<void> addExam(ExamModel exam) async {
    final instId = _requireInstitutionId();
    try {
      final examWithTenant = ExamModel(
        id: exam.id,
        nameEn: exam.nameEn,
        nameUr: exam.nameUr,
        nameAr: exam.nameAr,
        examType: exam.examType,
        academicYear: exam.academicYear,
        totalMarks: exam.totalMarks,
        passingMarks: exam.passingMarks,
        startDate: exam.startDate,
        endDate: exam.endDate,
        isActive: exam.isActive,
        createdAt: exam.createdAt,
        institutionId: instId,
      );

      final docRef = examWithTenant.id.isNotEmpty
          ? firestore.collection(collectionPath).doc(examWithTenant.id)
          : firestore.collection(collectionPath).doc();
      await docRef.set(examWithTenant.toFirestore());
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to add exam: $e');
    }
  }

  @override
  Future<void> updateExam(ExamModel exam) async {
    final instId = _requireInstitutionId();
    try {
      final docRef = firestore.collection(collectionPath).doc(exam.id);
      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Exam not found');
      }
      final existingData = doc.data() as Map<String, dynamic>? ?? {};
      final docInstitutionId = existingData['institutionId'] as String?;
      if (docInstitutionId != instId) {
        throw StateError('Cannot update exam belonging to another institution');
      }

      final examWithTenant = ExamModel(
        id: exam.id,
        nameEn: exam.nameEn,
        nameUr: exam.nameUr,
        nameAr: exam.nameAr,
        examType: exam.examType,
        academicYear: exam.academicYear,
        totalMarks: exam.totalMarks,
        passingMarks: exam.passingMarks,
        startDate: exam.startDate,
        endDate: exam.endDate,
        isActive: exam.isActive,
        createdAt: exam.createdAt,
        institutionId: instId,
      );

      await docRef.update(examWithTenant.toFirestore());
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to update exam: $e');
    }
  }

  @override
  Future<void> deleteExam(String id) async {
    final instId = _requireInstitutionId();
    try {
      final docRef = firestore.collection(collectionPath).doc(id);
      final doc = await docRef.get();
      if (!doc.exists) {
        return;
      }
      final existingData = doc.data() as Map<String, dynamic>? ?? {};
      final docInstitutionId = existingData['institutionId'] as String?;
      if (docInstitutionId != instId) {
        throw StateError('Cannot delete exam belonging to another institution');
      }

      await docRef.delete();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to delete exam: $e');
    }
  }
}
