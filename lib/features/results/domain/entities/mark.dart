class Mark {
  final String id;
  final String examId;
  final String classId;
  final String subjectId;
  final String studentId;
  final String teacherId;
  final double obtainedMarks;
  final double totalMarks;
  final bool isAbsent;
  final String? remarks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? institutionId;

  const Mark({
    required this.id,
    required this.examId,
    required this.classId,
    required this.subjectId,
    required this.studentId,
    required this.teacherId,
    required this.obtainedMarks,
    required this.totalMarks,
    this.isAbsent = false,
    this.remarks,
    required this.createdAt,
    required this.updatedAt,
    this.institutionId,
  });

  /// Generates a deterministic document ID for a student's mark record:
  /// examId_classId_subjectId_studentId
  static String generateId({
    required String examId,
    required String classId,
    required String subjectId,
    required String studentId,
  }) {
    return '${examId}_${classId}_${subjectId}_$studentId';
  }

  Mark copyWith({
    String? id,
    String? examId,
    String? classId,
    String? subjectId,
    String? studentId,
    String? teacherId,
    double? obtainedMarks,
    double? totalMarks,
    bool? isAbsent,
    String? remarks,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? institutionId,
  }) {
    return Mark(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      classId: classId ?? this.classId,
      subjectId: subjectId ?? this.subjectId,
      studentId: studentId ?? this.studentId,
      teacherId: teacherId ?? this.teacherId,
      obtainedMarks: obtainedMarks ?? this.obtainedMarks,
      totalMarks: totalMarks ?? this.totalMarks,
      isAbsent: isAbsent ?? this.isAbsent,
      remarks: remarks ?? this.remarks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
