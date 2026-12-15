import '../../../calendar/domain/entities/academic_calendar.dart';
import '../../../students/domain/entities/student.dart';
import '../entities/attendance.dart';
import '../entities/smart_attendance_stats.dart';

class SmartAttendanceCalculator {
  /// Default fallback calendar if none is configured (Friday off, no holidays)
  static const AcademicCalendar defaultFallbackCalendar = AcademicCalendar(
    id: 'default',
    institutionId: '',
    weeklyOffDays: [DateTime.friday],
    holidays: [],
  );

  /// Returns today's date in Pakistan Standard Time (PKT: UTC+5) stripped of time.
  static DateTime getPakistanTodayDate() {
    final pkt = DateTime.now().toUtc().add(const Duration(hours: 5));
    return DateTime(pkt.year, pkt.month, pkt.day);
  }

  /// Converts a [DateTime] to a standardized dateKey (YYYY-MM-DD).
  static String formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Parses a dateKey string (YYYY-MM-DD) to a normalized [DateTime].
  static DateTime? parseDateKey(String dateKey) {
    return DateTime.tryParse(dateKey);
  }

  /// Returns all working days between [startDate] and [endDate] (inclusive).
  ///
  /// Constraints satisfied:
  /// - Excludes institution weekly off-days and holiday date ranges.
  /// - Excludes dates in the future relative to [maxDate] (defaults to Pakistan today).
  static List<DateTime> getWorkingDaysInRange({
    required DateTime startDate,
    required DateTime endDate,
    AcademicCalendar? calendar,
    DateTime? maxDate,
  }) {
    final effectiveCalendar = calendar ?? defaultFallbackCalendar;
    final effectiveMaxDate = maxDate ?? getPakistanTodayDate();

    final normStart = DateTime(startDate.year, startDate.month, startDate.day);
    final normEnd = DateTime(endDate.year, endDate.month, endDate.day);
    final ceilingDate = normEnd.isAfter(effectiveMaxDate) ? effectiveMaxDate : normEnd;

    if (normStart.isAfter(ceilingDate)) {
      return [];
    }

    final List<DateTime> workingDays = [];
    DateTime current = normStart;
    while (!current.isAfter(ceilingDate)) {
      if (effectiveCalendar.isWorkingDay(current)) {
        workingDays.add(current);
      }
      // Step by calendar day, not 24h: across a DST change `add(days: 1)`
      // lands on 01:00/23:00 and the last day of the range could be skipped.
      current = DateTime(current.year, current.month, current.day + 1);
    }

    return workingDays;
  }

  /// Deduplicates attendance records by `(studentId, dateKey)` so that duplicate
  /// records in Firestore or in-memory lists do not lead to double counting.
  /// Prefers the record with the latest `updatedAt` timestamp.
  static Map<String, Map<String, Attendance>> deduplicateRecords(List<Attendance> records) {
    final Map<String, Map<String, Attendance>> studentDateMap = {};

    for (final record in records) {
      final studentMap = studentDateMap.putIfAbsent(record.studentId, () => {});
      final existing = studentMap[record.dateKey];
      if (existing == null || record.updatedAt.isAfter(existing.updatedAt)) {
        studentMap[record.dateKey] = record;
      }
    }

    return studentDateMap;
  }

  /// Calculates smart attendance stats for a single student over a specified range.
  static StudentAttendanceStats calculateStudentStats({
    required Student student,
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, Attendance> studentRecordsByDateKey,
    AcademicCalendar? calendar,
    DateTime? maxDate,
  }) {
    final effectiveCalendar = calendar ?? defaultFallbackCalendar;
    final effectiveMaxDate = maxDate ?? getPakistanTodayDate();

    final studentEnrollmentDate = DateTime(
      student.createdAt.year,
      student.createdAt.month,
      student.createdAt.day,
    );

    final workingDays = getWorkingDaysInRange(
      startDate: startDate,
      endDate: endDate,
      calendar: effectiveCalendar,
      maxDate: effectiveMaxDate,
    );

    int present = 0;
    int absent = 0;
    int leave = 0;
    int notMarked = 0;
    final Set<String> processedDateKeys = {};

    // 1. Process all eligible working days up to maxDate
    for (final day in workingDays) {
      // Rule: Do not count days before a student enrolled/joined
      if (day.isBefore(studentEnrollmentDate)) {
        continue;
      }

      final dateKey = formatDateKey(day);
      processedDateKeys.add(dateKey);

      final record = studentRecordsByDateKey[dateKey];
      if (record != null) {
        switch (record.status) {
          case AttendanceStatus.present:
            present++;
            break;
          case AttendanceStatus.absent:
            absent++;
            break;
          case AttendanceStatus.leave:
            leave++;
            break;
        }
      } else {
        // Missing record on a past or current working day -> Not Marked (NEVER absent!)
        notMarked++;
      }
    }

    // 2. Preserve any manually marked records that occurred on non-working days
    // or before enrollment date (so no entered records are lost)
    for (final entry in studentRecordsByDateKey.entries) {
      if (!processedDateKeys.contains(entry.key)) {
        final record = entry.value;
        final recordDate = DateTime.tryParse(record.dateKey);
        if (recordDate != null && !recordDate.isAfter(effectiveMaxDate)) {
          switch (record.status) {
            case AttendanceStatus.present:
              present++;
              break;
            case AttendanceStatus.absent:
              absent++;
              break;
            case AttendanceStatus.leave:
              leave++;
              break;
          }
        }
      }
    }

    final totalRecorded = present + absent + leave;
    final totalWorkingDays = present + absent + leave + notMarked;

    // 1. Attendance percentage = Present / (Present + Absent) * 100
    // Returns null (N/A) if (Present + Absent) == 0
    final double? attendancePercentage;
    final markedEligible = present + absent;
    if (markedEligible > 0) {
      final rate = (present / markedEligible) * 100.0;
      attendancePercentage = double.parse(rate.toStringAsFixed(1));
    } else {
      attendancePercentage = null; // N/A
    }

    // 2. Recording completeness = (Present + Absent + Leave) / Eligible Working Days * 100
    // Returns null (N/A) if totalWorkingDays == 0
    final double? recordingCompleteness;
    if (totalWorkingDays > 0) {
      final rate = (totalRecorded / totalWorkingDays) * 100.0;
      recordingCompleteness = double.parse(rate.clamp(0.0, 100.0).toStringAsFixed(1));
    } else {
      recordingCompleteness = null; // N/A
    }

    return StudentAttendanceStats(
      student: student,
      presentCount: present,
      absentCount: absent,
      leaveCount: leave,
      notMarkedCount: notMarked,
      totalWorkingDays: totalWorkingDays,
      totalRecordedDays: totalRecorded,
      attendancePercentage: attendancePercentage,
      recordingCompleteness: recordingCompleteness,
    );
  }

  /// Calculates aggregated smart attendance stats for a class over a date range.
  static ClassAttendanceStats calculateClassStats({
    required String classId,
    required DateTime startDate,
    required DateTime endDate,
    required List<Student> students,
    required List<Attendance> records,
    AcademicCalendar? calendar,
    DateTime? maxDate,
  }) {
    final effectiveCalendar = calendar ?? defaultFallbackCalendar;
    final effectiveMaxDate = maxDate ?? getPakistanTodayDate();

    final workingDays = getWorkingDaysInRange(
      startDate: startDate,
      endDate: endDate,
      calendar: effectiveCalendar,
      maxDate: effectiveMaxDate,
    );

    final studentRecordsMap = deduplicateRecords(records);

    final List<StudentAttendanceStats> studentStatsList = [];
    int totalPresent = 0;
    int totalAbsent = 0;
    int totalLeave = 0;
    int totalNotMarked = 0;

    final Map<String, Map<String, AttendanceStatus>> recordsByDateAndStudent = {};

    for (final student in students) {
      final recordsForStudent = studentRecordsMap[student.id] ?? {};
      final stats = calculateStudentStats(
        student: student,
        startDate: startDate,
        endDate: endDate,
        studentRecordsByDateKey: recordsForStudent,
        calendar: effectiveCalendar,
        maxDate: effectiveMaxDate,
      );

      studentStatsList.add(stats);
      totalPresent += stats.presentCount;
      totalAbsent += stats.absentCount;
      totalLeave += stats.leaveCount;
      totalNotMarked += stats.notMarkedCount;

      for (final entry in recordsForStudent.entries) {
        recordsByDateAndStudent.putIfAbsent(entry.key, () => {})[student.id] = entry.value.status;
      }
    }

    // Class attendance percentage: totalPresent / (totalPresent + totalAbsent) * 100
    final double? classAttendancePercentage;
    final classMarkedEligible = totalPresent + totalAbsent;
    if (classMarkedEligible > 0) {
      final rate = (totalPresent / classMarkedEligible) * 100.0;
      classAttendancePercentage = double.parse(rate.toStringAsFixed(1));
    } else {
      classAttendancePercentage = null; // N/A
    }

    // Class recording completeness: totalRecorded / totalEligibleStudentDays * 100
    final double? classRecordingCompleteness;
    final totalRecorded = totalPresent + totalAbsent + totalLeave;
    final totalEligibleDays = totalPresent + totalAbsent + totalLeave + totalNotMarked;
    if (totalEligibleDays > 0) {
      final rate = (totalRecorded / totalEligibleDays) * 100.0;
      classRecordingCompleteness = double.parse(rate.clamp(0.0, 100.0).toStringAsFixed(1));
    } else {
      classRecordingCompleteness = null; // N/A
    }

    return ClassAttendanceStats(
      classId: classId,
      startDate: startDate,
      endDate: endDate,
      workingDaysCount: workingDays.length,
      totalStudents: students.length,
      totalPresent: totalPresent,
      totalAbsent: totalAbsent,
      totalLeave: totalLeave,
      totalNotMarked: totalNotMarked,
      overallAttendancePercentage: classAttendancePercentage,
      overallRecordingCompleteness: classRecordingCompleteness,
      studentStats: studentStatsList,
      recordsByDateAndStudent: recordsByDateAndStudent,
    );
  }
}
