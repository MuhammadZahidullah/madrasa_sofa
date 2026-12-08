import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/lesson_progress.dart';

/// Firestore serialization model for a [LessonProgress] entity.
///
/// Firestore collection: /lessonProgress
/// Document ID: {classId}_{subjectId}_{studentId}  (deterministic)
class LessonProgressModel extends LessonProgress {
  const LessonProgressModel({
    required super.id,
    required super.studentId,
    required super.subjectId,
    required super.classId,
    required super.completedLessons,
    required super.totalLessons,
    required super.updatedBy,
    required super.updatedAt,
    super.institutionId,
  });

  factory LessonProgressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonProgressModel(
      id: doc.id,
      studentId: (data['studentId'] as String?) ?? '',
      subjectId: (data['subjectId'] as String?) ?? '',
      classId: (data['classId'] as String?) ?? '',
      completedLessons: (data['completedLessons'] as num?)?.toInt() ?? 0,
      totalLessons: (data['totalLessons'] as num?)?.toInt() ?? 0,
      updatedBy: (data['updatedBy'] as String?) ?? '',
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      institutionId: data['institutionId'] as String?,
    );
  }

  factory LessonProgressModel.fromEntity(LessonProgress entity) {
    return LessonProgressModel(
      id: entity.id,
      studentId: entity.studentId,
      subjectId: entity.subjectId,
      classId: entity.classId,
      completedLessons: entity.completedLessons,
      totalLessons: entity.totalLessons,
      updatedBy: entity.updatedBy,
      updatedAt: entity.updatedAt,
      institutionId: entity.institutionId,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'subjectId': subjectId,
      'classId': classId,
      'completedLessons': completedLessons,
      'totalLessons': totalLessons,
      'updatedBy': updatedBy,
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (institutionId != null) 'institutionId': institutionId,
    };
  }
}

