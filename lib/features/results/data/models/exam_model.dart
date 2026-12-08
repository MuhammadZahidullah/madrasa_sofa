import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/exam.dart';

class ExamModel extends Exam {
  const ExamModel({
    required super.id,
    required super.nameEn,
    required super.nameUr,
    required super.nameAr,
    required super.examType,
    required super.academicYear,
    super.totalMarks = 100.0,
    super.passingMarks = 40.0,
    required super.startDate,
    required super.endDate,
    super.isActive = true,
    required super.createdAt,
    super.institutionId,
  });

  factory ExamModel.fromEntity(Exam exam) {
    return ExamModel(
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
      institutionId: exam.institutionId,
    );
  }

  factory ExamModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ExamModel(
      id: doc.id,
      nameEn: data['nameEn'] as String? ?? '',
      nameUr: data['nameUr'] as String? ?? '',
      nameAr: data['nameAr'] as String? ?? '',
      examType: data['examType'] as String? ?? 'midterm',
      academicYear: data['academicYear'] as String? ?? '',
      totalMarks: (data['totalMarks'] as num?)?.toDouble() ?? 100.0,
      passingMarks: (data['passingMarks'] as num?)?.toDouble() ?? 40.0,
      startDate: data['startDate'] != null
          ? (data['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: data['isActive'] as bool? ?? true,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      institutionId: data['institutionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nameEn': nameEn,
      'nameUr': nameUr,
      'nameAr': nameAr,
      'examType': examType,
      'academicYear': academicYear,
      'totalMarks': totalMarks,
      'passingMarks': passingMarks,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      if (institutionId != null) 'institutionId': institutionId,
    };
  }
}
