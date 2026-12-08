import '../entities/fee_record.dart';
import '../entities/student_fee_override.dart';

class FeeCalculator {
  /// Computes the effective fee for a student given [baseClassFee] and an
  /// optional [override]:
  /// - Uses `override.customAmount` when non-null (clamped >= 0).
  /// - Otherwise subtracts `override.discountAmount` from [baseClassFee] (clamped >= 0).
  /// - Supports full exemption (`0.0`) and never returns a negative value.
  /// - Returns [baseClassFee] unchanged when no active override applies.
  static double? calculateEffectiveFee({
    required double? baseClassFee,
    StudentFeeOverride? override,
  }) {
    if (override == null || !override.isActive) {
      return baseClassFee;
    }
    if (override.customAmount != null) {
      final safeCustom =
          override.customAmount! < 0 ? 0.0 : override.customAmount!;
      return double.parse(safeCustom.toStringAsFixed(2));
    }
    if (baseClassFee == null) {
      return null;
    }
    final safeDiscount =
        override.discountAmount < 0 ? 0.0 : override.discountAmount;
    final effective = baseClassFee - safeDiscount;
    return effective <= 0 ? 0.0 : double.parse(effective.toStringAsFixed(2));
  }

  /// Extracts the `YYYY-MM` billing month from a payment date (`YYYY-MM-DD`).
  /// Returns an empty string if the date is malformed.
  static String extractBillingMonth(String date) {
    final trimmed = date.trim();
    if (trimmed.length >= 7 && trimmed[4] == '-') {
      return trimmed.substring(0, 7);
    }
    return '';
  }

  /// Validates whether [paymentAmount] is positive and does not exceed the
  /// remaining fee for the billing month.
  ///
  /// Returns `null` if valid, `'invalid-amount'` if `<= 0`, or `'overpayment'`
  /// if [totalFee] is configured and [paymentAmount] exceeds the remaining balance.
  static String? validatePaymentAmount({
    required double? totalFee,
    required double alreadyPaidInMonth,
    required double paymentAmount,
  }) {
    if (paymentAmount <= 0) {
      return 'invalid-amount';
    }
    if (totalFee != null) {
      final remaining = calculateRemaining(totalFee, alreadyPaidInMonth);
      if (paymentAmount > remaining + 1e-6) {
        return 'overpayment';
      }
    }
    return null;
  }

  /// Remaining = Total Fee - Paid Amount
  /// Never allows negative remaining values.
  /// Handles null or zero total fee safely without assuming or inventing data.
  static double calculateRemaining(double? totalFee, double paidAmount) {
    if (totalFee == null || totalFee <= 0) {
      return 0.0;
    }
    final safePaid = paidAmount < 0 ? 0.0 : paidAmount;
    final remaining = totalFee - safePaid;
    if (remaining <= 0) {
      return 0.0;
    }
    return double.parse(remaining.toStringAsFixed(2));
  }

  /// Determines the fee status safely without fabricating data.
  static StudentFeeStatus determineStatus(double? totalFee, double paidAmount) {
    if (totalFee == null) {
      return StudentFeeStatus.notSet;
    }
    if (totalFee <= 0) {
      return StudentFeeStatus.paid;
    }
    final safePaid = paidAmount < 0 ? 0.0 : paidAmount;
    if (safePaid >= totalFee) {
      return StudentFeeStatus.paid;
    }
    if (safePaid > 0) {
      return StudentFeeStatus.partial;
    }
    return StudentFeeStatus.unpaid;
  }

  /// Aggregates class summary safely
  static ClassFeeSummary calculateClassSummary({
    required String classId,
    required List<StudentFeeRecord> records,
  }) {
    if (records.isEmpty) {
      return ClassFeeSummary(
        classId: classId,
        totalStudents: 0,
        totalFees: 0.0,
        totalPaid: 0.0,
        totalRemaining: 0.0,
        paidStudentsCount: 0,
        partialStudentsCount: 0,
        unpaidStudentsCount: 0,
        notSetCount: 0,
        hasFeeStructure: false,
      );
    }

    double totalFees = 0.0;
    double totalPaid = 0.0;
    double totalRemaining = 0.0;
    int paidCount = 0;
    int partialCount = 0;
    int unpaidCount = 0;
    int notSetCount = 0;
    bool hasFeeStructure = false;

    for (var r in records) {
      if (r.totalFee != null) {
        if (r.totalFee! > 0) {
          totalFees += r.totalFee!;
        }
        hasFeeStructure = true;
      }
      totalPaid += r.paidAmount;
      totalRemaining += r.remainingAmount;

      switch (r.status) {
        case StudentFeeStatus.paid:
          paidCount++;
          break;
        case StudentFeeStatus.partial:
          partialCount++;
          break;
        case StudentFeeStatus.unpaid:
          unpaidCount++;
          break;
        case StudentFeeStatus.notSet:
          notSetCount++;
          break;
      }
    }

    return ClassFeeSummary(
      classId: classId,
      totalStudents: records.length,
      totalFees: double.parse(totalFees.toStringAsFixed(2)),
      totalPaid: double.parse(totalPaid.toStringAsFixed(2)),
      totalRemaining: double.parse(totalRemaining.toStringAsFixed(2)),
      paidStudentsCount: paidCount,
      partialStudentsCount: partialCount,
      unpaidStudentsCount: unpaidCount,
      notSetCount: notSetCount,
      hasFeeStructure: hasFeeStructure,
    );
  }
}
