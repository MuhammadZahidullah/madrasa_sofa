enum ExamType {
  firstTerm,
  midterm,
  finalTerm,
  monthly,
  quiz,
  other,
}

class Exam {
  final String id;
  final String nameEn;
  final String nameUr;
  final String nameAr;
  final String examType;
  final String academicYear;
  final double totalMarks;
  final double passingMarks;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final DateTime createdAt;
  final String? institutionId;

  String get titleEn => nameEn;
  String get titleUr => nameUr;
  String get titleAr => nameAr;

  const Exam({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.nameAr,
    required this.examType,
    required this.academicYear,
    this.totalMarks = 100.0,
    this.passingMarks = 40.0,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    required this.createdAt,
    this.institutionId,
  });

  Exam copyWith({
    String? id,
    String? nameEn,
    String? nameUr,
    String? nameAr,
    String? examType,
    String? academicYear,
    double? totalMarks,
    double? passingMarks,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
    String? institutionId,
  }) {
    return Exam(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameUr: nameUr ?? this.nameUr,
      nameAr: nameAr ?? this.nameAr,
      examType: examType ?? this.examType,
      academicYear: academicYear ?? this.academicYear,
      totalMarks: totalMarks ?? this.totalMarks,
      passingMarks: passingMarks ?? this.passingMarks,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
