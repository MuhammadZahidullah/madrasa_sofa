/// Domain entity representing a single student's lesson progress
/// for a specific subject within a class.
///
/// Document ID convention (deterministic, prevents duplicates):
///   {classId}_{subjectId}_{studentId}
class LessonProgress {
  final String id;
  final String studentId;
  final String subjectId;
  final String classId;
  final int completedLessons;
  final int totalLessons;
  final String updatedBy;
  final DateTime updatedAt;
  final String? institutionId;

  const LessonProgress({
    required this.id,
    required this.studentId,
    required this.subjectId,
    required this.classId,
    required this.completedLessons,
    required this.totalLessons,
    required this.updatedBy,
    required this.updatedAt,
    this.institutionId,
  });

  /// Deterministic Firestore document ID: {classId}_{subjectId}_{studentId}
  static String buildId({
    required String classId,
    required String subjectId,
    required String studentId,
  }) =>
      '${classId}_${subjectId}_$studentId';

  double get progressPercentage {
    if (totalLessons <= 0) return 0.0;
    final pct = (completedLessons / totalLessons) * 100.0;
    return pct.clamp(0.0, 100.0);
  }

  LessonProgress copyWith({
    String? id,
    String? studentId,
    String? subjectId,
    String? classId,
    int? completedLessons,
    int? totalLessons,
    String? updatedBy,
    DateTime? updatedAt,
    String? institutionId,
  }) {
    return LessonProgress(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      subjectId: subjectId ?? this.subjectId,
      classId: classId ?? this.classId,
      completedLessons: completedLessons ?? this.completedLessons,
      totalLessons: totalLessons ?? this.totalLessons,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}

