import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceForClassAndDateRange {
  final AttendanceRepository repository;

  GetAttendanceForClassAndDateRange(this.repository);

  Future<List<Attendance>> execute(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    return await repository.getAttendanceForClassAndDateRange(
      classId,
      startDateKey,
      endDateKey,
    );
  }
}
