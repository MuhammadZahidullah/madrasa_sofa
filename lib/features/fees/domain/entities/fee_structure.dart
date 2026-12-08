class FeeStructure {
  final String id;
  final String? institutionId;
  final String classId;
  final String categoryId;
  final double amount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FeeStructure({
    required this.id,
    this.institutionId,
    required this.classId,
    required this.categoryId,
    required this.amount,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Deterministic Firestore document ID enforcing one structure per class
  /// and fee category: `{classId}_{categoryId}`.
  static String buildId({
    required String classId,
    required String categoryId,
  }) =>
      '${classId.trim()}_${categoryId.trim()}';

  FeeStructure copyWith({
    String? id,
    String? institutionId,
    String? classId,
    String? categoryId,
    double? amount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FeeStructure(
      id: id ?? this.id,
      institutionId: institutionId ?? this.institutionId,
      classId: classId ?? this.classId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
