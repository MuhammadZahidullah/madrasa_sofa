import 'package:flutter/material.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/repositories/fee_repository.dart';
import 'package:madrasa_soffa/features/fees/domain/services/fee_calculator.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/models/fee.dart';

class AdminFeeProvider with ChangeNotifier {
  static const String legacyMonthlyCategoryId = 'monthly_tuition';

  final FeeRepository? feeRepository;

  AdminFeeProvider({this.feeRepository});

  bool _isLoading = false;
  String? _errorMessage;

  String? _selectedClassId;
  String _selectedSection = 'all';
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'paid', 'partial', 'unpaid', 'notSet'
  StudentFeeRecord? _selectedStudent;

  List<StudentFeeRecord> _allFeeRecords = [];
  ClassFeeSummary? _classSummary;

  // Month & Year filter state (defaults to all-time; use setMonthYear for YYYY-MM)
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  bool _isAllTime = true;
  double _allTimeTotalPaid = 0.0;

  // Cached computation data for fast recomputation
  String? _cachedClassId;
  List<Student> _cachedStudents = [];
  List<Fee>? _cachedLegacyFees;
  List<FeePayment>? _cachedFirestorePayments;
  Map<String, double>? _cachedClassFeeStructure;
  double? _cachedDefaultClassMonthlyFee;
  Map<String, StudentFeeOverride>? _cachedStudentOverrides;
  List<FeeCategory> _feeCategories = [];
  List<FeeStructure> _feeStructures = [];
  List<StudentFeeOverride> _classStudentOverrides = [];

  List<FeeCategory> get feeCategories => _feeCategories;
  List<FeeStructure> get feeStructures => _feeStructures;
  List<StudentFeeOverride> get classStudentOverrides => _classStudentOverrides;

  List<FeeStructure> getStructuresForClass(String classId) {
    return _feeStructures.where((s) => s.classId == classId).toList();
  }

  FeeStructure? getStructureForClassAndCategory(
    String classId,
    String categoryId,
  ) {
    for (final s in _feeStructures) {
      if (s.classId == classId && s.categoryId == categoryId) {
        return s;
      }
    }
    return null;
  }

  List<StudentFeeOverride> getOverridesForStudent(String studentId) {
    return _classStudentOverrides
        .where((o) => o.studentId == studentId)
        .toList();
  }

  // Student-specific fee state
  List<FeePayment> _studentPayments = [];
  List<FeePayment> get studentPayments => _studentPayments;

  bool _isLoadingStudentPayments = false;
  bool get isLoadingStudentPayments => _isLoadingStudentPayments;

  String? _studentPaymentsError;
  String? get studentPaymentsError => _studentPaymentsError;

  double get studentTotalPaidAmount {
    return _studentPayments.fold<double>(
      0.0,
      (sum, item) => sum + item.amount,
    );
  }

  int get studentPaymentCount => _studentPayments.length;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedClassId => _selectedClassId;
  String get selectedSection => _selectedSection;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  StudentFeeRecord? get selectedStudent => _selectedStudent;
  ClassFeeSummary? get classSummary => _classSummary;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;
  bool get isAllTime => _isAllTime;
  String get selectedBillingMonth =>
      '$_selectedYear-${_selectedMonth.toString().padLeft(2, '0')}';
  double get allTimeTotalPaid => _allTimeTotalPaid;

  List<StudentFeeRecord> get filteredFeeRecords {
    return _allFeeRecords.where((item) {
      // Section filter
      if (_selectedSection != 'all' &&
          item.section.toLowerCase() != _selectedSection.toLowerCase()) {
        return false;
      }

      // Status filter
      if (_statusFilter != 'all') {
        if (_statusFilter == 'paid' && item.status != StudentFeeStatus.paid) {
          return false;
        }
        if (_statusFilter == 'partial' &&
            item.status != StudentFeeStatus.partial) {
          return false;
        }
        if (_statusFilter == 'unpaid' && item.status != StudentFeeStatus.unpaid) {
          return false;
        }
        if (_statusFilter == 'notSet' && item.status != StudentFeeStatus.notSet) {
          return false;
        }
      }

      // Search query (name or roll number or father name)
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final nameMatches = item.studentName.toLowerCase().contains(q);
        final rollMatches = item.rollNumber.toLowerCase().contains(q);
        final fatherMatches = item.fatherName.toLowerCase().contains(q);
        if (!nameMatches && !rollMatches && !fatherMatches) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  void selectClassId(String classId) {
    if (_selectedClassId != classId) {
      _selectedClassId = classId;
      _selectedStudent = null;
      notifyListeners();
    }
  }

  void selectSection(String section) {
    _selectedSection = section;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void selectStudent(StudentFeeRecord? student) {
    _selectedStudent = student;
    notifyListeners();
  }

  void setMonthYear(int year, int month) {
    _selectedYear = year;
    _selectedMonth = month;
    _isAllTime = false;
    _recomputeFees();
  }

  void setAllTime() {
    _isAllTime = true;
    _recomputeFees();
  }

  void previousMonth() {
    if (_selectedMonth == 1) {
      _selectedMonth = 12;
      _selectedYear--;
    } else {
      _selectedMonth--;
    }
    _isAllTime = false;
    _recomputeFees();
  }

  void nextMonth() {
    if (_selectedMonth == 12) {
      _selectedMonth = 1;
      _selectedYear++;
    } else {
      _selectedMonth++;
    }
    _isAllTime = false;
    _recomputeFees();
  }

  void _recomputeFees() {
    if (_cachedClassId != null) {
      computeFees(
        classId: _cachedClassId!,
        students: _cachedStudents,
        legacyFees: _cachedLegacyFees,
        firestorePayments: _cachedFirestorePayments,
        classFeeStructure: _cachedClassFeeStructure,
        defaultClassMonthlyFee: _cachedDefaultClassMonthlyFee,
        studentOverrides: _cachedStudentOverrides,
      );
    }
  }

  FeeCategory? _resolveMonthlyTuitionCategory(List<FeeCategory> categories) {
    final activeRecurring =
        categories.where((c) => c.isActive && c.isRecurring).toList();
    if (activeRecurring.isEmpty) return null;
    for (final cat in activeRecurring) {
      final lower = cat.nameEn.toLowerCase();
      if (lower.contains('monthly') || lower.contains('tuition')) {
        return cat;
      }
    }
    return activeRecurring.first;
  }

  String _resolvePaymentMonth(FeePayment payment) {
    if (payment.billingMonth != null &&
        payment.billingMonth!.trim().isNotEmpty) {
      return payment.billingMonth!.trim();
    }
    return FeeCalculator.extractBillingMonth(payment.date);
  }

  String _resolvePaymentCategoryId(
    FeePayment payment,
    String monthlyCategoryId,
  ) {
    if (payment.categoryId != null && payment.categoryId!.trim().isNotEmpty) {
      return payment.categoryId!.trim();
    }
    return monthlyCategoryId;
  }

  StudentFeeOverride? _findActiveOverride(
    String studentId,
    String categoryId,
    String monthlyCategoryId,
    Map<String, StudentFeeOverride>? legacyStudentOverrides,
  ) {
    for (final override in _classStudentOverrides) {
      if (override.isActive &&
          override.studentId == studentId &&
          override.categoryId == categoryId) {
        return override;
      }
    }
    final legacyOverride = legacyStudentOverrides?[studentId];
    if (legacyOverride != null && legacyOverride.isActive) {
      if (legacyOverride.categoryId == categoryId ||
          categoryId == monthlyCategoryId ||
          categoryId == legacyMonthlyCategoryId) {
        return legacyOverride;
      }
    }
    return null;
  }

  double _round2(double value) => double.parse(value.toStringAsFixed(2));

  /// Recalculates fee records based on enrolled students, active fee structures,
  /// student overrides, and any underlying fee payments.
  void computeFees({
    required String classId,
    required List<Student> students,
    List<Fee>? legacyFees,
    List<FeePayment>? firestorePayments,
    Map<String, double>? classFeeStructure,
    double? defaultClassMonthlyFee,
    Map<String, StudentFeeOverride>? studentOverrides,
    List<FeeCategory>? feeCategories,
    List<FeeStructure>? feeStructures,
    List<StudentFeeOverride>? allStudentOverrides,
  }) {
    _isLoading = true;
    _errorMessage = null;
    _selectedClassId = classId;

    _cachedClassId = classId;
    _cachedStudents = students;
    _cachedLegacyFees = legacyFees;
    _cachedFirestorePayments = firestorePayments != null
        ? List<FeePayment>.from(firestorePayments)
        : null;
    _cachedClassFeeStructure = classFeeStructure;
    _cachedDefaultClassMonthlyFee = defaultClassMonthlyFee;
    _cachedStudentOverrides = studentOverrides;
    if (feeCategories != null) {
      _feeCategories = List<FeeCategory>.from(feeCategories);
    }
    if (feeStructures != null) {
      _feeStructures = List<FeeStructure>.from(feeStructures);
    }
    if (allStudentOverrides != null) {
      _classStudentOverrides =
          List<StudentFeeOverride>.from(allStudentOverrides);
    }

    try {
      final enrolledStudents = students
          .where((s) => s.classId == classId && s.isActive)
          .toList();

      final activeCategoriesById = <String, FeeCategory>{
        for (final c in _feeCategories)
          if (c.isActive) c.id: c,
      };
      final monthlyCategory = _resolveMonthlyTuitionCategory(_feeCategories);
      final monthlyCategoryId = monthlyCategory?.id ?? legacyMonthlyCategoryId;

      final activeClassStructures = _feeStructures
          .where(
            (s) =>
                s.classId == classId &&
                s.isActive &&
                activeCategoriesById.containsKey(s.categoryId),
          )
          .toList()
        ..sort((a, b) {
          final aMonthly = a.categoryId == monthlyCategoryId ? 0 : 1;
          final bMonthly = b.categoryId == monthlyCategoryId ? 0 : 1;
          if (aMonthly != bMonthly) return aMonthly.compareTo(bMonthly);
          final catA = activeCategoriesById[a.categoryId]!;
          final catB = activeCategoriesById[b.categoryId]!;
          if (catA.isRecurring != catB.isRecurring) {
            return catA.isRecurring ? -1 : 1;
          }
          return catA.nameEn.toLowerCase().compareTo(catB.nameEn.toLowerCase());
        });

      final hasActiveMonthlyStructure = monthlyCategory != null &&
          activeClassStructures.any((s) => s.categoryId == monthlyCategory.id);

      List<StudentFeeRecord> computedRecords = [];
      final monthPrefix = selectedBillingMonth;
      double classAllTimePaid = 0.0;

      for (var student in enrolledStudents) {
        List<FeePaymentItem> studentPayments = [];
        double monthlyPaidAmount = 0.0;
        double allTimeStudentPaid = 0.0;
        double unclassifiedLegacyPaid = 0.0;
        int unclassifiedLegacyCount = 0;
        final Map<String, double> monthlyPaidByCategory = {};
        final Map<String, double> allTimePaidByCategory = {};

        // 1. Process Firestore fee payments (using String studentId)
        if (firestorePayments != null && firestorePayments.isNotEmpty) {
          for (var payment in firestorePayments) {
            if (payment.studentId == student.id) {
              allTimeStudentPaid += payment.amount;
              final paymentMonth = _resolvePaymentMonth(payment);
              final matchesMonth = paymentMonth == monthPrefix;
              final hasExplicitCategory = payment.categoryId != null &&
                  payment.categoryId!.trim().isNotEmpty;
              final paymentCategoryId =
                  _resolvePaymentCategoryId(payment, monthlyCategoryId);

              allTimePaidByCategory[paymentCategoryId] =
                  (allTimePaidByCategory[paymentCategoryId] ?? 0.0) +
                      payment.amount;
              if (matchesMonth) {
                monthlyPaidAmount += payment.amount;
                monthlyPaidByCategory[paymentCategoryId] =
                    (monthlyPaidByCategory[paymentCategoryId] ?? 0.0) +
                        payment.amount;
              }
              if (_isAllTime || matchesMonth) {
                if (!hasExplicitCategory) {
                  unclassifiedLegacyPaid += payment.amount;
                  unclassifiedLegacyCount++;
                }
                studentPayments.add(
                  FeePaymentItem(
                    id: payment.id,
                    amount: payment.amount,
                    date: payment.date,
                  ),
                );
              }
            }
          }
        }

        // 2. Process legacy SQLite fee payments (compatibility)
        if (legacyFees != null && legacyFees.isNotEmpty) {
          final parsedStudentId = int.tryParse(student.id);
          for (var fee in legacyFees) {
            if (parsedStudentId != null && fee.studentId == parsedStudentId) {
              allTimeStudentPaid += fee.amount;
              final feeMonth = FeeCalculator.extractBillingMonth(fee.date);
              final matchesMonth = feeMonth == monthPrefix;
              allTimePaidByCategory[monthlyCategoryId] =
                  (allTimePaidByCategory[monthlyCategoryId] ?? 0.0) +
                      fee.amount;
              if (matchesMonth) {
                monthlyPaidAmount += fee.amount;
                monthlyPaidByCategory[monthlyCategoryId] =
                    (monthlyPaidByCategory[monthlyCategoryId] ?? 0.0) +
                        fee.amount;
              }
              if (_isAllTime || matchesMonth) {
                studentPayments.add(
                  FeePaymentItem(
                    id: fee.id,
                    amount: fee.amount,
                    date: fee.date,
                  ),
                );
              }
            }
          }
        }

        classAllTimePaid += allTimeStudentPaid;

        // 3. Build per-category fee balances
        final List<CategoryFeeBalance> categoryBalances = [];

        if (!hasActiveMonthlyStructure) {
          final double? baseClassFee = classFeeStructure != null &&
                  classFeeStructure.containsKey(classId)
              ? classFeeStructure[classId]
              : defaultClassMonthlyFee;
          final double? baseOrLegacyFee =
              student.customMonthlyFee ?? baseClassFee;
          final legacyOverride = _findActiveOverride(
            student.id,
            monthlyCategoryId,
            monthlyCategoryId,
            studentOverrides,
          );
          final double? effectiveLegacyFee =
              FeeCalculator.calculateEffectiveFee(
            baseClassFee: baseOrLegacyFee,
            override: legacyOverride,
          );

          if (effectiveLegacyFee != null) {
            final double catPaid = _round2(
              _isAllTime
                  ? (allTimePaidByCategory[monthlyCategoryId] ?? 0.0)
                  : (monthlyPaidByCategory[monthlyCategoryId] ?? 0.0),
            );
            final double catRemaining = FeeCalculator.calculateRemaining(
              effectiveLegacyFee,
              catPaid,
            );
            final StudentFeeStatus catStatus = FeeCalculator.determineStatus(
              effectiveLegacyFee,
              catPaid,
            );
            categoryBalances.add(
              CategoryFeeBalance(
                categoryId: monthlyCategoryId,
                categoryName: monthlyCategory?.nameEn ?? 'Monthly Tuition',
                isRecurring: true,
                baseFee: baseOrLegacyFee,
                effectiveFee: effectiveLegacyFee,
                paidAmount: catPaid,
                remainingAmount: catRemaining,
                status: catStatus,
              ),
            );
          }
        }

        for (final structure in activeClassStructures) {
          final category = activeCategoriesById[structure.categoryId]!;
          final override = _findActiveOverride(
            student.id,
            category.id,
            monthlyCategoryId,
            studentOverrides,
          );
          final double? effectiveFee = FeeCalculator.calculateEffectiveFee(
            baseClassFee: structure.amount,
            override: override,
          );
          final double rawCatPaid = (_isAllTime || !category.isRecurring)
              ? (allTimePaidByCategory[category.id] ?? 0.0)
              : (monthlyPaidByCategory[category.id] ?? 0.0);
          final double catPaid = _round2(rawCatPaid);
          final double catRemaining = FeeCalculator.calculateRemaining(
            effectiveFee,
            catPaid,
          );
          final StudentFeeStatus catStatus = FeeCalculator.determineStatus(
            effectiveFee,
            catPaid,
          );
          categoryBalances.add(
            CategoryFeeBalance(
              categoryId: category.id,
              categoryName: category.nameEn,
              isRecurring: category.isRecurring,
              baseFee: structure.amount,
              effectiveFee: effectiveFee,
              paidAmount: catPaid,
              remainingAmount: catRemaining,
              status: catStatus,
            ),
          );
        }

        // 4. Aggregate top-level StudentFeeRecord totals from category balances
        final double? totalFee;
        final double displayedPaid;
        final double remaining;
        final StudentFeeStatus status;

        if (categoryBalances.isNotEmpty) {
          final hasAnyFee =
              categoryBalances.any((b) => b.effectiveFee != null);
          totalFee = hasAnyFee
              ? _round2(
                  categoryBalances.fold<double>(
                    0.0,
                    (sum, b) => sum + (b.effectiveFee ?? 0.0),
                  ),
                )
              : null;
          displayedPaid = _round2(
            categoryBalances.fold<double>(
              0.0,
              (sum, b) => sum + b.paidAmount,
            ),
          );
          remaining = _round2(
            categoryBalances.fold<double>(
              0.0,
              (sum, b) => sum + b.remainingAmount,
            ),
          );
          if (totalFee == null) {
            status = StudentFeeStatus.notSet;
          } else if (totalFee == 0 || remaining <= 0) {
            status = StudentFeeStatus.paid;
          } else if (displayedPaid <= 0) {
            status = StudentFeeStatus.unpaid;
          } else {
            status = StudentFeeStatus.partial;
          }
        } else {
          totalFee = null;
          displayedPaid =
              _round2(_isAllTime ? allTimeStudentPaid : monthlyPaidAmount);
          remaining = 0.0;
          status = StudentFeeStatus.notSet;
        }

        computedRecords.add(
          StudentFeeRecord(
            studentId: student.id,
            studentName: student.name,
            fatherName: student.fatherName,
            rollNumber: student.rollNumber,
            classId: student.classId,
            section: 'A',
            totalFee: totalFee,
            paidAmount: displayedPaid,
            allTimePaidAmount: _round2(allTimeStudentPaid),
            remainingAmount: remaining,
            status: status,
            payments: studentPayments,
            categoryBalances: categoryBalances,
            customMonthlyFee: student.customMonthlyFee,
            unclassifiedLegacyPaidAmount: _round2(unclassifiedLegacyPaid),
            unclassifiedLegacyPaymentCount: unclassifiedLegacyCount,
          ),
        );
      }

      _allTimeTotalPaid = _round2(classAllTimePaid);
      _classSummary = FeeCalculator.calculateClassSummary(
        classId: classId,
        records: computedRecords,
      );

      _allFeeRecords = computedRecords;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Map<String, StudentFeeOverride> _buildActiveOverrideMap() =>
      buildActiveOverrideMap(_feeCategories, _classStudentOverrides);

  /// Per-student active override used as the legacy monthly fallback in
  /// [computeFees] (a recurring-category override wins).
  static Map<String, StudentFeeOverride> buildActiveOverrideMap(
    List<FeeCategory> categories,
    List<StudentFeeOverride> overrides,
  ) {
    final recurringCategoryIds = categories
        .where((c) => c.isActive && c.isRecurring)
        .map((c) => c.id)
        .toSet();
    final map = <String, StudentFeeOverride>{};
    for (final override in overrides) {
      if (!override.isActive) continue;
      final existing = map[override.studentId];
      if (existing == null ||
          recurringCategoryIds.contains(override.categoryId)) {
        map[override.studentId] = override;
      }
    }
    return map;
  }

  /// Fetches fee categories, student overrides, and (optionally) class fee
  /// structures for the active institution.
  Future<void> loadFeeCategoriesAndOverrides({String? classId}) async {
    if (feeRepository == null) return;
    final futures = <Future<dynamic>>[
      feeRepository!.getFeeCategories(),
      feeRepository!.getStudentFeeOverrides(),
    ];
    final trimmedClassId = classId?.trim();
    if (trimmedClassId != null && trimmedClassId.isNotEmpty) {
      futures.add(feeRepository!.getFeeStructures(classId: trimmedClassId));
    }
    final results = await Future.wait(futures);
    _feeCategories = List<FeeCategory>.from(results[0] as List<FeeCategory>);
    _classStudentOverrides =
        List<StudentFeeOverride>.from(results[1] as List<StudentFeeOverride>);
    if (trimmedClassId != null &&
        trimmedClassId.isNotEmpty &&
        results.length > 2) {
      final fetchedStructures =
          List<FeeStructure>.from(results[2] as List<FeeStructure>);
      _feeStructures = List<FeeStructure>.from(_feeStructures)
        ..removeWhere((s) => s.classId == trimmedClassId)
        ..addAll(fetchedStructures);
    }
    _cachedStudentOverrides = _buildActiveOverrideMap();
  }

  /// Fetches fee categories for the active institution.
  Future<void> fetchFeeCategories() async {
    if (feeRepository == null) return;
    _errorMessage = null;
    try {
      _feeCategories =
          List<FeeCategory>.from(await feeRepository!.getFeeCategories());
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Creates or updates a [FeeCategory] for the active institution.
  Future<bool> saveFeeCategory(
    FeeCategory category, {
    required bool isUpdate,
  }) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      if (isUpdate) {
        await feeRepository!.updateFeeCategory(category);
        final idx = _feeCategories.indexWhere((c) => c.id == category.id);
        if (idx != -1) {
          _feeCategories[idx] = category;
        } else {
          _feeCategories.add(category);
        }
      } else {
        final created = await feeRepository!.createFeeCategory(category);
        _feeCategories.add(created);
      }
      _feeCategories.sort(
        (a, b) => a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase()),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Activates or deactivates a [FeeCategory] for the active institution.
  Future<bool> toggleFeeCategoryActive(String categoryId, bool isActive) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      await feeRepository!.setFeeCategoryActive(categoryId, isActive);
      final idx = _feeCategories.indexWhere((c) => c.id == categoryId);
      if (idx != -1) {
        _feeCategories[idx] = _feeCategories[idx].copyWith(isActive: isActive);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Fetches class-wise [FeeStructure] records for the active institution.
  Future<void> fetchFeeStructures({String? classId}) async {
    if (feeRepository == null) return;
    _errorMessage = null;
    try {
      final fetched =
          await feeRepository!.getFeeStructures(classId: classId);
      if (classId != null && classId.trim().isNotEmpty) {
        _feeStructures = List<FeeStructure>.from(_feeStructures)
          ..removeWhere((s) => s.classId == classId.trim())
          ..addAll(fetched);
      } else {
        _feeStructures = List<FeeStructure>.from(fetched);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Creates or updates a class-wise [FeeStructure] for the active institution.
  Future<bool> saveFeeStructure(
    FeeStructure structure, {
    required bool isUpdate,
  }) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      if (structure.amount < 0) {
        _errorMessage = 'invalid-amount';
        notifyListeners();
        return false;
      }

      final existing = getStructureForClassAndCategory(
        structure.classId.trim(),
        structure.categoryId.trim(),
      );

      if (isUpdate || existing != null) {
        final target = existing != null && !isUpdate
            ? structure.copyWith(
                id: existing.id,
                createdAt: existing.createdAt,
                institutionId: existing.institutionId,
              )
            : structure;
        await feeRepository!.updateFeeStructure(target);
        final idx = _feeStructures.indexWhere((s) => s.id == target.id);
        if (idx != -1) {
          _feeStructures[idx] = target;
        } else {
          _feeStructures.add(target);
        }
      } else {
        final created = await feeRepository!.createFeeStructure(structure);
        _feeStructures.add(created);
      }
      if (_cachedClassId == structure.classId.trim()) {
        _recomputeFees();
      } else {
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Activates or deactivates an individual [FeeStructure].
  Future<bool> toggleFeeStructureActive(
    String structureId,
    bool isActive,
  ) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      await feeRepository!.setFeeStructureActive(structureId, isActive);
      final idx = _feeStructures.indexWhere((s) => s.id == structureId);
      if (idx != -1) {
        _feeStructures[idx] = _feeStructures[idx].copyWith(
          isActive: isActive,
          updatedAt: DateTime.now(),
        );
      }
      if (_cachedClassId != null) {
        _recomputeFees();
      } else {
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Creates or updates a [StudentFeeOverride] and refreshes effective fee calculations.
  Future<bool> saveStudentFeeOverride(
    StudentFeeOverride override, {
    required bool isUpdate,
  }) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      if (isUpdate) {
        await feeRepository!.updateStudentFeeOverride(override);
        final idx = _classStudentOverrides.indexWhere(
          (o) =>
              o.id == override.id ||
              (o.studentId == override.studentId &&
                  o.categoryId == override.categoryId),
        );
        if (idx != -1) {
          _classStudentOverrides[idx] = override;
        } else {
          _classStudentOverrides.add(override);
        }
      } else {
        final created = await feeRepository!.createStudentFeeOverride(override);
        _classStudentOverrides.add(created);
      }
      _cachedStudentOverrides = _buildActiveOverrideMap();
      _recomputeFees();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Activates or deactivates an existing [StudentFeeOverride] and refreshes calculations.
  Future<bool> toggleStudentFeeOverrideActive(
    String overrideId,
    bool isActive,
  ) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      await feeRepository!.setStudentFeeOverrideActive(overrideId, isActive);
      final idx = _classStudentOverrides.indexWhere((o) => o.id == overrideId);
      if (idx != -1) {
        _classStudentOverrides[idx] = _classStudentOverrides[idx].copyWith(
          isActive: isActive,
          updatedAt: DateTime.now(),
        );
      }
      _cachedStudentOverrides = _buildActiveOverrideMap();
      _recomputeFees();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Fetches persistent Firestore fee payments and recomputes fees.
  Future<void> fetchClassPayments({
    required String classId,
    required List<Student> students,
    double? classMonthlyFee,
  }) async {
    if (feeRepository == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payments = await feeRepository!.getPaymentsByClassId(classId);
      try {
        await loadFeeCategoriesAndOverrides(classId: classId);
      } catch (_) {
        // Keep existing payments/fees functional if categories/structures/overrides fail to load
      }
      computeFees(
        classId: classId,
        students: students,
        firestorePayments: payments,
        defaultClassMonthlyFee: classMonthlyFee,
        studentOverrides: _cachedStudentOverrides,
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Returns the effective monthly fee for [studentId], or null if not set.
  double? getStudentMonthlyFee(String studentId) {
    Student? matchedStudent;
    for (final s in _cachedStudents) {
      if (s.id == studentId) {
        matchedStudent = s;
        break;
      }
    }

    final monthlyCategory = _resolveMonthlyTuitionCategory(_feeCategories);
    final monthlyCategoryId = monthlyCategory?.id ?? legacyMonthlyCategoryId;

    FeeStructure? activeMonthlyStructure;
    if (monthlyCategory != null && _cachedClassId != null) {
      for (final s in _feeStructures) {
        if (s.classId == _cachedClassId &&
            s.categoryId == monthlyCategory.id &&
            s.isActive) {
          activeMonthlyStructure = s;
          break;
        }
      }
    }

    if (activeMonthlyStructure != null) {
      final override = _findActiveOverride(
        studentId,
        monthlyCategory!.id,
        monthlyCategoryId,
        _cachedStudentOverrides,
      );
      return FeeCalculator.calculateEffectiveFee(
        baseClassFee: activeMonthlyStructure.amount,
        override: override,
      );
    }

    final double? baseClassFee = (_cachedClassFeeStructure != null &&
            _cachedClassId != null &&
            _cachedClassFeeStructure!.containsKey(_cachedClassId))
        ? _cachedClassFeeStructure![_cachedClassId]
        : _cachedDefaultClassMonthlyFee;
    final double? baseOrLegacyFee =
        matchedStudent?.customMonthlyFee ?? baseClassFee;
    final override = _findActiveOverride(
      studentId,
      monthlyCategoryId,
      monthlyCategoryId,
      _cachedStudentOverrides,
    );
    return FeeCalculator.calculateEffectiveFee(
      baseClassFee: baseOrLegacyFee,
      override: override,
    );
  }

  /// Returns total paid for [studentId] in [billingMonth] (`YYYY-MM`),
  /// optionally excluding [excludePaymentId] when editing an existing payment.
  double getMonthlyPaidAmount(
    String studentId,
    String billingMonth, {
    String? excludePaymentId,
    List<FeePayment>? overrideFirestorePayments,
  }) {
    double sum = 0.0;
    final monthlyCategory = _resolveMonthlyTuitionCategory(_feeCategories);
    final monthlyCategoryId = monthlyCategory?.id ?? legacyMonthlyCategoryId;
    final firestoreList = overrideFirestorePayments ?? _cachedFirestorePayments;
    if (firestoreList != null) {
      for (final payment in firestoreList) {
        if (payment.studentId == studentId &&
            (excludePaymentId == null || payment.id != excludePaymentId) &&
            _resolvePaymentCategoryId(payment, monthlyCategoryId) ==
                monthlyCategoryId &&
            _resolvePaymentMonth(payment) == billingMonth) {
          sum += payment.amount;
        }
      }
    }
    if (_cachedLegacyFees != null) {
      final parsedStudentId = int.tryParse(studentId);
      if (parsedStudentId != null) {
        for (final fee in _cachedLegacyFees!) {
          if (fee.studentId == parsedStudentId &&
              (excludePaymentId == null || fee.id.toString() != excludePaymentId) &&
              FeeCalculator.extractBillingMonth(fee.date) == billingMonth) {
            sum += fee.amount;
          }
        }
      }
    }
    return double.parse(sum.toStringAsFixed(2));
  }

  /// Returns the effective fee for [studentId] and [categoryId], or null if not set.
  double? getStudentCategoryFee(String studentId, String categoryId) {
    final trimmedCategoryId = categoryId.trim();
    if (trimmedCategoryId.isEmpty) {
      return getStudentMonthlyFee(studentId);
    }

    final monthlyCategory = _resolveMonthlyTuitionCategory(_feeCategories);
    final monthlyCategoryId = monthlyCategory?.id ?? legacyMonthlyCategoryId;

    if (_cachedClassId != null) {
      for (final s in _feeStructures) {
        if (s.classId == _cachedClassId &&
            s.categoryId == trimmedCategoryId &&
            s.isActive) {
          final override = _findActiveOverride(
            studentId,
            trimmedCategoryId,
            monthlyCategoryId,
            _cachedStudentOverrides,
          );
          return FeeCalculator.calculateEffectiveFee(
            baseClassFee: s.amount,
            override: override,
          );
        }
      }
    }

    if (trimmedCategoryId == monthlyCategoryId ||
        trimmedCategoryId == legacyMonthlyCategoryId) {
      return getStudentMonthlyFee(studentId);
    }
    return null;
  }

  /// Returns total paid for [studentId] and [categoryId].
  /// Recurring categories are scoped to [billingMonth] (`YYYY-MM`);
  /// one-time categories are summed across all dates.
  double getCategoryPaidAmount(
    String studentId,
    String categoryId, {
    required String billingMonth,
    String? excludePaymentId,
    List<FeePayment>? overrideFirestorePayments,
  }) {
    final trimmedCategoryId = categoryId.trim();
    final monthlyCategory = _resolveMonthlyTuitionCategory(_feeCategories);
    final monthlyCategoryId = monthlyCategory?.id ?? legacyMonthlyCategoryId;

    bool isRecurring = true;
    for (final c in _feeCategories) {
      if (c.id == trimmedCategoryId) {
        isRecurring = c.isRecurring;
        break;
      }
    }

    double sum = 0.0;
    final firestoreList = overrideFirestorePayments ?? _cachedFirestorePayments;
    if (firestoreList != null) {
      for (final payment in firestoreList) {
        if (payment.studentId == studentId &&
            (excludePaymentId == null || payment.id != excludePaymentId)) {
          final paymentCatId =
              _resolvePaymentCategoryId(payment, monthlyCategoryId);
          final matchesCategory = paymentCatId == trimmedCategoryId;
          final matchesScope =
              !isRecurring || _resolvePaymentMonth(payment) == billingMonth;
          if (matchesCategory && matchesScope) {
            sum += payment.amount;
          }
        }
      }
    }

    if (_cachedLegacyFees != null &&
        (trimmedCategoryId == monthlyCategoryId ||
            trimmedCategoryId == legacyMonthlyCategoryId)) {
      final parsedStudentId = int.tryParse(studentId);
      if (parsedStudentId != null) {
        for (final fee in _cachedLegacyFees!) {
          if (fee.studentId == parsedStudentId &&
              (excludePaymentId == null ||
                  fee.id.toString() != excludePaymentId) &&
              FeeCalculator.extractBillingMonth(fee.date) == billingMonth) {
            sum += fee.amount;
          }
        }
      }
    }

    return _round2(sum);
  }

  /// Returns remaining fee for [studentId] and [categoryId],
  /// or null if no fee is configured for that category.
  double? getStudentCategoryRemaining(
    String studentId,
    String categoryId, {
    required String billingMonth,
    String? excludePaymentId,
  }) {
    final totalFee = getStudentCategoryFee(studentId, categoryId);
    if (totalFee == null) return null;
    final paid = getCategoryPaidAmount(
      studentId,
      categoryId,
      billingMonth: billingMonth,
      excludePaymentId: excludePaymentId,
    );
    return FeeCalculator.calculateRemaining(totalFee, paid);
  }

  /// Returns remaining fee for [studentId] in [billingMonth] (`YYYY-MM`),
  /// or null if no monthly fee is configured.
  double? getStudentMonthlyRemaining(
    String studentId,
    String billingMonth, {
    String? excludePaymentId,
  }) {
    final totalFee = getStudentMonthlyFee(studentId);
    if (totalFee == null) return null;
    final paid = getMonthlyPaidAmount(
      studentId,
      billingMonth,
      excludePaymentId: excludePaymentId,
    );
    return FeeCalculator.calculateRemaining(totalFee, paid);
  }

  Future<bool> _validatePaymentAgainstMonthlyLimit(
    FeePayment payment, {
    String? excludePaymentId,
  }) async {
    final billingMonth = _resolvePaymentMonth(payment);
    final categoryId = payment.categoryId?.trim();
    final hasCategory = categoryId != null && categoryId.isNotEmpty;

    final totalFee = hasCategory
        ? getStudentCategoryFee(payment.studentId, categoryId)
        : getStudentMonthlyFee(payment.studentId);

    List<FeePayment>? paymentsForStudent = _cachedFirestorePayments;
    if (paymentsForStudent == null && feeRepository != null) {
      paymentsForStudent =
          await feeRepository!.getPaymentsByStudentId(payment.studentId);
    }

    final alreadyPaid = hasCategory
        ? getCategoryPaidAmount(
            payment.studentId,
            categoryId,
            billingMonth: billingMonth,
            excludePaymentId: excludePaymentId,
            overrideFirestorePayments: paymentsForStudent,
          )
        : getMonthlyPaidAmount(
            payment.studentId,
            billingMonth,
            excludePaymentId: excludePaymentId,
            overrideFirestorePayments: paymentsForStudent,
          );

    final validationError = FeeCalculator.validatePaymentAmount(
      totalFee: totalFee,
      alreadyPaidInMonth: alreadyPaid,
      paymentAmount: payment.amount,
    );

    if (validationError == 'invalid-amount') {
      _errorMessage = 'invalid-amount';
      notifyListeners();
      return false;
    }

    if (validationError == 'overpayment') {
      final remaining = FeeCalculator.calculateRemaining(totalFee, alreadyPaid);
      _errorMessage = 'overpayment:${remaining.toStringAsFixed(2)}';
      notifyListeners();
      return false;
    }

    return true;
  }

  /// Records a new fee payment to Firestore after validating monthly remaining balance.
  Future<bool> recordPayment(FeePayment payment) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      final isValid = await _validatePaymentAgainstMonthlyLimit(payment);
      if (!isValid) return false;

      await feeRepository!.recordPayment(payment);
      if (_cachedFirestorePayments != null) {
        _cachedFirestorePayments!.add(payment);
        _recomputeFees();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Updates an existing fee payment after validating monthly remaining balance.
  Future<bool> updatePayment(FeePayment payment) async {
    if (feeRepository == null) return false;
    _errorMessage = null;
    try {
      final isValid = await _validatePaymentAgainstMonthlyLimit(
        payment,
        excludePaymentId: payment.id.isNotEmpty ? payment.id : null,
      );
      if (!isValid) return false;

      await feeRepository!.recordPayment(payment);
      if (_cachedFirestorePayments != null) {
        final idx = _cachedFirestorePayments!.indexWhere((p) => p.id == payment.id);
        if (idx != -1) {
          _cachedFirestorePayments![idx] = payment;
        } else {
          _cachedFirestorePayments!.add(payment);
        }
        _recomputeFees();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Deletes a fee payment from Firestore and recomputes.
  Future<bool> deletePayment(String paymentId) async {
    if (feeRepository == null) return false;
    try {
      await feeRepository!.deletePayment(paymentId);
      if (_cachedFirestorePayments != null) {
        _cachedFirestorePayments!.removeWhere((p) => p.id == paymentId);
        _recomputeFees();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Fetches persistent Firestore fee payments for a specific student.
  Future<void> fetchPaymentsForStudent(String studentId) async {
    if (feeRepository == null) {
      _studentPaymentsError = 'Fee repository is not configured';
      notifyListeners();
      return;
    }

    _isLoadingStudentPayments = true;
    _studentPaymentsError = null;
    notifyListeners();

    try {
      _studentPayments =
          List<FeePayment>.from(await feeRepository!.getPaymentsByStudentId(studentId));
    } catch (e) {
      _studentPaymentsError = e.toString();
    } finally {
      _isLoadingStudentPayments = false;
      notifyListeners();
    }
  }
}
