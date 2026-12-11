import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/services/fee_calculator.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/providers/fee_provider.dart';

class AdminFeesScreen extends StatefulWidget {
  final String? initialClassId;

  const AdminFeesScreen({
    super.key,
    this.initialClassId,
  });

  @override
  State<AdminFeesScreen> createState() => _AdminFeesScreenState();
}

class _AdminFeesScreenState extends State<AdminFeesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() async {
    final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
    FeeProvider? feeProvider;
    try {
      feeProvider = Provider.of<FeeProvider>(context, listen: false);
    } catch (_) {}

    if (classProvider.classes.isEmpty) {
      await classProvider.fetchClasses();
    }
    if (feeProvider != null) {
      await feeProvider.loadFees();
    }

    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();
    if (activeClasses.isEmpty) return;

    String targetClassId = widget.initialClassId ?? activeClasses.first.id;
    if (!activeClasses.any((c) => c.id == targetClassId)) {
      targetClassId = activeClasses.first.id;
    }

    _selectClass(targetClassId);
  }

  void _selectClass(String classId) async {
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final adminFeeProvider = Provider.of<AdminFeeProvider>(context, listen: false);
    final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
    FeeProvider? feeProvider;
    try {
      feeProvider = Provider.of<FeeProvider>(context, listen: false);
    } catch (_) {}

    adminFeeProvider.selectClassId(classId);

    // Fetch students for this class
    await studentProvider.fetchStudentsByClassId(classId);

    final selectedClass = classProvider.classes.firstWhere(
      (c) => c.id == classId,
      orElse: () => classProvider.classes.first,
    );

    if (adminFeeProvider.feeRepository != null) {
      await adminFeeProvider.fetchClassPayments(
        classId: classId,
        students: studentProvider.students,
        classMonthlyFee: selectedClass.monthlyFee,
      );
    } else {
      adminFeeProvider.computeFees(
        classId: classId,
        students: studentProvider.students,
        legacyFees: feeProvider?.fees,
        defaultClassMonthlyFee: selectedClass.monthlyFee,
      );
    }
  }

  String _getLocalizedClassName(BuildContext context, MadrasaClass cls) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return cls.nameUr.trim().isNotEmpty ? cls.nameUr : cls.nameEn;
      case 'ar':
        return cls.nameAr.trim().isNotEmpty ? cls.nameAr : cls.nameEn;
      case 'en':
      default:
        return cls.nameEn.trim().isNotEmpty
            ? cls.nameEn
            : (cls.nameUr.trim().isNotEmpty ? cls.nameUr : cls.nameAr);
    }
  }

  String _formatMonthYear(BuildContext context, int year, int month) {
    const enMonths = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const urMonths = [
      'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون',
      'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر'
    ];
    const arMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    final lang = Localizations.localeOf(context).languageCode;
    final monthIndex = (month - 1).clamp(0, 11);
    final monthName = switch (lang) {
      'ur' => urMonths[monthIndex],
      'ar' => arMonths[monthIndex],
      _ => enMonths[monthIndex],
    };
    return '$monthName $year';
  }

  void _showMonthYearPicker(BuildContext context, AdminFeeProvider provider) {
    int tempYear = provider.selectedYear;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setDialogState(() => tempYear--);
                    },
                  ),
                  Text('$tempYear', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setDialogState(() => tempYear++);
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(12, (index) {
                    final monthNum = index + 1;
                    final isSelected = !provider.isAllTime &&
                        provider.selectedMonth == monthNum &&
                        provider.selectedYear == tempYear;
                    final label = _formatMonthYear(context, tempYear, monthNum).split(' ')[0];
                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (selected) {
                        provider.setMonthYear(tempYear, monthNum);
                        Navigator.pop(ctx);
                      },
                    );
                  }),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getStatusText(BuildContext context, StudentFeeStatus status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case StudentFeeStatus.paid:
        return l10n.paid;
      case StudentFeeStatus.partial:
        return l10n.partial;
      case StudentFeeStatus.unpaid:
        return l10n.unpaid;
      case StudentFeeStatus.notSet:
        return l10n.feeNotSet;
    }
  }

  Color _getStatusColor(StudentFeeStatus status) {
    switch (status) {
      case StudentFeeStatus.paid:
        return Colors.green;
      case StudentFeeStatus.partial:
        return Colors.orange;
      case StudentFeeStatus.unpaid:
        return Colors.redAccent;
      case StudentFeeStatus.notSet:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider = Provider.of<MadrasaClassProvider>(context);
    final adminFeeProvider = Provider.of<AdminFeeProvider>(context);
    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminFeesManagement),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_outlined),
            tooltip: l10n.manageClassFeeStructures,
            onPressed: activeClasses.isEmpty
                ? null
                : () => _showManageClassFeeStructuresSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: l10n.manageFeeCategories,
            onPressed: () => _showManageFeeCategoriesSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              icon: const Icon(Icons.dashboard_outlined),
              text: l10n.feeOverview,
            ),
            Tab(
              icon: const Icon(Icons.people_outline),
              text: l10n.studentFees,
            ),
          ],
        ),
      ),
      body: classProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : activeClasses.isEmpty
              ? Center(child: Text(l10n.noClassesFound))
              : Column(
                  children: [
                    _buildFilterHeader(context, activeClasses, adminFeeProvider),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildOverviewTab(context, adminFeeProvider),
                          _buildStudentFeesTab(context, adminFeeProvider),
                        ],
                      ),
                    ),
                  ],
                ),
      floatingActionButton: activeClasses.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => _showRecordPaymentDialog(context),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              tooltip: l10n.recordPayment,
              child: const Icon(Icons.add),
            ),
    );
  }

  Widget _buildFilterHeader(
    BuildContext context,
    List<MadrasaClass> activeClasses,
    AdminFeeProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedClassId = provider.selectedClassId ??
        (activeClasses.isNotEmpty ? activeClasses.first.id : '');

    final selectedClass = activeClasses.firstWhere(
      (c) => c.id == selectedClassId,
      orElse: () => activeClasses.isNotEmpty
          ? activeClasses.first
          : MadrasaClass(
              id: '',
              nameEn: '',
              nameUr: '',
              nameAr: '',
              sortOrder: 0,
              createdAt: DateTime.now(),
            ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Class dropdown
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: activeClasses.any((c) => c.id == selectedClassId)
                      ? selectedClassId
                      : (activeClasses.isNotEmpty ? activeClasses.first.id : null),
                  decoration: InputDecoration(
                    labelText: l10n.selectClass,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: activeClasses.map((cls) {
                    return DropdownMenuItem<String>(
                      value: cls.id,
                      child: Text(
                        _getLocalizedClassName(context, cls),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      _selectClass(val);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Section filter
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: provider.selectedSection,
                  decoration: InputDecoration(
                    labelText: l10n.section,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text(l10n.allSections, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'A',
                      child: Text(l10n.sectionA, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      provider.selectSection(val);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 16,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: RichText(
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      text: '${l10n.monthlyFee}: ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                      ),
                      children: [
                        TextSpan(
                          text: selectedClass.monthlyFee != null
                              ? l10n.currencyFormat(
                                  selectedClass.monthlyFee! % 1 == 0
                                      ? selectedClass.monthlyFee!.toInt().toString()
                                      : selectedClass.monthlyFee!.toStringAsFixed(0),
                                )
                              : l10n.feeNotSet,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: selectedClass.monthlyFee != null
                                ? (isDark ? Colors.white : Colors.black87)
                                : Colors.amber.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: selectedClass.id.isNotEmpty
                      ? () => _showSetClassFeeDialog(context, selectedClass)
                      : null,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selectedClass.monthlyFee != null
                              ? Icons.edit
                              : Icons.add_circle_outline,
                          size: 14,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          selectedClass.monthlyFee != null
                              ? l10n.editFee
                              : l10n.setFee,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    AdminFeeProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final summary = provider.classSummary;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (provider.selectedClassId != null) {
          _selectClass(provider.selectedClassId!);
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          _buildMonthSelector(context, provider),
          const SizedBox(height: 8),
          if (summary != null && !summary.hasFeeStructure) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.feeStructureNotSet,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.amber.shade900,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.add_circle_outline, size: 14),
                    label: Text(
                      l10n.setFee,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      final classProvider = Provider.of<MadrasaClassProvider>(
                          context,
                          listen: false);
                      final currentCls = classProvider.classes.firstWhere(
                        (c) => c.id == provider.selectedClassId,
                        orElse: () => classProvider.classes.first,
                      );
                      _showSetClassFeeDialog(context, currentCls);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          // KPI Metric cards
          if (summary != null) ...[
            _buildSummaryCards(context, summary, provider),
            const SizedBox(height: 10),
            _buildStatusDistributionCard(context, summary),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthSelector(
    BuildContext context,
    AdminFeeProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formattedMonth = _formatMonthYear(context, provider.selectedYear, provider.selectedMonth);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: l10n.previousMonth,
            onPressed: () => provider.previousMonth(),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _showMonthYearPicker(context, provider),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month, size: 15, color: AppTheme.primaryColor),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        provider.isAllTime ? l10n.all : formattedMonth,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: l10n.nextMonth,
            onPressed: () => provider.nextMonth(),
          ),
          const SizedBox(width: 4),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () {
              if (provider.isAllTime) {
                provider.setMonthYear(DateTime.now().year, DateTime.now().month);
              } else {
                provider.setAllTime();
              }
            },
            child: Text(
              provider.isAllTime ? l10n.monthly : l10n.all,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: provider.isAllTime ? AppTheme.primaryColor : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(
    BuildContext context,
    ClassFeeSummary summary,
    AdminFeeProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;

    final totalFeesText = summary.hasFeeStructure
        ? l10n.currencyFormat(summary.totalFees % 1 == 0
            ? summary.totalFees.toInt().toString()
            : summary.totalFees.toStringAsFixed(0))
        : l10n.feeNotSet;
    final paidText = l10n.currencyFormat(summary.totalPaid % 1 == 0
        ? summary.totalPaid.toInt().toString()
        : summary.totalPaid.toStringAsFixed(0));
    final remainingText = summary.hasFeeStructure
        ? l10n.currencyFormat(summary.totalRemaining % 1 == 0
            ? summary.totalRemaining.toInt().toString()
            : summary.totalRemaining.toStringAsFixed(0))
        : l10n.feeNotSet;
    final allTimePaidText = l10n.currencyFormat(provider.allTimeTotalPaid % 1 == 0
        ? provider.allTimeTotalPaid.toInt().toString()
        : provider.allTimeTotalPaid.toStringAsFixed(0));

    final collectionRate = !provider.isAllTime &&
            summary.hasFeeStructure &&
            summary.totalFees > 0
        ? (summary.totalPaid / summary.totalFees * 100).clamp(0.0, 100.0)
        : null;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            final aspectRatio = constraints.maxWidth > 360 ? 1.85 : 1.7;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: aspectRatio,
              children: [
                _buildStatCard(
                  context,
                  l10n.totalStudents,
                  '${summary.totalStudents}',
                  Icons.people,
                  AppTheme.primaryColor,
                ),
                _buildStatCard(
                  context,
                  l10n.totalFees,
                  totalFeesText,
                  Icons.account_balance_wallet,
                  Colors.teal,
                ),
                _buildStatCard(
                  context,
                  l10n.paidAmount,
                  paidText,
                  Icons.check_circle_outline,
                  Colors.green,
                ),
                _buildStatCard(
                  context,
                  l10n.remainingAmount,
                  remainingText,
                  Icons.pending_actions,
                  summary.totalRemaining > 0 ? Colors.orange : Colors.grey,
                ),
              ],
            );
          },
        ),
        if (collectionRate != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.paid}: ${collectionRate.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '$paidText / $totalFeesText',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: collectionRate / 100,
                    minHeight: 7,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      collectionRate >= 100
                          ? Colors.green
                          : (collectionRate > 50 ? Colors.teal : Colors.orange),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (!provider.isAllTime && provider.allTimeTotalPaid > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.allTimePaid,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  allTimePaidText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(icon, color: color, size: 18),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDistributionCard(
    BuildContext context,
    ClassFeeSummary summary,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.feeStatus,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatusCount(
                    context,
                    l10n.paid,
                    summary.paidStudentsCount,
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildStatusCount(
                    context,
                    l10n.partial,
                    summary.partialStudentsCount,
                    Colors.orange,
                    Icons.incomplete_circle,
                  ),
                ),
                Expanded(
                  child: _buildStatusCount(
                    context,
                    l10n.unpaid,
                    summary.unpaidStudentsCount,
                    Colors.redAccent,
                    Icons.cancel,
                  ),
                ),
                if (!summary.hasFeeStructure)
                  Expanded(
                    child: _buildStatusCount(
                      context,
                      l10n.feeNotSet,
                      summary.notSetCount,
                      Colors.grey,
                      Icons.help_outline,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCount(
    BuildContext context,
    String label,
    int count,
    Color color,
    IconData icon,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildStudentFeesTab(
    BuildContext context,
    AdminFeeProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider = Provider.of<MadrasaClassProvider>(context);
    final activeClasses =
        classProvider.classes.where((c) => c.isActive).toList();
    final records = provider.filteredFeeRecords;
    final summary = provider.classSummary;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final headerSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Clearly labeled category & structure management actions + compact class summary
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('manage_fee_categories_btn'),
                    onPressed: () => _showManageFeeCategoriesSheet(context),
                    icon: const Icon(Icons.category_outlined, size: 16),
                    label: Text(
                      l10n.manageFeeCategories,
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('manage_class_structures_btn'),
                    onPressed: activeClasses.isEmpty
                        ? null
                        : () => _showManageClassFeeStructuresSheet(context),
                    icon: const Icon(Icons.account_balance_outlined, size: 16),
                    label: Text(
                      l10n.manageClassFeeStructures,
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              if (summary != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildCompactStatusCountPill(
                      label: l10n.paid,
                      count: summary.paidStudentsCount,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 6),
                    _buildCompactStatusCountPill(
                      label: l10n.partial,
                      count: summary.partialStudentsCount,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    _buildCompactStatusCountPill(
                      label: l10n.unpaid,
                      count: summary.unpaidStudentsCount,
                      color: Colors.redAccent,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Search and filter row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchFeesPrompt,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (val) {
                  provider.setSearchQuery(val);
                },
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.all),
                      selected: provider.statusFilter == 'all',
                      onSelected: (selected) {
                        if (selected) provider.setStatusFilter('all');
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.paid),
                      selected: provider.statusFilter == 'paid',
                      selectedColor: Colors.green.withValues(alpha: 0.2),
                      onSelected: (selected) {
                        if (selected) provider.setStatusFilter('paid');
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.partial),
                      selected: provider.statusFilter == 'partial',
                      selectedColor: Colors.orange.withValues(alpha: 0.2),
                      onSelected: (selected) {
                        if (selected) provider.setStatusFilter('partial');
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.unpaid),
                      selected: provider.statusFilter == 'unpaid',
                      selectedColor: Colors.redAccent.withValues(alpha: 0.2),
                      onSelected: (selected) {
                        if (selected) provider.setStatusFilter('unpaid');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (records.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          headerSection,
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _searchController.text.isNotEmpty
                    ? l10n.noStudentsMatchingFeeSearch
                    : l10n.noStudentsInClass,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: records.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return headerSection;
        final record = records[index - 1];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildStudentFeeCard(context, record),
        );
      },
    );
  }

  Widget _buildCompactStatusCountPill({
    required String label,
    required int count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Text(
          '$label: $count',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildCardAmountRow({
    required String label,
    required String value,
    required Color valueColor,
    required bool isDark,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  String _resolveBalanceCategoryName(
    BuildContext context,
    CategoryFeeBalance balance,
    List<FeeCategory> categories,
  ) {
    for (final cat in categories) {
      if (cat.id == balance.categoryId) {
        return _getLocalizedCategoryName(context, cat);
      }
    }
    return balance.categoryName;
  }

  Widget _buildStudentFeeCard(BuildContext context, StudentFeeRecord record) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);
    final statusColor = _getStatusColor(record.status);
    final statusText = _getStatusText(context, record.status);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showStudentFeeDetailsModal(context, record);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                record.studentName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (record.hasCustomFee) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: record.customMonthlyFee == 0
                                      ? Colors.blue.withValues(alpha: 0.15)
                                      : Colors.purple.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  record.customMonthlyFee == 0
                                      ? l10n.feeWaiver
                                      : l10n.customFee,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: record.customMonthlyFee == 0
                                        ? Colors.blue
                                        : Colors.purple,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.rollNumberPrefix}${record.rollNumber} • ${record.fatherName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              _buildCardAmountRow(
                label: l10n.totalFees,
                value: record.totalFee != null
                    ? l10n.currencyFormat(_formatAmount(record.totalFee!))
                    : l10n.feeNotSet,
                valueColor: isDark ? Colors.white : Colors.black87,
                isDark: isDark,
                isBold: true,
              ),
              _buildCardAmountRow(
                label: l10n.paidAmount,
                value: l10n.currencyFormat(_formatAmount(record.paidAmount)),
                valueColor: Colors.green,
                isDark: isDark,
                isBold: true,
              ),
              _buildCardAmountRow(
                label: l10n.remainingAmount,
                value: record.totalFee != null
                    ? l10n.currencyFormat(_formatAmount(record.remainingAmount))
                    : l10n.feeNotSet,
                valueColor:
                    (record.totalFee != null && record.remainingAmount > 0)
                        ? Colors.redAccent
                        : Colors.green,
                isDark: isDark,
                isBold: true,
              ),
              if (record.categoryBalances.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : Colors.grey.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < record.categoryBalances.length; i++) ...[
                        if (i > 0) const Divider(height: 14),
                        Builder(
                          builder: (context) {
                            final balance = record.categoryBalances[i];
                            final catStatusColor =
                                _getStatusColor(balance.status);
                            final catStatusText =
                                _getStatusText(context, balance.status);
                            final catName = _resolveBalanceCategoryName(
                              context,
                              balance,
                              adminFeeProvider.feeCategories,
                            );
                            final typeLabel = balance.isRecurring
                                ? l10n.recurringMonthly
                                : l10n.oneTimeFee;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$catName • $typeLabel',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: catStatusColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        catStatusText,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: catStatusColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                _buildCardAmountRow(
                                  label: l10n.totalFees,
                                  value: balance.effectiveFee != null
                                      ? l10n.currencyFormat(
                                          _formatAmount(balance.effectiveFee!),
                                        )
                                      : l10n.feeNotSet,
                                  valueColor:
                                      isDark ? Colors.white70 : Colors.black87,
                                  isDark: isDark,
                                ),
                                _buildCardAmountRow(
                                  label: l10n.paidAmount,
                                  value: l10n.currencyFormat(
                                    _formatAmount(balance.paidAmount),
                                  ),
                                  valueColor: Colors.green,
                                  isDark: isDark,
                                ),
                                _buildCardAmountRow(
                                  label: l10n.remainingAmount,
                                  value: balance.effectiveFee != null
                                      ? l10n.currencyFormat(
                                          _formatAmount(balance.remainingAmount),
                                        )
                                      : l10n.feeNotSet,
                                  valueColor: (balance.effectiveFee != null &&
                                          balance.remainingAmount > 0)
                                      ? Colors.redAccent
                                      : Colors.green,
                                  isDark: isDark,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (record.hasUnclassifiedLegacyPayments) ...[
                const SizedBox(height: 8),
                Container(
                  key: Key('unclassified_legacy_notice_${record.studentId}'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 15,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.unclassifiedLegacyPaymentsNotice(
                            record.unclassifiedLegacyPaymentCount,
                            l10n.currencyFormat(
                              _formatAmount(
                                record.unclassifiedLegacyPaidAmount,
                              ),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.amber[200]
                                : Colors.amber[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () => _showSetCustomFeeDialog(context, record),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            record.hasCustomFee ? Icons.edit : Icons.tune,
                            size: 13,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            record.hasCustomFee
                                ? l10n.editCustomFee
                                : l10n.setCustomFee,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStudentFeeDetailsModal(
    BuildContext context,
    StudentFeeRecord record,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);
    final cls = classProvider.classes.firstWhere(
      (c) => c.id == record.classId,
      orElse: () => MadrasaClass(
        id: record.classId,
        nameEn: 'Class',
        nameUr: 'کلاس',
        nameAr: 'فصل',
        sortOrder: 0,
        createdAt: DateTime.now(),
      ),
    );
    final className = _getLocalizedClassName(context, cls);
    final statusColor = _getStatusColor(record.status);
    final statusText = _getStatusText(context, record.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          record.studentName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  Text(
                    '$className • ${l10n.rollNumberPrefix}${record.rollNumber}',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  Text(
                    '${l10n.fatherName}: ${record.fatherName}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.studentFeeDetails,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Financial Breakdown Card
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            record.hasCustomFee
                                ? '${l10n.totalFees} (${l10n.customFee})'
                                : l10n.totalFees,
                            record.totalFee != null
                                ? l10n.currencyFormat(record.totalFee! % 1 == 0
                                    ? record.totalFee!.toInt().toString()
                                    : record.totalFee!.toStringAsFixed(0))
                                : l10n.feeNotSet,
                            isBold: true,
                          ),
                          const Divider(),
                          _buildDetailRow(
                            l10n.paidAmount,
                            l10n.currencyFormat(record.paidAmount % 1 == 0
                                ? record.paidAmount.toInt().toString()
                                : record.paidAmount.toStringAsFixed(0)),
                            valueColor: Colors.green,
                          ),
                          const Divider(),
                          _buildDetailRow(
                            l10n.remainingAmount,
                            record.totalFee != null
                                ? l10n.currencyFormat(record.remainingAmount % 1 == 0
                                    ? record.remainingAmount.toInt().toString()
                                    : record.remainingAmount.toStringAsFixed(0))
                                : l10n.feeNotSet,
                            valueColor: (record.totalFee != null && record.remainingAmount > 0)
                                ? Colors.redAccent
                                : Colors.grey,
                            isBold: true,
                          ),
                          const Divider(),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon: Icon(
                                  record.hasCustomFee ? Icons.edit : Icons.tune,
                                  size: 14,
                                ),
                                label: Text(
                                  record.hasCustomFee
                                      ? l10n.editCustomFee
                                      : l10n.setCustomFee,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showSetCustomFeeDialog(context, record);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category-based Student Fee Overrides section
                  Consumer<AdminFeeProvider>(
                    builder: (sheetCtx, feeProvider, _) {
                      final activeCategories = feeProvider.feeCategories
                          .where((c) => c.isActive)
                          .toList();
                      final studentOverrides =
                          feeProvider.getOverridesForStudent(record.studentId);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.feeOverrides,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(l10n.addFeeOverride),
                                onPressed: activeCategories.isEmpty
                                    ? null
                                    : () {
                                        Navigator.pop(ctx);
                                        _showStudentOverrideDialog(
                                          context,
                                          record,
                                        );
                                      },
                              ),
                            ],
                          ),
                          if (activeCategories.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                l10n.noFeeCategoriesFound,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          else if (studentOverrides.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                l10n.noFeeOverridesYet,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          else
                            ...studentOverrides.map((override) {
                              FeeCategory? matchedCategory;
                              for (final cat in feeProvider.feeCategories) {
                                if (cat.id == override.categoryId) {
                                  matchedCategory = cat;
                                  break;
                                }
                              }
                              final catLabel = matchedCategory != null
                                  ? _getLocalizedCategoryName(
                                      context,
                                      matchedCategory,
                                    )
                                  : override.categoryId;

                              final String subtitleText;
                              if (override.customAmount == 0) {
                                subtitleText = l10n.fullFeeExemption;
                              } else if (override.customAmount != null) {
                                subtitleText =
                                    '${l10n.customFee}: ${l10n.currencyFormat(_formatAmount(override.customAmount!))}';
                              } else {
                                subtitleText =
                                    '${l10n.discountAmount}: ${l10n.currencyFormat(_formatAmount(override.discountAmount))}';
                              }

                              return Card(
                                elevation: 0,
                                margin: const EdgeInsets.only(bottom: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: Colors.grey.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  title: Text(
                                    catLabel,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: override.isActive
                                          ? null
                                          : Colors.grey,
                                    ),
                                  ),
                                  subtitle: Text(
                                    subtitleText,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Switch(
                                        value: override.isActive,
                                        onChanged: (val) async {
                                          final ok = await feeProvider
                                              .toggleStudentFeeOverrideActive(
                                            override.id,
                                            val,
                                          );
                                          if (ok && context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.overrideUpdatedSuccess,
                                                ),
                                                backgroundColor:
                                                    AppTheme.primaryColor,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18),
                                        tooltip: l10n.editFeeOverride,
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          _showStudentOverrideDialog(
                                            context,
                                            record,
                                            existingOverride: override,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.paymentHistory,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.recordPayment),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showRecordPaymentDialog(
                            context,
                            preselectedStudentId: record.studentId,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (record.payments.isEmpty)
                    Card(
                      elevation: 0,
                      color: Colors.grey[100],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            l10n.noPaymentsRecorded,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    ...record.payments.map((payment) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        title: Text(
                          l10n.currencyFormat(payment.amount % 1 == 0
                              ? payment.amount.toInt().toString()
                              : payment.amount.toStringAsFixed(2)),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(payment.date),
                        trailing: payment.id != null
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18),
                                    tooltip: l10n.editFee,
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _showEditPaymentDialog(context, payment, record);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: Colors.redAccent),
                                    tooltip: l10n.delete,
                                    onPressed: () {
                                      _confirmDeletePayment(context, ctx, payment);
                                    },
                                  ),
                                ],
                              )
                            : null,
                      );
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeletePayment(
    BuildContext context,
    BuildContext sheetCtx,
    FeePaymentItem payment,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(
          '${l10n.delete}? (${l10n.currencyFormat(payment.amount % 1 == 0 ? payment.amount.toInt().toString() : payment.amount.toStringAsFixed(2))})',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dlgCtx);
              Navigator.pop(sheetCtx);
              final provider = Provider.of<AdminFeeProvider>(context, listen: false);
              if (payment.id != null) {
                await provider.deletePayment(payment.id.toString());
              }
            },
            child: Text(
              l10n.delete,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
  }

  String _localizeFeeError(
    AppLocalizations l10n,
    String? error, {
    String? fallback,
  }) {
    if (error == null || error.isEmpty) {
      return fallback ?? l10n.paymentRecordFailed;
    }
    if (error == 'invalid-amount') {
      return l10n.invalidAmount;
    }
    if (error.startsWith('overpayment:')) {
      final rem = double.tryParse(error.substring('overpayment:'.length)) ?? 0.0;
      if (rem <= 0) {
        return l10n.noRemainingFeeDue;
      }
      return l10n.overpaymentNotAllowed(l10n.currencyFormat(_formatAmount(rem)));
    }
    return error;
  }

  void _showEditPaymentDialog(
    BuildContext context,
    FeePaymentItem payment,
    StudentFeeRecord record,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AdminFeeProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final amountController = TextEditingController(
      text: payment.amount % 1 == 0
          ? payment.amount.toInt().toString()
          : payment.amount.toStringAsFixed(2),
    );
    String selectedDate = payment.date;
    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final billingMonth = FeeCalculator.extractBillingMonth(selectedDate);
          final remainingInMonth = provider.getStudentMonthlyRemaining(
            record.studentId,
            billingMonth,
            excludePaymentId: payment.id?.toString(),
          );

          return AlertDialog(
            title: Text(l10n.editFee),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                    ),
                  ),
                if (remainingInMonth != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '${l10n.remainingAmount} ($billingMonth): ${l10n.currencyFormat(_formatAmount(remainingInMonth))}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                TextField(
                  controller: amountController,
                  enabled: !isSubmitting,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.amount,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${l10n.paymentDate}: $selectedDate'),
                  trailing: const Icon(Icons.calendar_today, size: 20),
                  onTap: isSubmitting
                      ? null
                      : () async {
                          final parsed = DateTime.tryParse(selectedDate) ?? DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: parsed,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate =
                                  '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                              errorMessage = null;
                            });
                          }
                        },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(dlgCtx),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (isSubmitting) return;
                        final newAmount = double.tryParse(amountController.text.trim());
                        if (newAmount == null || newAmount <= 0) {
                          setDialogState(() => errorMessage = l10n.invalidAmount);
                          return;
                        }
                        if (remainingInMonth != null &&
                            newAmount > remainingInMonth + 1e-6) {
                          setDialogState(() {
                            errorMessage = remainingInMonth <= 0
                                ? l10n.noRemainingFeeDue
                                : l10n.overpaymentNotAllowed(
                                    l10n.currencyFormat(_formatAmount(remainingInMonth)),
                                  );
                          });
                          return;
                        }

                        setDialogState(() {
                          isSubmitting = true;
                          errorMessage = null;
                        });

                        final updated = FeePayment(
                          id: payment.id?.toString() ?? '',
                          studentId: record.studentId,
                          classId: record.classId,
                          amount: newAmount,
                          date: selectedDate,
                          createdAt: DateTime.now(),
                          recordedBy: authProvider.currentUser?.uid ?? 'admin',
                          institutionId: authProvider.currentInstitutionId ?? '',
                        );
                        final success = await provider.updatePayment(updated);
                        if (!dlgCtx.mounted) return;
                        if (success) {
                          Navigator.pop(dlgCtx);
                        } else {
                          setDialogState(() {
                            isSubmitting = false;
                            errorMessage = _localizeFeeError(l10n, provider.errorMessage);
                          });
                        }
                      },
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: valueColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showManageClassFeeStructuresSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);

    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();
    if (activeClasses.isEmpty) return;

    String selectedClassId = (adminFeeProvider.selectedClassId != null &&
            activeClasses.any((c) => c.id == adminFeeProvider.selectedClassId))
        ? adminFeeProvider.selectedClassId!
        : activeClasses.first.id;

    adminFeeProvider.fetchFeeCategories();
    adminFeeProvider.fetchFeeStructures(classId: selectedClassId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return StatefulBuilder(
              builder: (_, setSheetState) {
                return Consumer<AdminFeeProvider>(
                  builder: (_, provider, __) {
                    final activeCategories = provider.feeCategories
                        .where((c) => c.isActive)
                        .toList();
                    final selectedClass = activeClasses.firstWhere(
                      (c) => c.id == selectedClassId,
                      orElse: () => activeClasses.first,
                    );

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.manageClassFeeStructures,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: selectedClassId,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.selectClass,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                                items: activeClasses.map((cls) {
                                  return DropdownMenuItem<String>(
                                    value: cls.id,
                                    child: Text(
                                      _getLocalizedClassName(context, cls),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null && val != selectedClassId) {
                                    setSheetState(() {
                                      selectedClassId = val;
                                    });
                                    provider.fetchFeeStructures(classId: val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Expanded(
                          child: activeCategories.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      l10n.noFeeCategoriesFound,
                                      style: const TextStyle(color: Colors.grey),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  controller: scrollController,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: activeCategories.length,
                                  itemBuilder: (_, index) {
                                    final cat = activeCategories[index];
                                    final existing = provider
                                        .getStructureForClassAndCategory(
                                      selectedClassId,
                                      cat.id,
                                    );
                                    final amountLabel = existing != null
                                        ? l10n.currencyFormat(
                                            _formatAmount(existing.amount),
                                          )
                                        : l10n.feeNotSet;

                                    return Card(
                                      elevation: 1,
                                      margin: const EdgeInsets.only(bottom: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        title: Text(
                                          _getLocalizedCategoryName(
                                            context,
                                            cat,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: (existing == null ||
                                                    existing.isActive)
                                                ? null
                                                : Colors.grey,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${cat.isRecurring ? l10n.recurringMonthly : l10n.oneTimeFee} • $amountLabel',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (existing != null)
                                              Switch(
                                                value: existing.isActive,
                                                onChanged: (val) async {
                                                  final ok = await provider
                                                      .toggleFeeStructureActive(
                                                    existing.id,
                                                    val,
                                                  );
                                                  if (ok && context.mounted) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          l10n.feeStructureUpdatedSuccess,
                                                        ),
                                                        backgroundColor:
                                                            AppTheme
                                                                .primaryColor,
                                                      ),
                                                    );
                                                  }
                                                },
                                              ),
                                            IconButton(
                                              icon: Icon(
                                                existing != null
                                                    ? Icons.edit
                                                    : Icons.add_circle_outline,
                                                size: 20,
                                                color: AppTheme.primaryColor,
                                              ),
                                              tooltip: existing != null
                                                  ? l10n.editFee
                                                  : l10n.setFee,
                                              onPressed: () =>
                                                  _showClassFeeStructureDialog(
                                                context,
                                                selectedClass,
                                                cat,
                                                existingStructure: existing,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  void _showClassFeeStructureDialog(
    BuildContext context,
    MadrasaClass cls,
    FeeCategory category, {
    FeeStructure? existingStructure,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);
    final amountController = TextEditingController(
      text: existingStructure != null
          ? _formatAmount(existingStructure.amount)
          : '',
    );
    bool isActive = existingStructure?.isActive ?? true;
    bool isSubmitting = false;
    String? errorMessage;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                existingStructure != null ? l10n.editFee : l10n.setFee,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      Text(
                        '${_getLocalizedClassName(context, cls)} • ${_getLocalizedCategoryName(context, category)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: amountController,
                        enabled: !isSubmitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.amount,
                          prefixIcon: const Icon(Icons.payments_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return l10n.amountRequired;
                          }
                          final parsed = double.tryParse(val.trim());
                          if (parsed == null || parsed < 0) {
                            return l10n.amountRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.active,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: isActive,
                        onChanged: isSubmitting
                            ? null
                            : (val) => setDialogState(() => isActive = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (isSubmitting) return;
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          final parsedAmount =
                              double.parse(amountController.text.trim());
                          final now = DateTime.now();
                          final structure = FeeStructure(
                            id: existingStructure?.id ??
                                FeeStructure.buildId(
                                  classId: cls.id,
                                  categoryId: category.id,
                                ),
                            institutionId: existingStructure?.institutionId,
                            classId: cls.id,
                            categoryId: category.id,
                            amount: parsedAmount,
                            isActive: isActive,
                            createdAt: existingStructure?.createdAt ?? now,
                            updatedAt: now,
                          );

                          final success = await adminFeeProvider.saveFeeStructure(
                            structure,
                            isUpdate: existingStructure != null,
                          );

                          if (!dialogContext.mounted) return;
                          if (success) {
                            Navigator.pop(dialogContext);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.feeStructureSavedSuccess),
                                  backgroundColor: AppTheme.primaryColor,
                                ),
                              );
                            }
                          } else {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage = adminFeeProvider.errorMessage ??
                                  l10n.amountRequired;
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showManageFeeCategoriesSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);
    adminFeeProvider.fetchFeeCategories();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Consumer<AdminFeeProvider>(
              builder: (_, provider, __) {
                final categories = provider.feeCategories;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.manageFeeCategories,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(l10n.addFeeCategory),
                            onPressed: () => _showFeeCategoryDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: categories.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  l10n.noFeeCategoriesFound,
                                  style: const TextStyle(color: Colors.grey),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: categories.length,
                              itemBuilder: (_, index) {
                                final cat = categories[index];
                                return Card(
                                  elevation: 1,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    title: Text(
                                      _getLocalizedCategoryName(context, cat),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color:
                                            cat.isActive ? null : Colors.grey,
                                      ),
                                    ),
                                    subtitle: Text(
                                      cat.isRecurring
                                          ? l10n.recurringMonthly
                                          : l10n.oneTimeFee,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Switch(
                                          value: cat.isActive,
                                          onChanged: (val) async {
                                            final ok = await provider
                                                .toggleFeeCategoryActive(
                                              cat.id,
                                              val,
                                            );
                                            if (ok && context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    l10n.categoryUpdatedSuccess,
                                                  ),
                                                  backgroundColor:
                                                      AppTheme.primaryColor,
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit, size: 18),
                                          tooltip: l10n.editFeeCategory,
                                          onPressed: () =>
                                              _showFeeCategoryDialog(
                                            context,
                                            existingCategory: cat,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _showFeeCategoryDialog(
    BuildContext context, {
    FeeCategory? existingCategory,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);

    final nameEnController =
        TextEditingController(text: existingCategory?.nameEn ?? '');
    final nameUrController =
        TextEditingController(text: existingCategory?.nameUr ?? '');
    final nameArController =
        TextEditingController(text: existingCategory?.nameAr ?? '');

    bool isRecurring = existingCategory?.isRecurring ?? true;
    bool isActive = existingCategory?.isActive ?? true;
    bool isSubmitting = false;
    String? errorMessage;
    String? selectedSuggestion;
    final formKey = GlobalKey<FormState>();

    final suggestions = <({
      String key,
      String en,
      String ur,
      String ar,
      bool recurring,
    })>[
      (
        key: 'monthly',
        en: 'Monthly Tuition',
        ur: 'ماہانہ فیس',
        ar: 'الرسوم الشهرية',
        recurring: true,
      ),
      (
        key: 'admission',
        en: 'Admission',
        ur: 'داخلہ فیس',
        ar: 'رسوم التسجيل',
        recurring: false,
      ),
      (
        key: 'books',
        en: 'Books',
        ur: 'کتابیں',
        ar: 'الكتب',
        recurring: false,
      ),
      (
        key: 'uniform',
        en: 'Uniform',
        ur: 'یونیفارم',
        ar: 'الزي المدرسي',
        recurring: false,
      ),
      (
        key: 'exam',
        en: 'Exam Fee',
        ur: 'امتحانی فیس',
        ar: 'رسوم الامتحان',
        recurring: false,
      ),
    ];

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                existingCategory != null
                    ? l10n.editFeeCategory
                    : l10n.addFeeCategory,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      if (existingCategory == null) ...[
                        Text(
                          l10n.categorySuggestions,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ...suggestions.map((s) {
                              return ChoiceChip(
                                label: Text(s.en),
                                selected: selectedSuggestion == s.key,
                                onSelected: isSubmitting
                                    ? null
                                    : (_) {
                                        setDialogState(() {
                                          selectedSuggestion = s.key;
                                          nameEnController.text = s.en;
                                          nameUrController.text = s.ur;
                                          nameArController.text = s.ar;
                                          isRecurring = s.recurring;
                                        });
                                      },
                              );
                            }),
                            ChoiceChip(
                              label: Text(l10n.customCategory),
                              selected: selectedSuggestion == 'custom',
                              onSelected: isSubmitting
                                  ? null
                                  : (_) {
                                      setDialogState(() {
                                        selectedSuggestion = 'custom';
                                        nameEnController.clear();
                                        nameUrController.clear();
                                        nameArController.clear();
                                      });
                                    },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: nameEnController,
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.categoryNameEn,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return l10n.categoryNameRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: nameUrController,
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.categoryNameUr,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: nameArController,
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.categoryNameAr,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.recurringMonthly,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: isRecurring,
                        onChanged: isSubmitting
                            ? null
                            : (val) => setDialogState(() => isRecurring = val),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.active,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: isActive,
                        onChanged: isSubmitting
                            ? null
                            : (val) => setDialogState(() => isActive = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (isSubmitting) return;
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          final category = FeeCategory(
                            id: existingCategory?.id ?? '',
                            nameEn: nameEnController.text.trim(),
                            nameUr: nameUrController.text.trim(),
                            nameAr: nameArController.text.trim(),
                            isRecurring: isRecurring,
                            isActive: isActive,
                            institutionId: existingCategory?.institutionId,
                            createdAt:
                                existingCategory?.createdAt ?? DateTime.now(),
                          );

                          final success = await adminFeeProvider.saveFeeCategory(
                            category,
                            isUpdate: existingCategory != null,
                          );

                          if (!dialogContext.mounted) return;
                          if (success) {
                            Navigator.pop(dialogContext);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.categorySavedSuccess),
                                  backgroundColor: AppTheme.primaryColor,
                                ),
                              );
                            }
                          } else {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage = adminFeeProvider.errorMessage ??
                                  l10n.categoryNameRequired;
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getLocalizedCategoryName(
    BuildContext context,
    FeeCategory category,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    switch (languageCode) {
      case 'ur':
        return category.nameUr.trim().isNotEmpty
            ? category.nameUr
            : category.nameEn;
      case 'ar':
        return category.nameAr.trim().isNotEmpty
            ? category.nameAr
            : category.nameEn;
      case 'en':
      default:
        return category.nameEn.trim().isNotEmpty
            ? category.nameEn
            : (category.nameUr.trim().isNotEmpty
                ? category.nameUr
                : category.nameAr);
    }
  }

  void _showStudentOverrideDialog(
    BuildContext context,
    StudentFeeRecord record, {
    StudentFeeOverride? existingOverride,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final adminFeeProvider =
        Provider.of<AdminFeeProvider>(context, listen: false);
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);

    final activeCategories = adminFeeProvider.feeCategories
        .where((c) =>
            c.isActive ||
            (existingOverride != null && c.id == existingOverride.categoryId))
        .toList();
    if (activeCategories.isEmpty) return;

    String selectedCategoryId = existingOverride?.categoryId ??
        activeCategories.first.id;
    bool isFullExemption = existingOverride?.customAmount == 0.0;
    bool isActive = existingOverride?.isActive ?? true;

    final customController = TextEditingController(
      text: (existingOverride?.customAmount != null &&
              existingOverride!.customAmount! > 0)
          ? _formatAmount(existingOverride.customAmount!)
          : '',
    );
    final discountController = TextEditingController(
      text: (existingOverride != null && existingOverride.discountAmount > 0)
          ? _formatAmount(existingOverride.discountAmount)
          : '',
    );

    final cls = classProvider.classes.firstWhere(
      (c) => c.id == record.classId,
      orElse: () => classProvider.classes.first,
    );
    final double? baseFee = record.customMonthlyFee ?? cls.monthlyFee;

    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final parsedCustom = isFullExemption
                ? 0.0
                : (customController.text.trim().isNotEmpty
                    ? double.tryParse(customController.text.trim())
                    : null);
            final parsedDiscount = isFullExemption
                ? 0.0
                : (discountController.text.trim().isNotEmpty
                    ? (double.tryParse(discountController.text.trim()) ?? 0.0)
                    : 0.0);

            final previewOverride = StudentFeeOverride(
              id: existingOverride?.id ?? '',
              studentId: record.studentId,
              categoryId: selectedCategoryId,
              customAmount: parsedCustom,
              discountAmount: parsedDiscount,
              isActive: isActive,
              createdAt: existingOverride?.createdAt ?? DateTime.now(),
              updatedAt: DateTime.now(),
            );
            final effectivePreview = FeeCalculator.calculateEffectiveFee(
              baseClassFee: baseFee,
              override: previewOverride,
            );

            return AlertDialog(
              scrollable: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                existingOverride != null
                    ? l10n.editFeeOverride
                    : l10n.addFeeOverride,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      Text(
                        record.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategoryId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.selectFeeCategory,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: activeCategories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat.id,
                            child: Text(
                              _getLocalizedCategoryName(context, cat),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (existingOverride != null || isSubmitting)
                            ? null
                            : (val) {
                                if (val != null) {
                                  setDialogState(() {
                                    selectedCategoryId = val;
                                    errorMessage = null;
                                  });
                                }
                              },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.fullFeeExemption,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: isFullExemption,
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                setDialogState(() {
                                  isFullExemption = val;
                                  if (val) {
                                    customController.clear();
                                    discountController.clear();
                                  }
                                });
                              },
                      ),
                      if (!isFullExemption) ...[
                        TextFormField(
                          controller: customController,
                          enabled: !isSubmitting,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.customAmountOptional,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onChanged: (_) => setDialogState(() {}),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              final parsed = double.tryParse(val.trim());
                              if (parsed == null || parsed < 0) {
                                return l10n.invalidOverrideInput;
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: discountController,
                          enabled: !isSubmitting &&
                              customController.text.trim().isEmpty,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.discountAmount,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onChanged: (_) => setDialogState(() {}),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              final parsed = double.tryParse(val.trim());
                              if (parsed == null || parsed < 0) {
                                return l10n.invalidOverrideInput;
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.active,
                          style: const TextStyle(fontSize: 14),
                        ),
                        value: isActive,
                        onChanged: isSubmitting
                            ? null
                            : (val) => setDialogState(() => isActive = val),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _buildDetailRow(
                          l10n.totalFees,
                          effectivePreview != null
                              ? l10n.currencyFormat(
                                  _formatAmount(effectivePreview),
                                )
                              : l10n.feeNotSet,
                          valueColor: AppTheme.primaryColor,
                          isBold: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (isSubmitting) return;
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          final now = DateTime.now();
                          final override = StudentFeeOverride(
                            id: existingOverride?.id ??
                                StudentFeeOverride.buildId(
                                  studentId: record.studentId,
                                  categoryId: selectedCategoryId,
                                ),
                            studentId: record.studentId,
                            categoryId: selectedCategoryId,
                            customAmount: parsedCustom,
                            discountAmount: parsedDiscount,
                            isActive: isActive,
                            createdAt: existingOverride?.createdAt ?? now,
                            updatedAt: now,
                          );

                          final success =
                              await adminFeeProvider.saveStudentFeeOverride(
                            override,
                            isUpdate: existingOverride != null,
                          );

                          if (!dialogContext.mounted) return;
                          if (success) {
                            Navigator.pop(dialogContext);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.overrideSavedSuccess),
                                  backgroundColor: AppTheme.primaryColor,
                                ),
                              );
                            }
                          } else {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage = adminFeeProvider.errorMessage ??
                                  l10n.invalidOverrideInput;
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSetCustomFeeDialog(
    BuildContext context,
    StudentFeeRecord record,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final studentProvider =
        Provider.of<StudentProvider>(context, listen: false);
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);

    final student = studentProvider.students.firstWhere(
      (s) => s.id == record.studentId,
      orElse: () => Student(
        id: record.studentId,
        name: record.studentName,
        fatherName: record.fatherName,
        classId: record.classId,
        rollNumber: record.rollNumber,
        createdAt: DateTime.now(),
        customMonthlyFee: record.customMonthlyFee,
      ),
    );

    final cls = classProvider.classes.firstWhere(
      (c) => c.id == record.classId,
      orElse: () => classProvider.classes.first,
    );

    final feeController = TextEditingController(
      text: student.customMonthlyFee != null
          ? (student.customMonthlyFee! % 1 == 0
              ? student.customMonthlyFee!.toInt().toString()
              : student.customMonthlyFee!.toString())
          : '',
    );

    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final classFeeStr = cls.monthlyFee != null
                ? l10n.currencyFormat(cls.monthlyFee! % 1 == 0
                    ? cls.monthlyFee!.toInt().toString()
                    : cls.monthlyFee!.toStringAsFixed(0))
                : l10n.feeNotSet;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                student.customMonthlyFee != null
                    ? l10n.editCustomFee
                    : l10n.setCustomFee,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      Text(
                        record.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.rollNumberPrefix}${record.rollNumber} • ${record.fatherName}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.classDefaultFee(classFeeStr),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: feeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.customFee,
                          hintText: l10n.enterMonthlyFee,
                          prefixIcon: const Icon(Icons.payments_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val != null && val.trim().isNotEmpty) {
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) {
                              return l10n.invalidFeeAmount;
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (student.customMonthlyFee != null)
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            setDialogState(() {
                              isSubmitting = true;
                              errorMessage = null;
                            });

                            final updatedStudent = Student(
                              id: student.id,
                              name: student.name,
                              fatherName: student.fatherName,
                              classId: student.classId,
                              rollNumber: student.rollNumber,
                              phone: student.phone,
                              address: student.address,
                              isActive: student.isActive,
                              createdAt: student.createdAt,
                              authUid: student.authUid,
                              email: student.email,
                              accountStatus: student.accountStatus,
                              requestedByTeacherId:
                                  student.requestedByTeacherId,
                              customMonthlyFee: null,
                            );

                            final success = await studentProvider
                                .updateStudent(updatedStudent);

                            if (!context.mounted) return;

                            if (success) {
                              Navigator.pop(dialogContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.feeResetSuccess),
                                  backgroundColor: AppTheme.primaryColor,
                                ),
                              );
                              _selectClass(record.classId);
                            } else {
                              setDialogState(() {
                                isSubmitting = false;
                                errorMessage = studentProvider.error ??
                                    'Failed to reset fee';
                              });
                            }
                          },
                    child: Text(
                      l10n.resetToClassFee,
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ),
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          final text = feeController.text.trim();
                          final double? newFee =
                              text.isNotEmpty ? double.tryParse(text) : null;

                          final updatedStudent = Student(
                            id: student.id,
                            name: student.name,
                            fatherName: student.fatherName,
                            classId: student.classId,
                            rollNumber: student.rollNumber,
                            phone: student.phone,
                            address: student.address,
                            isActive: student.isActive,
                            createdAt: student.createdAt,
                            authUid: student.authUid,
                            email: student.email,
                            accountStatus: student.accountStatus,
                            requestedByTeacherId:
                                student.requestedByTeacherId,
                            customMonthlyFee: newFee,
                          );

                          final success = await studentProvider
                              .updateStudent(updatedStudent);

                          if (!context.mounted) return;

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.customFeeUpdatedSuccess),
                                backgroundColor: AppTheme.primaryColor,
                              ),
                            );
                            _selectClass(record.classId);
                          } else {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage = studentProvider.error ??
                                  'Failed to update custom fee';
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSetClassFeeDialog(
    BuildContext context,
    MadrasaClass selectedClass,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final classProvider =
        Provider.of<MadrasaClassProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();

    final feeController = TextEditingController(
      text: selectedClass.monthlyFee != null
          ? (selectedClass.monthlyFee! % 1 == 0
              ? selectedClass.monthlyFee!.toInt().toString()
              : selectedClass.monthlyFee!.toString())
          : '',
    );

    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                l10n.setMonthlyFee,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                                color: Colors.redAccent, fontSize: 13),
                          ),
                        ),
                      Text(
                        _getLocalizedClassName(context, selectedClass),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: feeController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.monthlyFee,
                          hintText: l10n.enterMonthlyFee,
                          prefixIcon: const Icon(Icons.payments_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val != null && val.trim().isNotEmpty) {
                            final parsed = double.tryParse(val.trim());
                            if (parsed == null || parsed < 0) {
                              return l10n.invalidFeeAmount;
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          final text = feeController.text.trim();
                          final double? newFee =
                              text.isNotEmpty ? double.tryParse(text) : null;

                          final updatedClass = MadrasaClass(
                            id: selectedClass.id,
                            nameEn: selectedClass.nameEn,
                            nameUr: selectedClass.nameUr,
                            nameAr: selectedClass.nameAr,
                            sortOrder: selectedClass.sortOrder,
                            isActive: selectedClass.isActive,
                            monthlyFee: newFee,
                            createdAt: selectedClass.createdAt,
                          );

                          final success =
                              await classProvider.updateClass(updatedClass);

                          if (!context.mounted) return;

                          if (success) {
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.classFeeUpdatedSuccess),
                                backgroundColor: AppTheme.primaryColor,
                              ),
                            );
                            await classProvider.fetchClasses();
                            _selectClass(selectedClass.id);
                          } else {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage =
                                  classProvider.error ?? 'Failed to update fee';
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRecordPaymentDialog(
    BuildContext context, {
    String? preselectedStudentId,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final adminFeeProvider = Provider.of<AdminFeeProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final targetClassId = adminFeeProvider.selectedClassId;
    if (targetClassId == null || targetClassId.isEmpty) return;

    final enrolledStudents = studentProvider.students
        .where((s) => s.classId == targetClassId && s.isActive)
        .toList();

    if (enrolledStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.noStudentsInClass),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String selectedStudentId = (preselectedStudentId != null &&
            enrolledStudents.any((s) => s.id == preselectedStudentId))
        ? preselectedStudentId
        : enrolledStudents.first.id;

    final activeStructureCategoryIds = adminFeeProvider
        .getStructuresForClass(targetClassId)
        .where((s) => s.isActive)
        .map((s) => s.categoryId)
        .toSet();
    final availableCategories = adminFeeProvider.feeCategories
        .where(
          (c) => c.isActive && activeStructureCategoryIds.contains(c.id),
        )
        .toList()
      ..sort((a, b) {
        if (a.isRecurring != b.isRecurring) {
          return a.isRecurring ? -1 : 1;
        }
        return a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase());
      });
    String? selectedCategoryId;
    if (availableCategories.isNotEmpty) {
      selectedCategoryId = availableCategories.first.id;
      for (final cat in availableCategories) {
        final lower = cat.nameEn.toLowerCase();
        if (cat.isRecurring &&
            (lower.contains('monthly') || lower.contains('tuition'))) {
          selectedCategoryId = cat.id;
          break;
        }
      }
    }

    final amountController = TextEditingController();
    final now = DateTime.now();
    DateTime selectedDate = (!adminFeeProvider.isAllTime &&
            (adminFeeProvider.selectedYear != now.year ||
                adminFeeProvider.selectedMonth != now.month))
        ? DateTime(adminFeeProvider.selectedYear, adminFeeProvider.selectedMonth, 1)
        : now;
    bool isSubmitting = false;
    String? errorMessage;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final dateStr =
                '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
            final billingMonth = FeeCalculator.extractBillingMonth(dateStr);
            FeeCategory? selectedCategory;
            if (selectedCategoryId != null) {
              for (final cat in availableCategories) {
                if (cat.id == selectedCategoryId) {
                  selectedCategory = cat;
                  break;
                }
              }
            }
            final double? displayedFee = selectedCategoryId != null
                ? adminFeeProvider.getStudentCategoryFee(
                    selectedStudentId,
                    selectedCategoryId!,
                  )
                : adminFeeProvider.getStudentMonthlyFee(selectedStudentId);
            final double displayedPaid = selectedCategoryId != null
                ? adminFeeProvider.getCategoryPaidAmount(
                    selectedStudentId,
                    selectedCategoryId!,
                    billingMonth: billingMonth,
                  )
                : adminFeeProvider.getMonthlyPaidAmount(
                    selectedStudentId,
                    billingMonth,
                  );
            final double? displayedRemaining = selectedCategoryId != null
                ? adminFeeProvider.getStudentCategoryRemaining(
                    selectedStudentId,
                    selectedCategoryId!,
                    billingMonth: billingMonth,
                  )
                : adminFeeProvider.getStudentMonthlyRemaining(
                    selectedStudentId,
                    billingMonth,
                  );
            final String summaryTitle = selectedCategory != null
                ? (selectedCategory.isRecurring
                    ? '${_getLocalizedCategoryName(context, selectedCategory)} ($billingMonth)'
                    : '${_getLocalizedCategoryName(context, selectedCategory)} (${l10n.oneTimeFee})')
                : '${l10n.monthlyFee} ($billingMonth)';

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: LayoutBuilder(
                builder: (layoutCtx, constraints) {
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 420,
                      maxHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                          child: Text(
                            l10n.recordPayment,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Flexible(
                          fit: FlexFit.loose,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Form(
                              key: formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                      if (errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.redAccent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),

                      // Student Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: selectedStudentId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.selectStudent,
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: enrolledStudents.map((student) {
                          return DropdownMenuItem<String>(
                            value: student.id,
                            child: Text(
                              '${student.name} (${l10n.rollNumberPrefix}${student.rollNumber})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                if (val != null) {
                                  setDialogState(() {
                                    selectedStudentId = val;
                                    errorMessage = null;
                                  });
                                }
                              },
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return l10n.pleaseSelectStudent;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      if (availableCategories.isNotEmpty) ...[
                        DropdownButtonFormField<String>(
                          key: const ValueKey('record_payment_category_dropdown'),
                          initialValue: selectedCategoryId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.selectFeeCategory,
                            prefixIcon: const Icon(Icons.category_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: availableCategories.map((cat) {
                            final typeLabel = cat.isRecurring
                                ? l10n.recurringMonthly
                                : l10n.oneTimeFee;
                            return DropdownMenuItem<String>(
                              value: cat.id,
                              child: Text(
                                '${_getLocalizedCategoryName(context, cat)} ($typeLabel)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: isSubmitting
                              ? null
                              : (val) {
                                  if (val != null) {
                                    setDialogState(() {
                                      selectedCategoryId = val;
                                      errorMessage = null;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Category / Monthly Fee Balance Summary
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              summaryTitle,
                              displayedFee != null
                                  ? l10n.currencyFormat(_formatAmount(displayedFee))
                                  : l10n.feeNotSet,
                            ),
                            _buildDetailRow(
                              l10n.paidAmount,
                              l10n.currencyFormat(_formatAmount(displayedPaid)),
                              valueColor: Colors.green,
                            ),
                            _buildDetailRow(
                              l10n.remainingAmount,
                              displayedRemaining != null
                                  ? l10n.currencyFormat(_formatAmount(displayedRemaining))
                                  : l10n.feeNotSet,
                              valueColor: (displayedRemaining != null && displayedRemaining > 0)
                                  ? Colors.redAccent
                                  : Colors.green,
                              isBold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Amount Field
                      TextFormField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          labelText: l10n.amount,
                          hintText: l10n.enterAmount,
                          prefixIcon: const Icon(Icons.payments_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return l10n.enterAmount;
                          }
                          final parsed = double.tryParse(val.trim());
                          if (parsed == null || parsed <= 0) {
                            return l10n.invalidAmount;
                          }
                          if (displayedRemaining != null &&
                              parsed > displayedRemaining + 1e-6) {
                            if (displayedRemaining <= 0) {
                              return l10n.noRemainingFeeDue;
                            }
                            return l10n.overpaymentNotAllowed(
                              l10n.currencyFormat(_formatAmount(displayedRemaining)),
                            );
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Date Picker Tile
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: isSubmitting
                            ? null
                            : () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: selectedDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                );
                                if (picked != null) {
                                  setDialogState(() {
                                    selectedDate = picked;
                                  });
                                }
                              },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.selectDate,
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            dateStr,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () => Navigator.pop(dialogContext),
                                child: Text(l10n.cancel),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: isSubmitting
                                    ? null
                                    : () async {
                                        if (isSubmitting) return;
                                        if (formKey.currentState!.validate()) {
                                          final parsedAmount = double.parse(
                                            amountController.text.trim(),
                                          );
                                          setDialogState(() {
                                            isSubmitting = true;
                                            errorMessage = null;
                                          });

                                          final newPayment = FeePayment(
                                            id: '',
                                            studentId: selectedStudentId,
                                            classId: targetClassId,
                                            amount: parsedAmount,
                                            date: dateStr,
                                            createdAt: DateTime.now(),
                                            recordedBy:
                                                authProvider.appUser?.uid ??
                                                    authProvider
                                                        .currentUser?.uid,
                                            categoryId: selectedCategoryId,
                                            billingMonth: billingMonth.isNotEmpty
                                                ? billingMonth
                                                : null,
                                          );

                                          final success =
                                              await adminFeeProvider
                                                  .recordPayment(newPayment);

                                          if (dialogContext.mounted) {
                                            if (success) {
                                              Navigator.pop(dialogContext);
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      l10n.paymentRecordedSuccess,
                                                    ),
                                                    backgroundColor:
                                                        AppTheme.primaryColor,
                                                  ),
                                                );
                                                _selectClass(targetClassId);
                                              }
                                            } else {
                                              setDialogState(() {
                                                isSubmitting = false;
                                                errorMessage =
                                                    _localizeFeeError(
                                                  l10n,
                                                  adminFeeProvider.errorMessage,
                                                  fallback:
                                                      l10n.paymentRecordFailed,
                                                );
                                              });
                                            }
                                          }
                                        }
                                      },
                                child: isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(l10n.save),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
