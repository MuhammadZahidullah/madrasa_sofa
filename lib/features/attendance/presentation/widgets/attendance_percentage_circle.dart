import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A four-segment donut chart representing attendance breakdown:
/// - Present: Green
/// - Absent: Red
/// - Leave: Blue
/// - Not Marked: Orange
///
/// Segment proportions use total eligible working days as the denominator.
/// The center percentage displays Presence Coverage = Present / Total Eligible Working Days * 100,
/// or 'N/A' when Total Eligible Working Days == 0.
class AttendancePercentageCircle extends StatelessWidget {
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int notMarkedCount;
  final int? totalWorkingDays;
  final double? percentage;
  final double? presenceCoverage;
  final String? centerLabel;
  final double size;
  final double strokeWidth;
  final bool isUnmarked;
  final String emptyLabel;

  const AttendancePercentageCircle({
    super.key,
    this.presentCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.notMarkedCount = 0,
    this.totalWorkingDays,
    this.percentage,
    this.presenceCoverage,
    this.centerLabel,
    this.size = 105.0,
    this.strokeWidth = 8.0,
    this.isUnmarked = false,
    this.emptyLabel = 'N/A',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    final greyColor = isDark ? Colors.grey[500]! : Colors.grey[400]!;

    final int sumCounts = presentCount + absentCount + leaveCount + notMarkedCount;
    final int effectiveWorkingDays = (totalWorkingDays != null && totalWorkingDays! > 0)
        ? math.max(totalWorkingDays!, sumCounts)
        : sumCounts;

    // Requirement 1 & 2: Center percentage is Presence Coverage = Present / Total Eligible Working Days * 100
    // Total Eligible Working Days = Present + Absent + Leave + Not Marked.
    // Requirement 4: Not Marked and Leave must remain separate categories, never counted as Present.
    // Requirement 5: When total eligible days is zero, display N/A.
    final double? calculatedCoverage;
    if (presenceCoverage != null) {
      calculatedCoverage = presenceCoverage;
    } else if (effectiveWorkingDays > 0) {
      calculatedCoverage = ((presentCount / effectiveWorkingDays) * 100.0).clamp(0.0, 100.0);
    } else {
      calculatedCoverage = null;
    }

    final bool showEmpty = isUnmarked || calculatedCoverage == null;

    final Color textColor;
    if (showEmpty) {
      textColor = greyColor;
    } else if (calculatedCoverage >= 80) {
      textColor = Colors.green;
    } else if (calculatedCoverage >= 60) {
      textColor = Colors.orange;
    } else {
      textColor = Colors.redAccent;
    }

    final String displayText = showEmpty
        ? emptyLabel
        : '${calculatedCoverage.toStringAsFixed(0)}%';

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: FourSegmentDonutPainter(
              presentCount: presentCount,
              absentCount: absentCount,
              leaveCount: leaveCount,
              notMarkedCount: notMarkedCount,
              totalWorkingDays: effectiveWorkingDays,
              fallbackPercentage:
                  (sumCounts == 0 && !isUnmarked) ? (presenceCoverage ?? percentage) : null,
              strokeWidth: strokeWidth,
              trackColor: trackColor,
              presentColor: Colors.green,
              absentColor: Colors.redAccent,
              leaveColor: Colors.blue,
              notMarkedColor: Colors.orange,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(strokeWidth + 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    displayText,
                    style: TextStyle(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  if (centerLabel != null && centerLabel!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      centerLabel!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (size * 0.082).clamp(7.5, 9.5),
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        height: 1.1,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for rendering the 4-segment donut chart.
class FourSegmentDonutPainter extends CustomPainter {
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int notMarkedCount;
  final int totalWorkingDays;
  final double? fallbackPercentage;
  final double strokeWidth;
  final Color trackColor;
  final Color presentColor;
  final Color absentColor;
  final Color leaveColor;
  final Color notMarkedColor;

  FourSegmentDonutPainter({
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
    required this.notMarkedCount,
    required this.totalWorkingDays,
    this.fallbackPercentage,
    required this.strokeWidth,
    required this.trackColor,
    this.presentColor = Colors.green,
    this.absentColor = Colors.redAccent,
    this.leaveColor = Colors.blue,
    this.notMarkedColor = Colors.orange,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // 1. Draw background full circle
    canvas.drawCircle(center, radius, trackPaint);

    final sumCounts = presentCount + absentCount + leaveCount + notMarkedCount;
    final denominator = math.max(totalWorkingDays, sumCounts);

    final rect = Rect.fromCircle(center: center, radius: radius);

    // If no counts recorded: handle optional fallback or return
    if (denominator <= 0 || sumCounts <= 0) {
      if (fallbackPercentage != null && fallbackPercentage! > 0) {
        final sweep = (fallbackPercentage!.clamp(0.0, 100.0) / 100.0) * (2 * math.pi);
        final fallbackPaint = Paint()
          ..color = (fallbackPercentage! >= 80
              ? presentColor
              : (fallbackPercentage! >= 60 ? notMarkedColor : absentColor))
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt;
        canvas.drawArc(rect, -math.pi / 2, sweep, false, fallbackPaint);
      }
      return;
    }

    Paint createPaint(Color color) {
      return Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
    }

    // 2. Full single-color ring if one segment represents 100% of denominator
    if (presentCount == denominator) {
      canvas.drawCircle(center, radius, createPaint(presentColor));
      return;
    }
    if (absentCount == denominator) {
      canvas.drawCircle(center, radius, createPaint(absentColor));
      return;
    }
    if (leaveCount == denominator) {
      canvas.drawCircle(center, radius, createPaint(leaveColor));
      return;
    }
    if (notMarkedCount == denominator) {
      canvas.drawCircle(center, radius, createPaint(notMarkedColor));
      return;
    }

    // 3. Multi-segment arcs starting at 12 o'clock (-pi / 2)
    double currentAngle = -math.pi / 2;
    const double twoPi = 2 * math.pi;

    if (presentCount > 0) {
      final sweep = (presentCount / denominator) * twoPi;
      canvas.drawArc(rect, currentAngle, sweep, false, createPaint(presentColor));
      currentAngle += sweep;
    }

    if (absentCount > 0) {
      final sweep = (absentCount / denominator) * twoPi;
      canvas.drawArc(rect, currentAngle, sweep, false, createPaint(absentColor));
      currentAngle += sweep;
    }

    if (leaveCount > 0) {
      final sweep = (leaveCount / denominator) * twoPi;
      canvas.drawArc(rect, currentAngle, sweep, false, createPaint(leaveColor));
      currentAngle += sweep;
    }

    if (notMarkedCount > 0) {
      final sweep = (notMarkedCount / denominator) * twoPi;
      canvas.drawArc(rect, currentAngle, sweep, false, createPaint(notMarkedColor));
      currentAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant FourSegmentDonutPainter oldDelegate) {
    return oldDelegate.presentCount != presentCount ||
        oldDelegate.absentCount != absentCount ||
        oldDelegate.leaveCount != leaveCount ||
        oldDelegate.notMarkedCount != notMarkedCount ||
        oldDelegate.totalWorkingDays != totalWorkingDays ||
        oldDelegate.fallbackPercentage != fallbackPercentage ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.presentColor != presentColor ||
        oldDelegate.absentColor != absentColor ||
        oldDelegate.leaveColor != leaveColor ||
        oldDelegate.notMarkedColor != notMarkedColor;
  }
}
