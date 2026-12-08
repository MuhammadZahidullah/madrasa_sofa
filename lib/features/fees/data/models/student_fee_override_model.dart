import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student_fee_override.dart';

class StudentFeeOverrideModel extends StudentFeeOverride {
  const StudentFeeOverrideModel({
    required super.id,
    super.institutionId,
    required super.studentId,
    required super.categoryId,
    super.customAmount,
    super.discountAmount = 0.0,
    super.isActive = true,
    required super.createdAt,
    required super.updatedAt,
  });

  factory StudentFeeOverrideModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return StudentFeeOverrideModel(
      id: doc.id,
      institutionId: data['institutionId'] as String?,
      studentId: (data['studentId'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      customAmount: (data['customAmount'] as num?)?.toDouble(),
      discountAmount: (data['discountAmount'] as num?)?.toDouble() ?? 0.0,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (institutionId != null) 'institutionId': institutionId,
      'studentId': studentId.trim(),
      'categoryId': categoryId.trim(),
      'customAmount': customAmount,
      'discountAmount': discountAmount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory StudentFeeOverrideModel.fromEntity(StudentFeeOverride entity) {
    return StudentFeeOverrideModel(
      id: entity.id,
      institutionId: entity.institutionId,
      studentId: entity.studentId,
      categoryId: entity.categoryId,
      customAmount: entity.customAmount,
      discountAmount: entity.discountAmount,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
