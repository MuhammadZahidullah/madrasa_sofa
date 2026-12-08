import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/fee_category.dart';

class FeeCategoryModel extends FeeCategory {
  const FeeCategoryModel({
    required super.id,
    required super.nameEn,
    super.nameUr = '',
    super.nameAr = '',
    super.isRecurring = true,
    super.isActive = true,
    super.institutionId,
    required super.createdAt,
  });

  factory FeeCategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return FeeCategoryModel(
      id: doc.id,
      nameEn: (data['nameEn'] as String?) ?? '',
      nameUr: (data['nameUr'] as String?) ?? '',
      nameAr: (data['nameAr'] as String?) ?? '',
      isRecurring: data['isRecurring'] as bool? ?? true,
      isActive: data['isActive'] as bool? ?? true,
      institutionId: data['institutionId'] as String?,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nameEn': nameEn.trim(),
      'nameUr': nameUr.trim(),
      'nameAr': nameAr.trim(),
      'isRecurring': isRecurring,
      'isActive': isActive,
      if (institutionId != null) 'institutionId': institutionId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FeeCategoryModel.fromEntity(FeeCategory entity) {
    return FeeCategoryModel(
      id: entity.id,
      nameEn: entity.nameEn,
      nameUr: entity.nameUr,
      nameAr: entity.nameAr,
      isRecurring: entity.isRecurring,
      isActive: entity.isActive,
      institutionId: entity.institutionId,
      createdAt: entity.createdAt,
    );
  }
}
