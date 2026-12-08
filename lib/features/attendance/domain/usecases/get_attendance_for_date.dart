import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceForDate {
  final AttendanceRepository repository;

  GetAttendanceForDate(this.repository);

  Future<List<Attendance>> execute(String dateKey) {
    return repository.getAttendanceForDate(dateKey);
  }
}

