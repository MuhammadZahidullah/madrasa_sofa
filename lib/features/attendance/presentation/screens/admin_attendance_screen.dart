import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/services/smart_attendance_calculator.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/widgets/student_attendance_report_card.dart';
import 'package:madrasa_soffa/features/calendar/presentation/providers/calendar_provider.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

enum AttendanceFilterTab {
  all,
  present,
  absent,
  leave,
  unmarked,
}

typedef AttendanceReportsScreen = AdminAttendanceScreen;

class AdminAttendanceScreen extends StatefulWidget {
  final String? initialClassId;

  const AdminAttendanceScreen({
    super.key,
    this.initialClassId,
  });

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  AttendanceFilterTab _activeTab = AttendanceFilterTab.all;
  String _selectedSection = 'all';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  AuthProvider? _getAuthProvider(BuildContext context) {
    try {
      return Provider.of<AuthProvider>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  void _initializeScreen() {
    final authProvider = _getAuthProvider(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    final user = authProvider?.appUser;
    final isAdminOrSuper = (user?.isAdmin ?? false) || (user?.isSuperAdmin ?? false);
    final isTeacher = user?.isTeacher ?? false;
    final teacherId = user?.teacherId;

    if (!isAdminOrSuper && isTeacher && teacherId != null && teacherId.isNotEmpty) {
      attendanceProvider.initForTeacher(teacherId).then((_) {
        if (mounted) _loadClassesAndInit();
      });
    } else {
      _loadClassesAndInit();
    }
  }

  void _loadClassesAndInit() {
    final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
    final calendarProvider = Provider.of<CalendarProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);

    if (calendarProvider.calendar != null) {
      attendanceProvider.setCalendar(calendarProvider.calendar);
    } else {
      calendarProvider.loadCalendar().then((_) {
        if (mounted && calendarProvider.calendar != null) {
          attendanceProvider.setCalendar(calendarProvider.calendar);
        }
      });
    }

    // Fetch fresh classes from server
    classProvider.fetchClasses().then((_) {
      if (mounted) {
        _selectInitialClass();
      }
    });

    // If classes already exist in memory, select initial class right away for responsive UI
    if (classProvider.classes.isNotEmpty) {
      _selectInitialClass();
    }
  }

  List<MadrasaClass> _getAllowedClasses(
    AttendanceProvider attendanceProvider,
    List<MadrasaClass> activeClasses,
  ) {
    final authProvider = _getAuthProvider(context);
    final user = authProvider?.appUser;
    final isAdminOrSuper = (user?.isAdmin ?? false) || (user?.isSuperAdmin ?? false);
    if (isAdminOrSuper) {
      // Institution Admin must see ALL active classes belonging to their institution
      return activeClasses;
    }
    final isTeacher = user?.isTeacher ?? false;
    if (isTeacher) {
      // Teachers must see ONLY their assigned classes
      return activeClasses
          .where((c) => attendanceProvider.authorizedClassIds.contains(c.id))
          .toList();
    }
    return activeClasses;
  }

  void _selectInitialClass() {
    final classProvider = Provider.of<MadrasaClassProvider>(context, listen: false);
    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);

    final activeClasses = classProvider.classes.where((c) => c.isActive).toList();
    final allowedClasses = _getAllowedClasses(attendanceProvider, activeClasses);
    if (allowedClasses.isEmpty) return;

    String targetClassId = widget.initialClassId ?? allowedClasses.first.id;

    // Verify target class exists in allowed list
    if (!allowedClasses.any((c) => c.id == targetClassId)) {
      targetClassId = allowedClasses.first.id;
    }

    if (attendanceProvider.selectedClassId != targetClassId) {
      attendanceProvider.selectClass(targetClassId);
    }
    attendanceProvider.loadReportData(classId: targetClassId);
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

  String _formatDateLabel(BuildContext context, String dateKey) {
    final l10n = AppLocalizations.of(context)!;
    final todayKey = AttendanceProvider.getPakistanTodayDateKey();

    final pktNow = DateTime.now().toUtc().add(const Duration(hours: 5));
    final yesterday = pktNow.subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    if (dateKey == todayKey) {
      return '${l10n.today} ($dateKey)';
    } else if (dateKey == yesterdayKey) {
      return '${l10n.yesterday} ($dateKey)';
    }
    return dateKey;
  }

  String _formatMonthYear(BuildContext context, int year, int month) {
    final lang = Localizations.localeOf(context).languageCode;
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

    final monthIndex = (month - 1).clamp(0, 11);
    final monthName = switch (lang) {
      'ur' => urMonths[monthIndex],
      'ar' => arMonths[monthIndex],
      _ => enMonths[monthIndex],
    };
    return '$monthName $year';
  }

  String _getMonthAbbr(BuildContext context, int month) {
    final lang = Localizations.localeOf(context).languageCode;
    const enAbbr = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const urAbbr = ['جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر'];
    const arAbbr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    final idx = (month - 1).clamp(0, 11);
    switch (lang) {
      case 'ur':
        return urAbbr[idx];
      case 'ar':
        return arAbbr[idx];
      default:
        return enAbbr[idx];
    }
  }

  Future<void> _pickDate(BuildContext context, String currentDateKey) async {
    DateTime initialDate;
    try {
      initialDate = DateTime.parse(currentDateKey);
    } catch (_) {
      initialDate = DateTime.now();
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Theme.of(context).cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && context.mounted) {
      final newDateKey =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      final attendanceProvider =
          Provider.of<AttendanceProvider>(context, listen: false);
      attendanceProvider.changeDate(newDateKey);
      attendanceProvider.loadReportData(dateKey: newDateKey);
    }
  }

  void _stepDate(int daysDelta) {
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);
    try {
      final current = DateTime.parse(attendanceProvider.currentDateKey);
      final newDate = current.add(Duration(days: daysDelta));
      final newDateKey =
          '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}';
      attendanceProvider.changeDate(newDateKey);
      attendanceProvider.loadReportData(dateKey: newDateKey);
    } catch (_) {}
  }

  void _stepMonth(int delta) {
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);
    int newMonth = attendanceProvider.reportMonth + delta;
    int newYear = attendanceProvider.reportYear;
    if (newMonth > 12) {
      newMonth = 1;
      newYear++;
    } else if (newMonth < 1) {
      newMonth = 12;
      newYear--;
    }
    attendanceProvider.setReportMonth(newYear, newMonth);
  }

  void _stepYear(int delta) {
    final attendanceProvider =
        Provider.of<AttendanceProvider>(context, listen: false);
    attendanceProvider.setReportYear(attendanceProvider.reportYear + delta);
  }

  Future<void> _showMonthPicker(
    BuildContext context,
    AttendanceProvider attendanceProvider,
  ) async {
    int tempYear = attendanceProvider.reportYear;
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setDialogState(() {
                        tempYear--;
                      });
                    },
                  ),
                  Text(
                    '$tempYear',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setDialogState(() {
                        tempYear++;
                      });
                    },
                  ),
                ],
              ),
              content: SizedBox(
                width: 300,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    final monthNum = index + 1;
                    final isCurrent = tempYear == attendanceProvider.reportYear &&
                        monthNum == attendanceProvider.reportMonth;
                    final monthLabel = _getMonthAbbr(context, monthNum);

                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        attendanceProvider.setReportMonth(tempYear, monthNum);
                        Navigator.of(dialogCtx).pop();
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? AppTheme.primaryColor
                              : (isDark ? Colors.grey[800] : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          monthLabel,
                          style: TextStyle(
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent
                                ? Colors.white
                                : (isDark ? Colors.white : Colors.black87),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text(l10n.cancel),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.attendanceReports,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: l10n.today,
            icon: const Icon(Icons.today),
            onPressed: () {
              final todayKey = AttendanceProvider.getPakistanTodayDateKey();
              final provider = Provider.of<AttendanceProvider>(context, listen: false);
              provider.changeDate(todayKey);
              if (provider.reportTimeframe != AttendanceReportTimeframe.daily) {
                provider.setReportTimeframe(AttendanceReportTimeframe.daily);
              } else {
                provider.loadReportData(dateKey: todayKey);
              }
            },
          ),
        ],
      ),
      body: Consumer3<MadrasaClassProvider, AttendanceProvider, CalendarProvider>(
        builder: (context, classProvider, attendanceProvider, calendarProvider, _) {
          final authProvider = _getAuthProvider(context);
          final isTeacher = authProvider?.appUser?.isTeacher ?? false;
          final bool isInitialLoading = classProvider.isLoading && classProvider.classes.isEmpty;
          if (isInitialLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeClasses = classProvider.classes.where((c) => c.isActive).toList();
          final allowedClasses = _getAllowedClasses(attendanceProvider, activeClasses);

          if (allowedClasses.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.class_outlined,
                      size: 64,
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isTeacher ? l10n.noClassesAssignedToYou : l10n.noClassesFound,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final selectedClassId = attendanceProvider.selectedClassId ?? allowedClasses.first.id;
          final holidayBanner = _buildHolidayOrOffDayBanner(
            context,
            attendanceProvider: attendanceProvider,
            calendarProvider: calendarProvider,
            isDark: isDark,
          );

          return RefreshIndicator(
            color: AppTheme.primaryColor,
            onRefresh: () async {
              await classProvider.fetchClasses();
              if (calendarProvider.calendar == null) {
                await calendarProvider.loadCalendar();
              }
              if (attendanceProvider.selectedClassId != null) {
                await attendanceProvider.loadReportData(
                  classId: attendanceProvider.selectedClassId!,
                );
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSelectorsCard(
                    context,
                    attendanceProvider: attendanceProvider,
                    allowedClasses: allowedClasses,
                    selectedClassId: selectedClassId,
                    currentDateKey: attendanceProvider.currentDateKey,
                    isDark: isDark,
                  ),
                  if (holidayBanner != null) ...[
                    const SizedBox(height: 14),
                    holidayBanner,
                  ],
                  const SizedBox(height: 16),
                  if (attendanceProvider.isLoading || attendanceProvider.isLoadingReport)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (attendanceProvider.error != null && !attendanceProvider.hasLoaded)
                    _buildErrorCard(context, attendanceProvider)
                  else ...[
                    _buildSummaryMetricsGrid(
                      context,
                      attendanceProvider: attendanceProvider,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildSearchAndSortBar(
                      context,
                      attendanceProvider: attendanceProvider,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    if (attendanceProvider.reportTimeframe == AttendanceReportTimeframe.daily) ...[
                      _buildTabFilterBar(
                        context,
                        attendanceProvider: attendanceProvider,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildStudentsList(
                      context,
                      attendanceProvider: attendanceProvider,
                      isDark: isDark,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget? _buildHolidayOrOffDayBanner(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required CalendarProvider calendarProvider,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final calendar = calendarProvider.calendar ?? attendanceProvider.calendar;

    if (attendanceProvider.reportTimeframe == AttendanceReportTimeframe.daily) {
      final date = DateTime.tryParse(attendanceProvider.currentDateKey);
      if (date == null) return null;

      final normalizedDate = DateTime(date.year, date.month, date.day);
      final today = SmartAttendanceCalculator.getPakistanTodayDate();
      if (normalizedDate.isAfter(today)) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.deepOrange.withValues(alpha: isDark ? 0.15 : 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.deepOrange.withValues(alpha: isDark ? 0.45 : 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.update_rounded, color: Colors.deepOrange, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.futureDateAttendanceBlocked,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? Colors.orange[300] : Colors.deepOrange[900],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      if (calendar == null) return null;

      final holiday = calendar.getHolidayForDate(date);
      final isOffDay = calendar.isWeeklyOffDay(date);

      if (holiday != null) {
        final isSingleDay = holiday.startDate.year == holiday.endDate.year &&
            holiday.startDate.month == holiday.endDate.month &&
            holiday.startDate.day == holiday.endDate.day;
        final dateRangeStr = isSingleDay
            ? holiday.startDate.toIso8601String().split('T')[0]
            : '${holiday.startDate.toIso8601String().split('T')[0]} - ${holiday.endDate.toIso8601String().split('T')[0]}';

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: isDark ? 0.15 : 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.amber.withValues(alpha: isDark ? 0.45 : 0.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.beach_access_rounded, color: Colors.amber, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.holidayNotice(holiday.title),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.amber[300] : Colors.amber[900],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateRangeStr,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.amber[200] : Colors.amber[800],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      if (isOffDay) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.blue.withValues(alpha: isDark ? 0.45 : 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.weekend_outlined, color: Colors.blue, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.nonWorkingDay,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.blue[300] : Colors.blue[900],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.weeklyOffDayNotice,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.blue[200] : Colors.blue[800],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    } else {
      if (attendanceProvider.reportTotalWorkingDays == 0) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.grey, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.noWorkingDaysInRange,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }
    return null;
  }

  Widget _buildSelectorsCard(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required List<MadrasaClass> allowedClasses,
    required String selectedClassId,
    required String currentDateKey,
    required bool isDark,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 600;

    return Card(
      elevation: isDark ? 2 : 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeframe Selector Tabs (Daily, Monthly, Yearly)
            _buildTimeframeSelector(context, attendanceProvider, isDark),
            const SizedBox(height: 14),
            if (isCompact) ...[
              _buildClassDropdown(context, allowedClasses, selectedClassId),
              const SizedBox(height: 12),
              _buildSectionDropdown(context),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildClassDropdown(context, allowedClasses, selectedClassId),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _buildSectionDropdown(context),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            // Timeframe Navigation Row
            _buildTimeframeNavigationRow(context, attendanceProvider, currentDateKey),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeframeSelector(
    BuildContext context,
    AttendanceProvider attendanceProvider,
    bool isDark,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final current = attendanceProvider.reportTimeframe;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTimeframeButton(
            context,
            label: l10n.daily,
            isSelected: current == AttendanceReportTimeframe.daily,
            onTap: () => attendanceProvider.setReportTimeframe(AttendanceReportTimeframe.daily),
          ),
          _buildTimeframeButton(
            context,
            label: l10n.monthly,
            isSelected: current == AttendanceReportTimeframe.monthly,
            onTap: () => attendanceProvider.setReportTimeframe(AttendanceReportTimeframe.monthly),
          ),
          _buildTimeframeButton(
            context,
            label: l10n.yearly,
            isSelected: current == AttendanceReportTimeframe.yearly,
            onTap: () => attendanceProvider.setReportTimeframe(AttendanceReportTimeframe.yearly),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeButton(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeframeNavigationRow(
    BuildContext context,
    AttendanceProvider attendanceProvider,
    String currentDateKey,
  ) {
    switch (attendanceProvider.reportTimeframe) {
      case AttendanceReportTimeframe.daily:
        return _buildDateSelectorRow(context, currentDateKey);
      case AttendanceReportTimeframe.monthly:
        return _buildMonthSelectorRow(context, attendanceProvider);
      case AttendanceReportTimeframe.yearly:
        return _buildYearSelectorRow(context, attendanceProvider);
    }
  }

  Widget _buildClassDropdown(
    BuildContext context,
    List<MadrasaClass> allowedClasses,
    String selectedClassId,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<String>(
      initialValue: allowedClasses.any((c) => c.id == selectedClassId)
          ? selectedClassId
          : allowedClasses.first.id,
      decoration: InputDecoration(
        labelText: l10n.selectClass,
        prefixIcon: const Icon(Icons.school, color: AppTheme.primaryColor),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      isExpanded: true,
      items: allowedClasses.map((cls) {
        return DropdownMenuItem<String>(
          value: cls.id,
          child: Text(
            _getLocalizedClassName(context, cls),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (newClassId) {
        if (newClassId != null) {
          final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
          attendanceProvider.loadReportData(classId: newClassId);
        }
      },
    );
  }

  Widget _buildSectionDropdown(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<String>(
      initialValue: _selectedSection,
      decoration: InputDecoration(
        labelText: l10n.selectSection,
        prefixIcon: const Icon(Icons.group, color: AppTheme.primaryColor),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      isExpanded: true,
      items: [
        DropdownMenuItem(
          value: 'all',
          child: Text(l10n.allSections, overflow: TextOverflow.ellipsis),
        ),
        DropdownMenuItem(
          value: 'section_a',
          child: Text(l10n.sectionA, overflow: TextOverflow.ellipsis),
        ),
      ],
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedSection = val;
          });
        }
      },
    );
  }

  Widget _buildDateSelectorRow(BuildContext context, String currentDateKey) {
    final l10n = AppLocalizations.of(context)!;
    final formattedDate = _formatDateLabel(context, currentDateKey);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousDay,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _stepDate(-1),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _pickDate(context, currentDateKey),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_month, size: 20, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        formattedDate,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.nextDay,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _stepDate(1),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelectorRow(BuildContext context, AttendanceProvider attendanceProvider) {
    final l10n = AppLocalizations.of(context)!;
    final formattedMonth = _formatMonthYear(
      context,
      attendanceProvider.reportYear,
      attendanceProvider.reportMonth,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousMonth,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _stepMonth(-1),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showMonthPicker(context, attendanceProvider),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_month, size: 20, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        formattedMonth,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.nextMonth,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _stepMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildYearSelectorRow(BuildContext context, AttendanceProvider attendanceProvider) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousYear,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _stepYear(-1),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today, size: 20, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    '${attendanceProvider.reportYear}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.nextYear,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _stepYear(1),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetricsGrid(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final isDaily = attendanceProvider.reportTimeframe == AttendanceReportTimeframe.daily;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth > 900 ? 4 : (screenWidth > 500 ? 2 : 2);
    final childAspectRatio = screenWidth > 900
        ? 1.8
        : (screenWidth > 500 ? 1.7 : 1.45);

    if (isDaily) {
      final total = attendanceProvider.totalStudentsCount;
      final present = attendanceProvider.presentCount;
      final absent = attendanceProvider.absentCount;
      final leave = attendanceProvider.leaveCount;
      final unmarked = attendanceProvider.unmarkedCount;
      final percentage = attendanceProvider.reportClassAttendancePercentage;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
            children: [
              _buildMetricCard(
                context,
                title: l10n.totalStudents,
                value: '$total',
                icon: Icons.people_outline,
                color: AppTheme.primaryColor,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.presentStudents,
                value: '$present',
                icon: Icons.check_circle_outline,
                color: Colors.green,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.absentStudents,
                value: '$absent',
                icon: Icons.cancel_outlined,
                color: Colors.redAccent,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.attendanceRate,
                value: percentage != null ? '${percentage.toStringAsFixed(1)}%' : l10n.notApplicable,
                icon: Icons.pie_chart_outline,
                color: Colors.blue,
                isDark: isDark,
              ),
            ],
          ),
          if (leave > 0 || unmarked > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (leave > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${l10n.leaveStudents}: $leave',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (leave > 0 && unmarked > 0) const SizedBox(width: 8),
                if (unmarked > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.pending_outlined, size: 16, color: Colors.orange),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${l10n.notMarked}: $unmarked',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          _buildRecordingCompletenessCard(
            context,
            completeness: attendanceProvider.reportClassRecordingCompleteness,
            isDark: isDark,
          ),
        ],
      );
    } else {
      // Monthly or Yearly timeframe summaries
      final workingDays = attendanceProvider.reportTotalWorkingDays;
      final present = attendanceProvider.reportTotalPresent;
      final absent = attendanceProvider.reportTotalAbsent;
      final leave = attendanceProvider.reportTotalLeave;
      final notMarked = attendanceProvider.reportTotalNotMarked;
      final percentage = attendanceProvider.reportClassAttendancePercentage;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: childAspectRatio,
            children: [
              _buildMetricCard(
                context,
                title: l10n.workingDays,
                value: '$workingDays',
                icon: Icons.event_available,
                color: AppTheme.primaryColor,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.totalPresent,
                value: '$present',
                icon: Icons.check_circle_outline,
                color: Colors.green,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.totalAbsent,
                value: '$absent',
                icon: Icons.cancel_outlined,
                color: Colors.redAccent,
                isDark: isDark,
              ),
              _buildMetricCard(
                context,
                title: l10n.attendanceRate,
                value: percentage != null ? '${percentage.toStringAsFixed(1)}%' : l10n.notApplicable,
                icon: Icons.pie_chart_outline,
                color: Colors.blue,
                isDark: isDark,
              ),
            ],
          ),
          if (leave > 0 || notMarked > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (leave > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${l10n.totalLeave}: $leave',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (leave > 0 && notMarked > 0) const SizedBox(width: 8),
                if (notMarked > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.pending_outlined, size: 16, color: Colors.orange),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${l10n.notMarked}: $notMarked',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          _buildRecordingCompletenessCard(
            context,
            completeness: attendanceProvider.reportClassRecordingCompleteness,
            isDark: isDark,
          ),
        ],
      );
    }
  }

  Widget _buildRecordingCompletenessCard(
    BuildContext context, {
    required double? completeness,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final valueText = completeness != null
        ? '${completeness.toStringAsFixed(1)}%'
        : l10n.notApplicable;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.1 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.fact_check_outlined, color: Colors.teal, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recordingCompleteness,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.recordingCompletenessSubtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
            ),
            child: Text(
              valueText,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Card(
      elevation: isDark ? 2 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndSortBar(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        // Search Input
        Expanded(
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchStudentPrompt,
              hintStyle: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        attendanceProvider.setReportSearchQuery('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
            onChanged: (val) {
              attendanceProvider.setReportSearchQuery(val);
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 8),
        // Sort Toggle Button
        Tooltip(
          message: attendanceProvider.reportSortAscending
              ? l10n.sortLowestFirst
              : l10n.sortHighestFirst,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              attendanceProvider.toggleReportSortOrder();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    attendanceProvider.reportSortAscending
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    size: 18,
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.percent, size: 16, color: AppTheme.primaryColor),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabFilterBar(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;

    final allCount = attendanceProvider.totalStudentsCount;
    final presentCount = attendanceProvider.presentCount;
    final absentCount = attendanceProvider.absentCount;
    final leaveCount = attendanceProvider.leaveCount;
    final unmarkedCount = attendanceProvider.unmarkedCount;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            label: '${l10n.all} ($allCount)',
            tab: AttendanceFilterTab.all,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '${l10n.present} ($presentCount)',
            tab: AttendanceFilterTab.present,
            color: Colors.green,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '${l10n.absent} ($absentCount)',
            tab: AttendanceFilterTab.absent,
            color: Colors.redAccent,
          ),
          if (leaveCount > 0) ...[
            const SizedBox(width: 8),
            _buildFilterChip(
              label: '${l10n.leave} ($leaveCount)',
              tab: AttendanceFilterTab.leave,
              color: Colors.blue,
            ),
          ],
          if (unmarkedCount > 0) ...[
            const SizedBox(width: 8),
            _buildFilterChip(
              label: '${l10n.notMarked} ($unmarkedCount)',
              tab: AttendanceFilterTab.unmarked,
              color: Colors.orange,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required AttendanceFilterTab tab,
    required Color color,
  }) {
    final isSelected = _activeTab == tab;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _activeTab = tab;
        });
      },
      selectedColor: color.withValues(alpha: 0.18),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? color : null,
      ),
      side: BorderSide(
        color: isSelected ? color : Colors.grey.withValues(alpha: 0.3),
        width: isSelected ? 1.5 : 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildStudentsList(
    BuildContext context, {
    required AttendanceProvider attendanceProvider,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final isDaily = attendanceProvider.reportTimeframe == AttendanceReportTimeframe.daily;

    if (isDaily) {
      // In Daily mode: apply tab filter + search query
      List<Student> filteredStudents = attendanceProvider.students;
      String emptyMessage = l10n.noStudentsInClass;

      switch (_activeTab) {
        case AttendanceFilterTab.present:
          filteredStudents = attendanceProvider.presentStudents;
          emptyMessage = l10n.noPresentStudents;
          break;
        case AttendanceFilterTab.absent:
          filteredStudents = attendanceProvider.absentStudents;
          emptyMessage = l10n.noAbsentStudents;
          break;
        case AttendanceFilterTab.leave:
          filteredStudents = attendanceProvider.leaveStudents;
          emptyMessage = l10n.noLeaveStudents;
          break;
        case AttendanceFilterTab.unmarked:
          filteredStudents = attendanceProvider.unmarkedStudents;
          emptyMessage = l10n.noUnmarkedStudents;
          break;
        case AttendanceFilterTab.all:
          filteredStudents = attendanceProvider.students;
          emptyMessage = l10n.noStudentsInClass;
          break;
      }

      if (_searchController.text.trim().isNotEmpty) {
        final q = _searchController.text.trim().toLowerCase();
        filteredStudents = filteredStudents.where((s) {
          return s.name.toLowerCase().contains(q) ||
              s.rollNumber.toLowerCase().contains(q) ||
              s.fatherName.toLowerCase().contains(q);
        }).toList();
        emptyMessage = l10n.noStudentsMatchingSearch;
      }

      // Sort by attendance status/percentage
      filteredStudents.sort((a, b) {
        final statusA = attendanceProvider.attendanceState[a.id];
        final statusB = attendanceProvider.attendanceState[b.id];
        final valA = statusA == AttendanceStatus.present ? 1.0 : (statusA == AttendanceStatus.leave ? 0.5 : 0.0);
        final valB = statusB == AttendanceStatus.present ? 1.0 : (statusB == AttendanceStatus.leave ? 0.5 : 0.0);

        int cmp = attendanceProvider.reportSortAscending
            ? valA.compareTo(valB)
            : valB.compareTo(valA);

        if (cmp == 0) {
          cmp = a.rollNumber.compareTo(b.rollNumber);
        }
        if (cmp == 0) {
          cmp = a.name.compareTo(b.name);
        }
        return cmp;
      });

      if (attendanceProvider.students.isEmpty) {
        return _buildEmptyState(context, l10n.noStudentsInClass, isDark);
      }

      if (filteredStudents.isEmpty) {
        return _buildEmptyState(context, emptyMessage, isDark);
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: filteredStudents.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final student = filteredStudents[index];
          final status = attendanceProvider.attendanceState[student.id];

          return _buildDailyStudentTile(
            context,
            student: student,
            status: status,
            isDark: isDark,
          );
        },
      );
    } else {
      // In Monthly or Yearly mode: use filteredAndSortedSummaries
      final summaries = attendanceProvider.filteredAndSortedSummaries;

      if (attendanceProvider.students.isEmpty) {
        return _buildEmptyState(context, l10n.noStudentsInClass, isDark);
      }

      if (summaries.isEmpty) {
        final emptyMsg = _searchController.text.trim().isNotEmpty
            ? l10n.noStudentsMatchingSearch
            : l10n.noAttendanceRecords;
        return _buildEmptyState(context, emptyMsg, isDark);
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: summaries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final summary = summaries[index];
          return _buildSummaryStudentTile(
            context,
            summary: summary,
            isDark: isDark,
          );
        },
      );
    }
  }

  Widget _buildEmptyState(BuildContext context, String message, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36.0),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.filter_list_off, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyStudentTile(
    BuildContext context, {
    required Student student,
    required AttendanceStatus? status,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context)!;

    Color badgeColor;
    String statusLabel;
    IconData statusIcon;
    double? circlePercentage;
    double? dailyPresenceCoverage;

    if (status == AttendanceStatus.present) {
      badgeColor = Colors.green;
      statusLabel = l10n.present;
      statusIcon = Icons.check_circle;
      circlePercentage = 100.0;
      dailyPresenceCoverage = 100.0;
    } else if (status == AttendanceStatus.absent) {
      badgeColor = Colors.redAccent;
      statusLabel = l10n.absent;
      statusIcon = Icons.cancel;
      circlePercentage = 0.0;
      dailyPresenceCoverage = 0.0;
    } else if (status == AttendanceStatus.leave) {
      badgeColor = Colors.blue;
      statusLabel = l10n.leave;
      statusIcon = Icons.info;
      circlePercentage = null;
      dailyPresenceCoverage = 0.0;
    } else {
      badgeColor = Colors.orange;
      statusLabel = l10n.notMarked;
      statusIcon = Icons.help_outline;
      circlePercentage = null;
      dailyPresenceCoverage = 0.0;
    }

    return StudentAttendanceReportCard(
      student: student,
      percentage: circlePercentage,
      presenceCoverage: dailyPresenceCoverage,
      presentCount: status == AttendanceStatus.present ? 1 : 0,
      absentCount: status == AttendanceStatus.absent ? 1 : 0,
      leaveCount: status == AttendanceStatus.leave ? 1 : 0,
      notMarkedCount: status == null ? 1 : 0,
      totalWorkingDays: 1,
      recordingCompleteness: status != null ? 100.0 : 0.0,
      dailyStatusLabel: statusLabel,
      dailyStatusColor: badgeColor,
      dailyStatusIcon: statusIcon,
    );
  }

  Widget _buildSummaryStudentTile(
    BuildContext context, {
    required StudentAttendanceSummary summary,
    required bool isDark,
  }) {
    return StudentAttendanceReportCard(
      student: summary.student,
      percentage: summary.attendancePercentage,
      presenceCoverage: summary.presenceCoverage,
      presentCount: summary.presentCount,
      absentCount: summary.absentCount,
      leaveCount: summary.leaveCount,
      notMarkedCount: summary.notMarkedCount,
      totalWorkingDays: summary.totalWorkingDays,
      recordingCompleteness: summary.recordingCompleteness,
    );
  }

  Widget _buildErrorCard(
    BuildContext context,
    AttendanceProvider provider,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      color: Colors.red.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              style: const TextStyle(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
              onPressed: () {
                if (provider.selectedClassId != null) {
                  provider.loadReportData(classId: provider.selectedClassId!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
