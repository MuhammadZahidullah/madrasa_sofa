import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/lesson_progress.dart';
import '../models/lesson_progress_model.dart';

abstract class BookProgressRemoteDataSource {
  Future<List<LessonProgressModel>> getProgressByClass(String classId);
  Future<List<LessonProgressModel>> getProgressByClassAndSubject({
    required String classId,
    required String subjectId,
  });
  Future<List<LessonProgressModel>> getProgressByStudent(String studentId);
  Future<LessonProgressModel?> getProgressRecord({
    required String classId,
    required String subjectId,
    required String studentId,
  });
  Future<void> saveProgress(LessonProgress progress);
  Future<void> deleteProgress(String docId);

  /// Server-only read of one student's progress in [classId] (optionally a
  /// single [subjectId]). Throws on any failure (permission, network,
  /// timeout) instead of returning cached or empty data. Used by reports.
  /// Teachers must pass [subjectId]: their read rule requires the query to be
  /// constrained to an authorized class + subject.
  Future<List<LessonProgressModel>> getStudentProgressStrict({
    required String classId,
    required String studentId,
    String? subjectId,
  });
}

class BookProgressRemoteDataSourceImpl implements BookProgressRemoteDataSource {
  final FirebaseFirestore _firestore;
  static const String _collection = 'lessonProgress';
  final String? Function()? institutionIdResolver;

  BookProgressRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    this.institutionIdResolver,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  String _requireInstitutionId() {
    final id = institutionIdResolver != null ? institutionIdResolver!() : null;
    if (id == null || id.trim().isEmpty) {
      throw StateError('Missing institution context');
    }
    return id.trim();
  }

  @override
  Future<List<LessonProgressModel>> getProgressByClass(String classId) async {
    final instId = _requireInstitutionId();
    final snapshot = await _firestore
        .collection(_collection)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .get();

    return snapshot.docs
        .map((doc) => LessonProgressModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<List<LessonProgressModel>> getProgressByClassAndSubject({
    required String classId,
    required String subjectId,
  }) async {
    final instId = _requireInstitutionId();
    final snapshot = await _firestore
        .collection(_collection)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .where('subjectId', isEqualTo: subjectId)
        .get();

    return snapshot.docs
        .map((doc) => LessonProgressModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<List<LessonProgressModel>> getProgressByStudent(
      String studentId) async {
    final instId = _requireInstitutionId();
    final snapshot = await _firestore
        .collection(_collection)
        .where('institutionId', isEqualTo: instId)
        .where('studentId', isEqualTo: studentId)
        .get();

    return snapshot.docs
        .map((doc) => LessonProgressModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<LessonProgressModel?> getProgressRecord({
    required String classId,
    required String subjectId,
    required String studentId,
  }) async {
    final instId = _requireInstitutionId();
    final docId = LessonProgress.buildId(
      classId: classId,
      subjectId: subjectId,
      studentId: studentId,
    );
    final doc = await _firestore.collection(_collection).doc(docId).get();
    if (!doc.exists) return null;
    final model = LessonProgressModel.fromFirestore(doc);
    if (model.institutionId != instId) {
      throw StateError('Lesson progress does not belong to the current institution');
    }
    return model;
  }

  @override
  Future<void> saveProgress(LessonProgress progress) async {
    final instId = _requireInstitutionId();

    // Enforce validation before writing to Firestore.
    if (progress.completedLessons < 0) {
      throw ArgumentError('completedLessons must be >= 0');
    }
    if (progress.totalLessons <= 0) {
      throw ArgumentError('totalLessons must be > 0');
    }
    if (progress.completedLessons > progress.totalLessons) {
      throw ArgumentError(
          'completedLessons (${progress.completedLessons}) must be <= totalLessons (${progress.totalLessons})');
    }

    final docId = LessonProgress.buildId(
      classId: progress.classId,
      subjectId: progress.subjectId,
      studentId: progress.studentId,
    );

    final docRef = _firestore.collection(_collection).doc(docId);

    final model = LessonProgressModel(
      id: docId,
      studentId: progress.studentId,
      subjectId: progress.subjectId,
      classId: progress.classId,
      completedLessons: progress.completedLessons,
      totalLessons: progress.totalLessons,
      updatedBy: progress.updatedBy,
      updatedAt: progress.updatedAt,
      institutionId: instId,
    );

    await docRef.set(model.toFirestore());
  }

  @override
  Future<void> deleteProgress(String docId) async {
    final instId = _requireInstitutionId();
    final docRef = _firestore.collection(_collection).doc(docId);
    final existingDoc = await docRef.get();
    if (!existingDoc.exists) {
      return;
    }
    final existingData = existingDoc.data() as Map<String, dynamic>? ?? {};
    final existingInstId = existingData['institutionId'] as String?;
    if (existingInstId != null && existingInstId.isNotEmpty && existingInstId != instId) {
      throw StateError('Cannot delete lesson progress belonging to another institution');
    }
    await docRef.delete();
  }

  @override
  Future<List<LessonProgressModel>> getStudentProgressStrict({
    required String classId,
    required String studentId,
    String? subjectId,
  }) async {
    final instId = _requireInstitutionId();
    Query<Map<String, dynamic>> query = _firestore
        .collection(_collection)
        .where('institutionId', isEqualTo: instId)
        .where('classId', isEqualTo: classId)
        .where('studentId', isEqualTo: studentId);
    if (subjectId != null) {
      query = query.where('subjectId', isEqualTo: subjectId);
    }
    final snapshot = await query
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    return snapshot.docs
        .map((doc) => LessonProgressModel.fromFirestore(doc))
        .toList();
  }
}
