import 'package:flutter/material.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/attendance/presentation/widgets/attendance_percentage_circle.dart';

class StudentAttendanceReportCard extends StatelessWidget {
  final Student student;
  final double? percentage;
  final double? presenceCoverage;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int notMarkedCount;
  final int? totalWorkingDays;
  final double? recordingCompleteness;
  final String? dailyStatusLabel;
  final Color? dailyStatusColor;
  final IconData? dailyStatusIcon;

  const StudentAttendanceReportCard({
    super.key,
    required this.student,
    required this.percentage,
    this.presenceCoverage,
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
    required this.notMarkedCount,
    this.totalWorkingDays,
    this.recordingCompleteness,
    this.dailyStatusLabel,
    this.dailyStatusColor,
    this.dailyStatusIcon,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isVerySmallScreen = screenWidth < 360;
    final circleSize = isVerySmallScreen ? 100.0 : 108.0;

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Header: Name, Father Name, Status Badge, Roll #
            _buildHeader(context, l10n: l10n, isDark: isDark),
            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200],
            ),
            const SizedBox(height: 12),
            // Middle Content: 100-115px Circular indicator + 2-Column Grid
            if (isVerySmallScreen) ...[
              Center(
                child: _buildDonutChart(context, size: circleSize, l10n: l10n),
              ),
              const SizedBox(height: 12),
              _buildTwoColumnGrid(context, l10n: l10n, isDark: isDark),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildDonutChart(context, size: circleSize, l10n: l10n),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildTwoColumnGrid(context, l10n: l10n, isDark: isDark),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            // Bottom: Recording Completeness small progress bar
            _buildCompletenessBar(context, l10n: l10n, isDark: isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildDonutChart(
    BuildContext context, {
    required double size,
    required AppLocalizations l10n,
  }) {
    final int sumCounts = presentCount + absentCount + leaveCount + notMarkedCount;
    final int effectiveWorkingDays = (totalWorkingDays != null && totalWorkingDays! > 0)
        ? totalWorkingDays!
        : sumCounts;

    return AttendancePercentageCircle(
      presentCount: presentCount,
      absentCount: absentCount,
      leaveCount: leaveCount,
      notMarkedCount: notMarkedCount,
      totalWorkingDays: effectiveWorkingDays,
      percentage: percentage,
      presenceCoverage: presenceCoverage,
      centerLabel: l10n.presenceCoverage,
      isUnmarked: effectiveWorkingDays <= 0,
      size: size,
      strokeWidth: 8.0,
      emptyLabel: l10n.notApplicable,
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (student.fatherName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  student.fatherName,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dailyStatusLabel != null && dailyStatusColor != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: dailyStatusColor!.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: dailyStatusColor!.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dailyStatusIcon != null) ...[
                      Icon(dailyStatusIcon, size: 12, color: dailyStatusColor),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      dailyStatusLabel!,
                      style: TextStyle(
                        color: dailyStatusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: Text(
                '${l10n.rollNumberPrefix} ${student.rollNumber.isNotEmpty ? student.rollNumber : '--'}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTwoColumnGrid(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool isDark,
  }) {
    final rateText = percentage != null
        ? '${percentage!.toStringAsFixed(1)}%'
        : l10n.notApplicable;

    final Color rateColor;
    if (percentage == null) {
      rateColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    } else if (percentage! >= 80.0) {
      rateColor = Colors.green;
    } else if (percentage! >= 60.0) {
      rateColor = Colors.orange;
    } else {
      rateColor = Colors.redAccent;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatBox(
                context,
                label: l10n.present,
                count: presentCount,
                color: Colors.green,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildStatBox(
                context,
                label: l10n.absent,
                count: absentCount,
                color: Colors.redAccent,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildStatBox(
                context,
                label: l10n.leave,
                count: leaveCount,
                color: Colors.blue,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildStatBox(
                context,
                label: l10n.notMarked,
                count: notMarkedCount,
                color: Colors.orange,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Preserved Marked Attendance Rate (Requirement 6)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.attendanceRate,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                rateText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: rateColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox(
    BuildContext context, {
    required String label,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.3 : 0.22),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletenessBar(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool isDark,
  }) {
    final valueText = recordingCompleteness != null
        ? '${recordingCompleteness!.toStringAsFixed(1)}%'
        : l10n.notApplicable;

    final progressColor = recordingCompleteness != null
        ? (recordingCompleteness! >= 80.0
            ? Colors.teal
            : (recordingCompleteness! >= 50.0 ? Colors.orange : Colors.redAccent))
        : (isDark ? Colors.grey[600]! : Colors.grey[400]!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.recordingCompleteness,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: progressColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: recordingCompleteness != null
                ? (recordingCompleteness! / 100.0).clamp(0.0, 1.0)
                : 0.0,
            minHeight: 5,
            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
        ),
      ],
    );
  }
}
