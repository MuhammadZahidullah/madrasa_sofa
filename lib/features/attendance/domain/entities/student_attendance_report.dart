import '../../../calendar/domain/entities/academic_calendar.dart';
import '../../../institutions/domain/entities/institution.dart';
import '../../../students/domain/entities/student.dart';
import '../services/smart_attendance_calculator.dart';
import 'attendance.dart';
import 'smart_attendance_stats.dart';

/// One row of the daily records table. [status] is null when the day was an
/// eligible working day but no attendance was recorded ("Not Marked").
class DailyAttendanceEntry {
  final DateTime date;
  final AttendanceStatus? status;

  const DailyAttendanceEntry({required this.date, this.status});

  bool get isNotMarked => status == null;
}

/// Attendance-only report for a single student over a reporting period.
class StudentAttendanceReport {
  final Institution institution;
  final Student student;
  final String className;
  final DateTime startDate;
  final DateTime endDate;
  final StudentAttendanceStats stats;
  final List<DailyAttendanceEntry> dailyEntries;
  final DateTime generatedAt;

  const StudentAttendanceReport({
    required this.institution,
    required this.student,
    required this.className,
    required this.startDate,
    required this.endDate,
    required this.stats,
    required this.dailyEntries,
    required this.generatedAt,
  });

  /// Builds the report from raw attendance records using the same rules as
  /// the in-app attendance reports ([SmartAttendanceCalculator]):
  /// - only this student's records are used (deduplicated by date);
  /// - eligible working days (after enrollment, up to [maxDate]) without a
  ///   record are "Not Marked", never absent;
  /// - records on non-working days are kept.
  factory StudentAttendanceReport.build({
    required Institution institution,
    required Student student,
    required String className,
    required DateTime startDate,
    required DateTime endDate,
    required List<Attendance> records,
    required AcademicCalendar calendar,
    DateTime? maxDate,
    DateTime? generatedAt,
  }) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final effectiveMaxDate =
        maxDate ?? SmartAttendanceCalculator.getPakistanTodayDate();

    final startKey = SmartAttendanceCalculator.formatDateKey(start);
    final endKey = SmartAttendanceCalculator.formatDateKey(end);
    final studentRecords = records
        .where((r) =>
            r.studentId == student.id &&
            r.dateKey.compareTo(startKey) >= 0 &&
            r.dateKey.compareTo(endKey) <= 0)
        .toList();
    final byDateKey =
        SmartAttendanceCalculator.deduplicateRecords(studentRecords)[student.id] ??
            <String, Attendance>{};

    final stats = SmartAttendanceCalculator.calculateStudentStats(
      student: student,
      startDate: start,
      endDate: end,
      studentRecordsByDateKey: byDateKey,
      calendar: calendar,
      maxDate: effectiveMaxDate,
    );

    final enrollment = DateTime(
      student.createdAt.year,
      student.createdAt.month,
      student.createdAt.day,
    );
    final entries = <String, DailyAttendanceEntry>{};
    for (final day in SmartAttendanceCalculator.getWorkingDaysInRange(
      startDate: start,
      endDate: end,
      calendar: calendar,
      maxDate: effectiveMaxDate,
    )) {
      if (day.isBefore(enrollment)) continue;
      final key = SmartAttendanceCalculator.formatDateKey(day);
      entries[key] =
          DailyAttendanceEntry(date: day, status: byDateKey[key]?.status);
    }
    for (final record in byDateKey.values) {
      final date = SmartAttendanceCalculator.parseDateKey(record.dateKey);
      if (date == null || date.isAfter(effectiveMaxDate)) continue;
      entries[record.dateKey] = DailyAttendanceEntry(
        date: DateTime(date.year, date.month, date.day),
        status: record.status,
      );
    }
    final sortedKeys = entries.keys.toList()..sort();

    return StudentAttendanceReport(
      institution: institution,
      student: student,
      className: className,
      startDate: start,
      endDate: end,
      stats: stats,
      dailyEntries: [for (final k in sortedKeys) entries[k]!],
      generatedAt: generatedAt ?? DateTime.now(),
    );
  }
}
