import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/academic_holiday.dart';
import '../providers/calendar_provider.dart';

class CalendarScreen extends StatefulWidget {
  final bool? isAdmin;

  const CalendarScreen({super.key, this.isAdmin});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  Set<int>? _localOffDays;
  bool _isSavingOffDays = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalendarProvider>().startListening();
    });
  }

  String _getDayName(BuildContext context, int weekday) {
    final l10n = AppLocalizations.of(context)!;
    switch (weekday) {
      case DateTime.monday:
        return l10n.monday;
      case DateTime.tuesday:
        return l10n.tuesday;
      case DateTime.wednesday:
        return l10n.wednesday;
      case DateTime.thursday:
        return l10n.thursday;
      case DateTime.friday:
        return l10n.friday;
      case DateTime.saturday:
        return l10n.saturday;
      case DateTime.sunday:
        return l10n.sunday;
      default:
        return '';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = context.watch<AuthProvider>();
    final isUserAdmin = widget.isAdmin ?? (authProvider.appUser?.role == 'admin');
    final calendarProvider = context.watch<CalendarProvider>();

    final serverOffDays = calendarProvider.weeklyOffDays.toSet();
    final effectiveOffDays = _localOffDays ?? serverOffDays;
    final hasOffDaysChanges = _localOffDays != null &&
        (_localOffDays!.length != serverOffDays.length ||
            !_localOffDays!.containsAll(serverOffDays));

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.academicCalendar),
      ),
      floatingActionButton: isUserAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAddEditHolidayDialog(context, null),
              icon: const Icon(Icons.add),
              label: Text(l10n.addHoliday),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            )
          : null,
      body: calendarProvider.isLoading && calendarProvider.calendar == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _localOffDays = null;
                });
                await calendarProvider.loadCalendar();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isUserAdmin) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.blueGrey.shade900 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark ? Colors.blueGrey.shade700 : Colors.blue.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.readOnlyCalendarNotice,
                                style: TextStyle(
                                  color: isDark ? Colors.blue.shade200 : Colors.blue.shade900,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (calendarProvider.error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.red.shade900.withValues(alpha: 0.3)
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark ? Colors.red.shade700 : Colors.red.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: isDark ? Colors.red.shade300 : Colors.red.shade700,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                calendarProvider.error!,
                                style: TextStyle(
                                  color: isDark ? Colors.red.shade200 : Colors.red.shade900,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: () => calendarProvider.loadCalendar(),
                              tooltip: l10n.refresh,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Section 1: Weekly Off-Days
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.event_busy,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.weeklyOffDays,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.weeklyOffDaysSubtitle,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (int day = 1; day <= 7; day++)
                                  FilterChip(
                                    label: Text(_getDayName(context, day)),
                                    selected: effectiveOffDays.contains(day),
                                    onSelected: isUserAdmin
                                        ? (selected) {
                                            final updated = Set<int>.from(effectiveOffDays);
                                            if (selected) {
                                              updated.add(day);
                                            } else {
                                              updated.remove(day);
                                            }
                                            setState(() {
                                              _localOffDays = updated;
                                            });
                                          }
                                        : null,
                                    selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                                    checkmarkColor: AppTheme.primaryColor,
                                  ),
                              ],
                            ),
                            if (isUserAdmin && hasOffDaysChanges) ...[
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: _isSavingOffDays
                                      ? null
                                      : () async {
                                          final scaffoldMessenger = ScaffoldMessenger.of(context);
                                          final savedSuccessMsg = l10n.calendarSavedSuccess;
                                          setState(() {
                                            _isSavingOffDays = true;
                                          });
                                          final success = await calendarProvider
                                              .saveWeeklyOffDays(effectiveOffDays.toList());
                                          if (mounted) {
                                            setState(() {
                                              _isSavingOffDays = false;
                                              if (success) {
                                                _localOffDays = null;
                                              }
                                            });
                                            scaffoldMessenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  success
                                                      ? savedSuccessMsg
                                                      : (calendarProvider.error ?? 'Error'),
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                  icon: _isSavingOffDays
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.check),
                                  label: Text(l10n.saveChanges),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section 2: Holidays & Vacations
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.holidaysAndVacations,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (calendarProvider.holidays.isNotEmpty)
                          Chip(
                            label: Text(
                              calendarProvider.holidays.length.toString(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (calendarProvider.holidays.isEmpty)
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.beach_access_outlined,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.noHolidaysConfigured,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: calendarProvider.holidays.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final holiday = calendarProvider.holidays[index];
                          final isRtl = Directionality.of(context) == TextDirection.rtl;
                          final isSingleDay = holiday.startDate.year == holiday.endDate.year &&
                              holiday.startDate.month == holiday.endDate.month &&
                              holiday.startDate.day == holiday.endDate.day;

                          return Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppTheme.secondaryAccent.withValues(alpha: 0.12),
                                    child: const Icon(
                                      Icons.celebration_outlined,
                                      color: AppTheme.secondaryAccent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          holiday.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        isSingleDay
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.calendar_month,
                                                    size: 14,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      _formatDate(holiday.startDate),
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Wrap(
                                                crossAxisAlignment: WrapCrossAlignment.center,
                                                spacing: 4,
                                                runSpacing: 2,
                                                children: [
                                                  const Icon(
                                                    Icons.calendar_month,
                                                    size: 14,
                                                    color: Colors.grey,
                                                  ),
                                                  Text(
                                                    _formatDate(holiday.startDate),
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                                                    ),
                                                  ),
                                                  Icon(
                                                    isRtl ? Icons.arrow_back : Icons.arrow_forward,
                                                    size: 12,
                                                    color: Colors.grey,
                                                  ),
                                                  Text(
                                                    _formatDate(holiday.endDate),
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ],
                                    ),
                                  ),
                                  if (isUserAdmin) ...[
                                    const SizedBox(width: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 20),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.all(6),
                                          constraints: const BoxConstraints(),
                                          onPressed: () =>
                                              _showAddEditHolidayDialog(context, holiday),
                                          tooltip: l10n.editHoliday,
                                        ),
                                        const SizedBox(width: 4),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                            color: Colors.redAccent,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.all(6),
                                          constraints: const BoxConstraints(),
                                          onPressed: () =>
                                              _showDeleteHolidayDialog(context, holiday),
                                          tooltip: l10n.deleteHoliday,
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
    );
  }

  void _showAddEditHolidayDialog(BuildContext context, AcademicHoliday? existing) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = existing != null;
    final titleController = TextEditingController(text: existing?.title ?? '');
    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime endDate = existing?.endDate ?? DateTime.now();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isSingleDay = startDate.year == endDate.year &&
                startDate.month == endDate.month &&
                startDate.day == endDate.day;

            return AlertDialog(
              title: Text(isEditing ? l10n.editHoliday : l10n.addHoliday),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: titleController,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.holidayTitle,
                        hintText: l10n.holidayTitleHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          initialDateRange: DateTimeRange(
                            start: startDate,
                            end: endDate,
                          ),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            startDate = picked.start;
                            endDate = picked.end;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.dateRange,
                          prefixIcon: const Icon(Icons.date_range),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          isSingleDay
                              ? _formatDate(startDate)
                              : '${_formatDate(startDate)}  →  ${_formatDate(endDate)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;

                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    final savedSuccessMsg = l10n.calendarSavedSuccess;

                    Navigator.pop(dialogContext);

                    final provider = context.read<CalendarProvider>();
                    final holiday = AcademicHoliday(
                      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      startDate: startDate,
                      endDate: endDate,
                      createdAt: existing?.createdAt,
                    );

                    final success = isEditing
                        ? await provider.updateHoliday(holiday)
                        : await provider.addHoliday(holiday);

                    if (mounted) {
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? savedSuccessMsg
                                : (provider.error ?? 'Error'),
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteHolidayDialog(BuildContext context, AcademicHoliday holiday) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteHoliday),
          content: Text(l10n.deleteHolidayConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                final savedSuccessMsg = l10n.calendarSavedSuccess;

                Navigator.pop(dialogContext);
                final provider = context.read<CalendarProvider>();
                final success = await provider.deleteHoliday(holiday.id);
                if (mounted) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? savedSuccessMsg
                            : (provider.error ?? 'Error'),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.deleteHoliday),
            ),
          ],
        );
      },
    );
  }
}
