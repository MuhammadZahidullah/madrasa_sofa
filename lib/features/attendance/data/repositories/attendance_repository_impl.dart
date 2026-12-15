import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_sync_snapshot.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_data_source.dart';
import '../models/attendance_model.dart';

class AttendanceRepositoryImpl
    implements AttendanceRepository, StrictAttendanceRangeRepository {
  final AttendanceRemoteDataSource remoteDataSource;

  AttendanceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Attendance>> getAttendanceForClassAndDate(String classId, String dateKey) async {
    return await remoteDataSource.getAttendanceForClassAndDate(classId, dateKey);
  }

  @override
  Stream<AttendanceSyncSnapshot> streamAttendanceForClassAndDate(String classId, String dateKey) {
    return remoteDataSource.streamAttendanceForClassAndDate(classId, dateKey);
  }

  @override
  Future<List<Attendance>> getAttendanceForStudent(String studentId) async {
    return await remoteDataSource.getAttendanceForStudent(studentId);
  }

  @override
  Future<List<Attendance>> getAttendanceForDate(String dateKey) async {
    return await remoteDataSource.getAttendanceForDate(dateKey);
  }

  @override
  Future<bool> saveAttendanceRecords(List<Attendance> records) async {
    final models = records.map((r) => AttendanceModel.fromEntity(r)).toList();
    return await remoteDataSource.saveAttendanceRecords(models);
  }

  @override
  Future<List<Attendance>> getAttendanceForClassAndDateRange(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    return await remoteDataSource.getAttendanceForClassAndDateRange(
      classId,
      startDateKey,
      endDateKey,
    );
  }

  @override
  Future<List<Attendance>> getAttendanceForClassAndDateRangeStrict(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    return await remoteDataSource.getAttendanceForClassAndDateRangeStrict(
      classId,
      startDateKey,
      endDateKey,
    );
  }
}
