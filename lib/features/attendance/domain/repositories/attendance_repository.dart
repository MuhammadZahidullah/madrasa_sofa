import '../entities/attendance.dart';
import '../entities/attendance_sync_snapshot.dart';

abstract class AttendanceRepository {
  Future<List<Attendance>> getAttendanceForClassAndDate(String classId, String dateKey);
  Stream<AttendanceSyncSnapshot> streamAttendanceForClassAndDate(String classId, String dateKey);
  
  Future<List<Attendance>> getAttendanceForStudent(String studentId);
  
  Future<List<Attendance>> getAttendanceForDate(String dateKey);

  Future<bool> saveAttendanceRecords(List<Attendance> records);
  
  Future<List<Attendance>> getAttendanceForClassAndDateRange(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async => [];
}

/// Strict, server-only range read for reports: throws on any failure instead
/// of returning an empty list, so "no records" and "could not load" differ.
/// Kept separate from [AttendanceRepository] so existing implementations are
/// unaffected.
abstract class StrictAttendanceRangeRepository {
  Future<List<Attendance>> getAttendanceForClassAndDateRangeStrict(
    String classId,
    String startDateKey,
    String endDateKey,
  );
}
