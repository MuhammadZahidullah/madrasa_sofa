import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/fee_structure.dart';

class FeeStructureModel extends FeeStructure {
  const FeeStructureModel({
    required super.id,
    super.institutionId,
    required super.classId,
    required super.categoryId,
    required super.amount,
    super.isActive = true,
    required super.createdAt,
    required super.updatedAt,
  });

  factory FeeStructureModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return FeeStructureModel(
      id: doc.id,
      institutionId: data['institutionId'] as String?,
      classId: (data['classId'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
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
      'classId': classId.trim(),
      'categoryId': categoryId.trim(),
      'amount': amount,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory FeeStructureModel.fromEntity(FeeStructure entity) {
    return FeeStructureModel(
      id: entity.id,
      institutionId: entity.institutionId,
      classId: entity.classId,
      categoryId: entity.categoryId,
      amount: entity.amount,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
