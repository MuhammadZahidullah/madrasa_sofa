import '../entities/attendance_sync_snapshot.dart';
import '../repositories/attendance_repository.dart';

class StreamAttendanceForClassAndDate {
  final AttendanceRepository repository;

  StreamAttendanceForClassAndDate(this.repository);

  Stream<AttendanceSyncSnapshot> execute(String classId, String dateKey) {
    return repository.streamAttendanceForClassAndDate(classId, dateKey);
  }

  Stream<AttendanceSyncSnapshot> call(String classId, String dateKey) {
    return execute(classId, dateKey);
  }
}
