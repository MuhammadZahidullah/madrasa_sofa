import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/mark.dart';

class MarkModel extends Mark {
  const MarkModel({
    required super.id,
    required super.examId,
    required super.classId,
    required super.subjectId,
    required super.studentId,
    required super.teacherId,
    required super.obtainedMarks,
    required super.totalMarks,
    super.isAbsent = false,
    super.remarks,
    required super.createdAt,
    required super.updatedAt,
    super.institutionId,
  });

  factory MarkModel.fromEntity(Mark mark) {
    return MarkModel(
      id: mark.id,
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
      updatedAt: mark.updatedAt,
      institutionId: mark.institutionId,
    );
  }

  factory MarkModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MarkModel(
      id: doc.id,
      examId: data['examId'] as String? ?? '',
      classId: data['classId'] as String? ?? '',
      subjectId: data['subjectId'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      teacherId: data['teacherId'] as String? ?? '',
      obtainedMarks: (data['obtainedMarks'] as num?)?.toDouble() ?? 0.0,
      totalMarks: (data['totalMarks'] as num?)?.toDouble() ?? 100.0,
      isAbsent: data['isAbsent'] as bool? ?? false,
      remarks: data['remarks'] as String?,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      institutionId: data['institutionId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'examId': examId,
      'classId': classId,
      'subjectId': subjectId,
      'studentId': studentId,
      'teacherId': teacherId,
      'obtainedMarks': obtainedMarks,
      'totalMarks': totalMarks,
      'isAbsent': isAbsent,
      if (remarks != null && remarks!.trim().isNotEmpty) 'remarks': remarks!.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (institutionId != null) 'institutionId': institutionId,
    };
  }
}
