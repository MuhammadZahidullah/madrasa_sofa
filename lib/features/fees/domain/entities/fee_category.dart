class FeeCategory {
  final String id;
  final String nameEn;
  final String nameUr;
  final String nameAr;
  final bool isRecurring;
  final bool isActive;
  final String? institutionId;
  final DateTime createdAt;

  const FeeCategory({
    required this.id,
    required this.nameEn,
    this.nameUr = '',
    this.nameAr = '',
    this.isRecurring = true,
    this.isActive = true,
    this.institutionId,
    required this.createdAt,
  });

  FeeCategory copyWith({
    String? id,
    String? nameEn,
    String? nameUr,
    String? nameAr,
    bool? isRecurring,
    bool? isActive,
    String? institutionId,
    DateTime? createdAt,
  }) {
    return FeeCategory(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameUr: nameUr ?? this.nameUr,
      nameAr: nameAr ?? this.nameAr,
      isRecurring: isRecurring ?? this.isRecurring,
      isActive: isActive ?? this.isActive,
      institutionId: institutionId ?? this.institutionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
