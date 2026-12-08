class MadrasaClass {
  final String id;
  final String nameEn;
  final String nameUr;
  final String nameAr;
  final int sortOrder;
  final bool isActive;
  final double? monthlyFee;
  final DateTime createdAt;
  final String? institutionId;

  MadrasaClass({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.nameAr,
    required this.sortOrder,
    this.isActive = true,
    this.monthlyFee,
    required this.createdAt,
    this.institutionId,
  });

  MadrasaClass copyWith({
    String? id,
    String? nameEn,
    String? nameUr,
    String? nameAr,
    int? sortOrder,
    bool? isActive,
    double? monthlyFee,
    DateTime? createdAt,
    String? institutionId,
  }) {
    return MadrasaClass(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameUr: nameUr ?? this.nameUr,
      nameAr: nameAr ?? this.nameAr,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      monthlyFee: monthlyFee ?? this.monthlyFee,
      createdAt: createdAt ?? this.createdAt,
      institutionId: institutionId ?? this.institutionId,
    );
  }
}
