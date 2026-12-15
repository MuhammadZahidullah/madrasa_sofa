import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../../institutions/domain/entities/institution.dart';
import '../../../institutions/domain/usecases/get_institution_by_id.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/fee_category.dart';
import '../../domain/entities/fee_payment.dart';
import '../../domain/entities/student_fee_report.dart';
import '../../domain/repositories/fee_repository.dart';
import 'admin_fee_provider.dart';

enum StudentFeeReportError {
  /// Current user is not an active admin of the current institution.
  notAuthorized,

  /// Student has no class; fees are configured per class.
  noClass,

  /// The institution could not be read, or the student belongs elsewhere.
  institutionUnavailable,

  /// Fee records could not be loaded or computed.
  loadFailed,
}

/// Loads one student's fee report for a billing month. Admin-only: the role
/// and institution checks run before any fee record is requested, and the
/// Firestore rules (admin-only fee reads within the institution) still apply.
///
/// Amounts and statuses are computed by [AdminFeeProvider.computeFees], the
/// same code the admin Fees screen uses, from server-only Firestore reads.
/// No SQLite/local fee data is used.
class StudentFeeReportProvider extends ChangeNotifier {
  final StudentFeeReportRepository _repository;
  final GetInstitutionById _getInstitutionById;
  final String? Function() _institutionIdResolver;
  final AppUser? Function() _currentUserResolver;
  final DateTime Function() _clock;

  StudentFeeReportProvider({
    required StudentFeeReportRepository repository,
    required GetInstitutionById getInstitutionById,
    required String? Function() institutionIdResolver,
    required AppUser? Function() currentUserResolver,
    DateTime Function()? clock,
  })  : _repository = repository,
        _getInstitutionById = getInstitutionById,
        _institutionIdResolver = institutionIdResolver,
        _currentUserResolver = currentUserResolver,
        _clock = clock ?? DateTime.now;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StudentFeeReportError? _error;
  StudentFeeReportError? get error => _error;

  StudentFeeReport? _report;
  StudentFeeReport? get report => _report;

  int _requestId = 0;

  static bool canAccess(AppUser? user) =>
      user != null && user.isActive && user.isAdmin;

  Future<void> loadReport({
    required Student student,
    required String className,
    required double? classMonthlyFee,
    required int year,
    required int month,
  }) async {
    final requestId = ++_requestId;
    _isLoading = true;
    _error = null;
    _report = null;
    notifyListeners();

    StudentFeeReport? result;
    StudentFeeReportError? error;
    try {
      final user = _currentUserResolver();
      final institutionId = _institutionIdResolver()?.trim();
      final userInstitutionId = user?.institutionId?.trim();

      if (!canAccess(user) ||
          (userInstitutionId != null &&
              userInstitutionId.isNotEmpty &&
              userInstitutionId != institutionId)) {
        error = StudentFeeReportError.notAuthorized;
      } else if (student.classId.trim().isEmpty) {
        error = StudentFeeReportError.noClass;
      } else if (institutionId == null ||
          institutionId.isEmpty ||
          (student.institutionId != null &&
              student.institutionId!.isNotEmpty &&
              student.institutionId != institutionId)) {
        error = StudentFeeReportError.institutionUnavailable;
      } else {
        final institution = await _loadInstitution(institutionId);
        if (institution == null) {
          error = StudentFeeReportError.institutionUnavailable;
        } else {
          final data = await _repository.getStudentFeeReportData(
            studentId: student.id,
            classId: student.classId,
          );
          result = _build(
            institution: institution,
            student: student,
            className: className,
            classMonthlyFee: classMonthlyFee,
            year: year,
            month: month,
            data: data,
          );
        }
      }
    } catch (e) {
      debugPrint('[StudentFeeReportProvider] load failed: $e');
      error = StudentFeeReportError.loadFailed;
      result = null;
    }

    if (requestId != _requestId) return; // superseded
    _report = result;
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  StudentFeeReport _build({
    required Institution institution,
    required Student student,
    required String className,
    required double? classMonthlyFee,
    required int year,
    required int month,
    required StudentFeeReportData data,
  }) {
    // Same scope as the Fees screen: payments recorded in the current class.
    final classPayments = data.payments
        .where((p) =>
            p.studentId == student.id && p.classId == student.classId)
        .toList();

    final calculator = AdminFeeProvider();
    try {
      calculator.setMonthYear(year, month);
      calculator.computeFees(
        classId: student.classId,
        // computeFees only includes active students; the report is requested
        // explicitly for this student.
        students: [student.copyWith(isActive: true)],
        firestorePayments: classPayments,
        defaultClassMonthlyFee: classMonthlyFee,
        studentOverrides: AdminFeeProvider.buildActiveOverrideMap(
          data.categories,
          data.overrides,
        ),
        feeCategories: data.categories,
        feeStructures: data.structures,
        allStudentOverrides: data.overrides,
      );
      if (calculator.errorMessage != null) {
        throw StateError(calculator.errorMessage!);
      }
      final records = calculator.filteredFeeRecords
          .where((r) => r.studentId == student.id)
          .toList();
      if (records.length != 1) {
        throw StateError('Fee record not computed for student');
      }
      final record = records.single;

      final byId = <String, FeePayment>{for (final p in classPayments) p.id: p};
      final monthPayments = <FeePayment>[
        for (final item in record.payments)
          if (byId[item.id.toString()] != null) byId[item.id.toString()]!,
      ]..sort((a, b) {
          final c = a.date.compareTo(b.date);
          return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
        });

      return StudentFeeReport(
        institution: institution,
        student: student,
        className: className,
        billingYear: year,
        billingMonth: month,
        asOf: _clock(),
        record: record,
        categoriesById: <String, FeeCategory>{
          for (final c in data.categories) c.id: c,
        },
        monthPayments: monthPayments,
      );
    } finally {
      calculator.dispose();
    }
  }

  Future<Institution?> _loadInstitution(String institutionId) async {
    try {
      return await _getInstitutionById.execute(institutionId);
    } catch (e) {
      debugPrint('[StudentFeeReportProvider] institution read failed: $e');
      return null;
    }
  }
}
