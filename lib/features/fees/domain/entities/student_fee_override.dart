class StudentFeeOverride {
  final String id;
  final String? institutionId;
  final String studentId;
  final String categoryId;
  final double? customAmount;
  final double discountAmount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudentFeeOverride({
    required this.id,
    this.institutionId,
    required this.studentId,
    required this.categoryId,
    this.customAmount,
    this.discountAmount = 0.0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Deterministic Firestore document ID: `{studentId}_{categoryId}`.
  static String buildId({
    required String studentId,
    required String categoryId,
  }) =>
      '${studentId.trim()}_${categoryId.trim()}';

  StudentFeeOverride copyWith({
    String? id,
    String? institutionId,
    String? studentId,
    String? categoryId,
    double? customAmount,
    bool clearCustomAmount = false,
    double? discountAmount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudentFeeOverride(
      id: id ?? this.id,
      institutionId: institutionId ?? this.institutionId,
      studentId: studentId ?? this.studentId,
      categoryId: categoryId ?? this.categoryId,
      customAmount:
          clearCustomAmount ? null : (customAmount ?? this.customAmount),
      discountAmount: discountAmount ?? this.discountAmount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
