class FeePayment {
  final String id;
  final String studentId;
  final String classId;
  final double amount;
  final String date;
  final DateTime createdAt;
  final String? recordedBy;
  final String? institutionId;
  final String? categoryId;
  final String? billingMonth;

  const FeePayment({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.amount,
    required this.date,
    required this.createdAt,
    this.recordedBy,
    this.institutionId,
    this.categoryId,
    this.billingMonth,
  });

  FeePayment copyWith({
    String? id,
    String? studentId,
    String? classId,
    double? amount,
    String? date,
    DateTime? createdAt,
    String? recordedBy,
    String? institutionId,
    String? categoryId,
    String? billingMonth,
  }) {
    return FeePayment(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      recordedBy: recordedBy ?? this.recordedBy,
      institutionId: institutionId ?? this.institutionId,
      categoryId: categoryId ?? this.categoryId,
      billingMonth: billingMonth ?? this.billingMonth,
    );
  }
}

