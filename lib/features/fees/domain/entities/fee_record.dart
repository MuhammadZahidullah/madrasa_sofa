enum StudentFeeStatus {
  paid,
  partial,
  unpaid,
  notSet,
}

class FeePaymentItem {
  final dynamic id;
  final double amount;
  final String date;

  const FeePaymentItem({
    this.id,
    required this.amount,
    required this.date,
  });
}

class CategoryFeeBalance {
  final String categoryId;
  final String categoryName;
  final bool isRecurring;
  final double? baseFee;
  final double? effectiveFee;
  final double paidAmount;
  final double remainingAmount;
  final StudentFeeStatus status;

  const CategoryFeeBalance({
    required this.categoryId,
    required this.categoryName,
    required this.isRecurring,
    this.baseFee,
    this.effectiveFee,
    this.paidAmount = 0.0,
    this.remainingAmount = 0.0,
    required this.status,
  });
}

class StudentFeeRecord {
  final String studentId;
  final String studentName;
  final String fatherName;
  final String rollNumber;
  final String classId;
  final String section;
  final double? totalFee;
  final double paidAmount;
  final double allTimePaidAmount;
  final double remainingAmount;
  final StudentFeeStatus status;
  final List<FeePaymentItem> payments;
  final List<CategoryFeeBalance> categoryBalances;
  final double? customMonthlyFee;
  final double unclassifiedLegacyPaidAmount;
  final int unclassifiedLegacyPaymentCount;

  bool get hasCustomFee => customMonthlyFee != null;
  bool get hasUnclassifiedLegacyPayments => unclassifiedLegacyPaymentCount > 0;

  const StudentFeeRecord({
    required this.studentId,
    required this.studentName,
    required this.fatherName,
    required this.rollNumber,
    required this.classId,
    this.section = 'A',
    this.totalFee,
    required this.paidAmount,
    this.allTimePaidAmount = 0.0,
    required this.remainingAmount,
    required this.status,
    this.payments = const [],
    this.categoryBalances = const [],
    this.customMonthlyFee,
    this.unclassifiedLegacyPaidAmount = 0.0,
    this.unclassifiedLegacyPaymentCount = 0,
  });
}

class ClassFeeSummary {
  final String classId;
  final int totalStudents;
  final double totalFees;
  final double totalPaid;
  final double totalRemaining;
  final int paidStudentsCount;
  final int partialStudentsCount;
  final int unpaidStudentsCount;
  final int notSetCount;
  final bool hasFeeStructure;

  const ClassFeeSummary({
    required this.classId,
    required this.totalStudents,
    required this.totalFees,
    required this.totalPaid,
    required this.totalRemaining,
    required this.paidStudentsCount,
    required this.partialStudentsCount,
    required this.unpaidStudentsCount,
    required this.notSetCount,
    required this.hasFeeStructure,
  });

  int get paidStudents => paidStudentsCount;
  int get outstandingStudents => partialStudentsCount + unpaidStudentsCount;
  int get unassignedCount => notSetCount;
  double get paidAmount => totalPaid;
  double get remainingAmount => totalRemaining;
}
