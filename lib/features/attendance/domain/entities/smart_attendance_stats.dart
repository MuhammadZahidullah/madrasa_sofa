import '../../../students/domain/entities/student.dart';
import 'attendance.dart';

/// Calculation statistics for a single student over a specified timeframe.
class StudentAttendanceStats {
  final Student student;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final int notMarkedCount;
  final int totalWorkingDays;
  final int totalRecordedDays;

  /// Attendance Percentage = Present / (Present + Absent) * 100
  /// Returns null (N/A) when denominator (Present + Absent) is 0.
  final double? attendancePercentage;

  /// Recording Completeness = (Present + Absent + Leave) / Eligible Working Days * 100
  /// Returns null (N/A) when Eligible Working Days is 0.
  final double? recordingCompleteness;

  const StudentAttendanceStats({
    required this.student,
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
    required this.notMarkedCount,
    required this.totalWorkingDays,
    required this.totalRecordedDays,
    this.attendancePercentage,
    this.recordingCompleteness,
  });

  /// Backward-compatible alias for attendancePercentage ?? 0.0
  double get attendanceRate => attendancePercentage ?? 0.0;

  /// Backward-compatible alias for attendancePercentage ?? 0.0
  double get markedAttendanceRate => attendancePercentage ?? 0.0;

  bool get hasAnyRecords => totalRecordedDays > 0;
  bool get isCompletelyUnmarked => totalRecordedDays == 0 && notMarkedCount > 0;

  String get attendancePercentageDisplay =>
      attendancePercentage != null ? '${attendancePercentage!.toStringAsFixed(1)}%' : 'N/A';

  String get recordingCompletenessDisplay =>
      recordingCompleteness != null ? '${recordingCompleteness!.toStringAsFixed(1)}%' : 'N/A';
}

/// Aggregated calculation statistics for an entire class over a specified timeframe.
class ClassAttendanceStats {
  final String classId;
  final DateTime startDate;
  final DateTime endDate;
  final int workingDaysCount;
  final int totalStudents;
  final int totalPresent;
  final int totalAbsent;
  final int totalLeave;
  final int totalNotMarked;

  /// Class Attendance Percentage = Total Present / (Total Present + Total Absent) * 100
  /// Returns null (N/A) when denominator is 0.
  final double? overallAttendancePercentage;

  /// Class Recording Completeness = Total Recorded / Total Eligible Student-Days * 100
  /// Returns null (N/A) when denominator is 0.
  final double? overallRecordingCompleteness;

  final List<StudentAttendanceStats> studentStats;
  final Map<String, Map<String, AttendanceStatus>> recordsByDateAndStudent;

  const ClassAttendanceStats({
    required this.classId,
    required this.startDate,
    required this.endDate,
    required this.workingDaysCount,
    required this.totalStudents,
    required this.totalPresent,
    required this.totalAbsent,
    required this.totalLeave,
    required this.totalNotMarked,
    this.overallAttendancePercentage,
    this.overallRecordingCompleteness,
    required this.studentStats,
    this.recordsByDateAndStudent = const {},
  });

  /// Backward-compatible alias
  double get overallAttendanceRate => overallAttendancePercentage ?? 0.0;

  String get overallAttendancePercentageDisplay =>
      overallAttendancePercentage != null
          ? '${overallAttendancePercentage!.toStringAsFixed(1)}%'
          : 'N/A';

  String get overallRecordingCompletenessDisplay =>
      overallRecordingCompleteness != null
          ? '${overallRecordingCompleteness!.toStringAsFixed(1)}%'
          : 'N/A';
}
