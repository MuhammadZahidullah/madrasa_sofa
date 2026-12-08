import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance_sync_snapshot.dart';
import 'package:madrasa_soffa/features/calendar/presentation/providers/calendar_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final String classId;
  final String className;

  const MarkAttendanceScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final calendarProvider = Provider.of<CalendarProvider>(context, listen: false);
      final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);

      // Sync academic calendar to attendance provider
      if (calendarProvider.calendar != null) {
        attendanceProvider.setCalendar(calendarProvider.calendar);
      } else {
        calendarProvider.loadCalendar().then((_) {
          if (mounted && calendarProvider.calendar != null) {
            attendanceProvider.setCalendar(calendarProvider.calendar);
          }
        });
      }

      attendanceProvider.selectClass(widget.classId);
    });
  }

  Future<void> _saveAttendance(BuildContext context) async {
    if (_isSubmitting) return;

    final attendanceProvider = Provider.of<AttendanceProvider>(context, listen: false);
    if (attendanceProvider.isSaving) return;

    final l10n = AppLocalizations.of(context)!;

    // Requirement 2 & 6: Validate that attendance is allowed on selected date
    if (attendanceProvider.isCurrentDateBlocked) {
      final validation = attendanceProvider.currentDateValidation;
      String blockedMessage;
      switch (validation.reason) {
        case AttendanceDateBlockReason.futureDate:
          blockedMessage = l10n.futureDateAttendanceBlocked;
          break;
        case AttendanceDateBlockReason.weeklyOffDay:
          blockedMessage = l10n.weeklyOffDayAttendanceBlocked;
          break;
        case AttendanceDateBlockReason.holiday:
          blockedMessage = l10n.holidayAttendanceBlocked;
          break;
        case AttendanceDateBlockReason.calendarNotLoaded:
          blockedMessage = l10n.calendarNotLoadedNotice;
          break;
        case AttendanceDateBlockReason.none:
          blockedMessage = l10n.attendanceUnavailable;
          break;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(blockedMessage),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final teacherId = authProvider.appUser?.teacherId;
    if (teacherId == null || teacherId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.teacherNotLinked)),
      );
      return;
    }

    // Check if any student is marked
    final hasMarkedStudents = attendanceProvider.attendanceState.values.any((status) => status != null);
    if (!hasMarkedStudents) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.markAtLeastOneStudent)),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await attendanceProvider.saveAttendance(teacherId);
      if (!context.mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.attendanceSavedSuccess),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(attendanceProvider.error ?? l10n.fieldRequired),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.attendance} - ${widget.className}'),
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendanceProvider, child) {
          if (attendanceProvider.isLoading && attendanceProvider.students.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (attendanceProvider.error != null && !attendanceProvider.hasLoaded) {
            final isOfflineNoData = attendanceProvider.error == 'no-offline-data';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOfflineNoData ? Icons.cloud_off_outlined : Icons.error_outline,
                      size: 48,
                      color: isOfflineNoData ? Colors.orange : Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isOfflineNoData ? l10n.noOfflineDataAvailable : attendanceProvider.error!,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final students = attendanceProvider.students;
          final isBlocked = attendanceProvider.isCurrentDateBlocked;
          final validation = attendanceProvider.currentDateValidation;

          return Column(
            children: [
              if (attendanceProvider.syncStatus == AttendanceSyncStatus.error)
                Container(
                  width: double.infinity,
                  color: Colors.redAccent.withAlpha(25),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          attendanceProvider.syncError ?? l10n.syncRejected,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                color: Theme.of(context).primaryColor.withAlpha(25),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.attendanceDate(attendanceProvider.currentDateKey),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (attendanceProvider.syncStatus != AttendanceSyncStatus.none) ...[
                      const SizedBox(height: 6),
                      _buildSyncStatusBadge(
                        context,
                        attendanceProvider.syncStatus,
                        l10n,
                      ),
                    ],
                  ],
                ),
              ),
              if (isBlocked) _buildBlockedBanner(context, validation, l10n),
              Expanded(
                child: students.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noStudentsFound,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          final status = attendanceProvider.attendanceState[student.id];

                          return _StudentAttendanceCard(
                            student: student,
                            status: status,
                            isBlocked: isBlocked,
                            onStatusChanged: (newStatus) {
                              attendanceProvider.setStudentStatus(student.id, newStatus);
                            },
                            l10n: l10n,
                          );
                        },
                      ),
              ),
              if (students.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 20.0),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 8,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: (attendanceProvider.isSaving || _isSubmitting || isBlocked)
                            ? null
                            : () => _saveAttendance(context),
                        style: ElevatedButton.styleFrom(
                          elevation: isBlocked ? 0 : 3,
                          backgroundColor: Theme.of(context).primaryColor,
                          disabledBackgroundColor: Colors.grey.shade400,
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white70,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: (attendanceProvider.isSaving || _isSubmitting)
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                isBlocked ? l10n.attendanceUnavailable : l10n.saveAttendance,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBlockedBanner(
    BuildContext context,
    AttendanceDateValidation validation,
    AppLocalizations l10n,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final IconData icon;
    final Color color;
    final String title;
    final String? subtitle;

    switch (validation.reason) {
      case AttendanceDateBlockReason.holiday:
        icon = Icons.beach_access_rounded;
        color = Colors.amber;
        final holidayTitle = validation.holiday?.title ?? '';
        title = holidayTitle.isNotEmpty
            ? l10n.holidayNotice(holidayTitle)
            : l10n.nonWorkingDay;
        
        final holiday = validation.holiday;
        String? rangeStr;
        if (holiday != null) {
          final isSingleDay = holiday.startDate.year == holiday.endDate.year &&
              holiday.startDate.month == holiday.endDate.month &&
              holiday.startDate.day == holiday.endDate.day;
          rangeStr = isSingleDay
              ? holiday.startDate.toIso8601String().split('T')[0]
              : '${holiday.startDate.toIso8601String().split('T')[0]} - ${holiday.endDate.toIso8601String().split('T')[0]}';
        }
        subtitle = rangeStr != null
            ? '$rangeStr • ${l10n.holidayAttendanceBlocked}'
            : l10n.holidayAttendanceBlocked;
        break;

      case AttendanceDateBlockReason.weeklyOffDay:
        icon = Icons.weekend_rounded;
        color = Colors.blue;
        title = l10n.nonWorkingDay;
        subtitle = '${l10n.weeklyOffDayNotice} ${l10n.weeklyOffDayAttendanceBlocked}';
        break;

      case AttendanceDateBlockReason.futureDate:
        icon = Icons.update_rounded;
        color = Colors.deepOrange;
        title = l10n.futureDateAttendanceBlocked;
        subtitle = null;
        break;

      case AttendanceDateBlockReason.calendarNotLoaded:
        icon = Icons.sync_problem_rounded;
        color = Colors.redAccent;
        title = l10n.calendarNotLoadedNotice;
        subtitle = null;
        break;

      case AttendanceDateBlockReason.none:
        return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 38 : 28),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: color.withAlpha(isDark ? 115 : 100),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(isDark ? 60 : 45),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? color : (color == Colors.amber ? Colors.amber.shade900 : color),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[300] : Colors.grey[800],
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatusBadge(
    BuildContext context,
    AttendanceSyncStatus status,
    AppLocalizations l10n,
  ) {
    if (status == AttendanceSyncStatus.none) {
      return const SizedBox.shrink();
    }

    final Color color;
    final IconData icon;
    final String label;

    switch (status) {
      case AttendanceSyncStatus.pendingSync:
        color = Colors.orange.shade800;
        icon = Icons.sync;
        label = l10n.pendingSync;
        break;
      case AttendanceSyncStatus.synced:
        color = Colors.green.shade700;
        icon = Icons.cloud_done_outlined;
        label = l10n.synced;
        break;
      case AttendanceSyncStatus.error:
        color = Colors.redAccent;
        icon = Icons.cloud_off_outlined;
        label = l10n.syncError;
        break;
      case AttendanceSyncStatus.none:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(100), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentAttendanceCard extends StatelessWidget {
  final Student student;
  final AttendanceStatus? status;
  final ValueChanged<AttendanceStatus> onStatusChanged;
  final AppLocalizations l10n;
  final bool isBlocked;

  const _StudentAttendanceCard({
    required this.student,
    required this.status,
    required this.onStatusChanged,
    required this.l10n,
    this.isBlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Determine card styling based on whether it is marked or unmarked
    final isUnmarked = status == null;
    
    return Card(
      elevation: isUnmarked ? 1 : 2,
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: isUnmarked 
            ? BorderSide(color: Colors.orange.withAlpha(127), width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    student.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (student.rollNumber.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${l10n.rollNumberPrefix} ${student.rollNumber}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatusButton(
                    label: l10n.present,
                    color: Colors.green,
                    isSelected: status == AttendanceStatus.present,
                    isEnabled: !isBlocked,
                    onTap: isBlocked ? null : () => onStatusChanged(AttendanceStatus.present),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: l10n.absent,
                    color: Colors.red,
                    isSelected: status == AttendanceStatus.absent,
                    isEnabled: !isBlocked,
                    onTap: isBlocked ? null : () => onStatusChanged(AttendanceStatus.absent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: l10n.leave,
                    color: Colors.blue,
                    isSelected: status == AttendanceStatus.leave,
                    isEnabled: !isBlocked,
                    onTap: isBlocked ? null : () => onStatusChanged(AttendanceStatus.leave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isEnabled;

  const _StatusButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = isEnabled ? color : Colors.grey;

    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected
              ? (isEnabled ? color : Colors.grey.withAlpha(90))
              : Colors.transparent,
          border: Border.all(
            color: isSelected
                ? effectiveColor
                : (isEnabled ? Colors.grey.withAlpha(127) : Colors.grey.withAlpha(60)),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? (isEnabled ? Colors.white : Colors.grey.shade300)
                  : (isEnabled ? Colors.grey.shade700 : Colors.grey.shade500),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
