import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mark.dart';
import '../models/mark_model.dart';

abstract class MarksRemoteDataSource {
  Future<List<MarkModel>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  });

  Future<List<MarkModel>> getMarksForStudent(String studentId);

  Future<List<MarkModel>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  });

  Future<void> saveMarks(List<MarkModel> marks);
}

class MarksRemoteDataSourceImpl implements MarksRemoteDataSource {
  final FirebaseFirestore firestore;
  final String collectionPath = 'marks';
  final String? Function()? institutionIdResolver;

  MarksRemoteDataSourceImpl({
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
  Future<List<MarkModel>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  }) async {
    final instId = _requireInstitutionId();
    try {
      final snapshot = await firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId)
          .where('classId', isEqualTo: classId)
          .where('subjectId', isEqualTo: subjectId)
          .where('examId', isEqualTo: examId)
          .get();

      return snapshot.docs.map((doc) => MarkModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch marks for class, subject, and exam: $e');
    }
  }

  @override
  Future<List<MarkModel>> getMarksForStudent(String studentId) async {
    final instId = _requireInstitutionId();
    try {
      final snapshot = await firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId)
          .where('studentId', isEqualTo: studentId)
          .get();

      return snapshot.docs.map((doc) => MarkModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch marks for student $studentId: $e');
    }
  }

  @override
  Future<List<MarkModel>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  }) async {
    final instId = _requireInstitutionId();
    try {
      final snapshot = await firestore
          .collection(collectionPath)
          .where('institutionId', isEqualTo: instId)
          .where('classId', isEqualTo: classId)
          .where('examId', isEqualTo: examId)
          .get();

      return snapshot.docs.map((doc) => MarkModel.fromFirestore(doc)).toList();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to fetch marks for class and exam: $e');
    }
  }

  @override
  Future<void> saveMarks(List<MarkModel> marks) async {
    if (marks.isEmpty) return;
    final instId = _requireInstitutionId();

    try {
      final batch = firestore.batch();
      final collection = firestore.collection(collectionPath);
      final now = DateTime.now();

      for (final mark in marks) {
        final deterministicId = Mark.generateId(
          examId: mark.examId,
          classId: mark.classId,
          subjectId: mark.subjectId,
          studentId: mark.studentId,
        );

        final docRef = collection.doc(deterministicId);

        final updatedModel = MarkModel(
          id: deterministicId,
          examId: mark.examId,
          classId: mark.classId,
          subjectId: mark.subjectId,
          studentId: mark.studentId,
          teacherId: mark.teacherId,
          obtainedMarks: mark.obtainedMarks,
          totalMarks: mark.totalMarks,
          isAbsent: mark.isAbsent,
          remarks: mark.remarks,
          createdAt: mark.createdAt,
          updatedAt: now,
          institutionId: instId,
        );

        batch.set(docRef, updatedModel.toFirestore(), SetOptions(merge: true));
      }

      await batch.commit();
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Failed to save marks: $e');
    }
  }
}
