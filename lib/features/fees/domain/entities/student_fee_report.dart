import '../../../institutions/domain/entities/institution.dart';
import '../../../students/domain/entities/student.dart';
import 'fee_category.dart';
import 'fee_payment.dart';
import 'fee_record.dart';
import 'fee_structure.dart';
import 'student_fee_override.dart';

/// Firestore fee records needed to report on one student: the institution's
/// fee categories, the student's class fee structures, the student's
/// overrides and the student's payments.
class StudentFeeReportData {
  final List<FeeCategory> categories;
  final List<FeeStructure> structures;
  final List<StudentFeeOverride> overrides;
  final List<FeePayment> payments;

  const StudentFeeReportData({
    required this.categories,
    required this.structures,
    required this.overrides,
    required this.payments,
  });
}

/// Fee status of one student for one billing month (`YYYY-MM`, the unit fee
/// payments are recorded against), computed exactly as on the admin Fees
/// screen: recurring categories compare the billing month's payments with the
/// payable fee; one-time categories compare all payments in the current class.
class StudentFeeReport {
  final Institution institution;
  final Student student;
  final String className;
  final int billingYear;
  final int billingMonth;
  final DateTime asOf;
  final StudentFeeRecord record;
  final Map<String, FeeCategory> categoriesById;

  /// Payments recorded for this billing month in the current class, oldest
  /// first.
  final List<FeePayment> monthPayments;

  const StudentFeeReport({
    required this.institution,
    required this.student,
    required this.className,
    required this.billingYear,
    required this.billingMonth,
    required this.asOf,
    required this.record,
    required this.categoriesById,
    required this.monthPayments,
  });

  String get billingMonthKey =>
      '$billingYear-${billingMonth.toString().padLeft(2, '0')}';

  bool isFor(String studentId, int year, int month) =>
      student.id == studentId && billingYear == year && billingMonth == month;
}
