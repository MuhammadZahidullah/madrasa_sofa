import 'attendance.dart';

enum AttendanceSyncStatus {
  none,
  synced,
  pendingSync,
  error,
}

class AttendanceSyncSnapshot {
  final List<Attendance> records;
  final bool hasPendingWrites;
  final bool isFromCache;

  const AttendanceSyncSnapshot({
    required this.records,
    required this.hasPendingWrites,
    required this.isFromCache,
  });
}
