import '../../domain/entities/academic_calendar.dart';
import '../../domain/entities/academic_holiday.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/calendar_remote_data_source.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  final CalendarRemoteDataSource remoteDataSource;

  CalendarRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AcademicCalendar> getCalendar() => remoteDataSource.getCalendar();

  @override
  Stream<AcademicCalendar> streamCalendar() => remoteDataSource.streamCalendar();

  @override
  Future<void> saveWeeklyOffDays(List<int> offDays) =>
      remoteDataSource.saveWeeklyOffDays(offDays);

  @override
  Future<void> addHoliday(AcademicHoliday holiday) =>
      remoteDataSource.addHoliday(holiday);

  @override
  Future<void> updateHoliday(AcademicHoliday holiday) =>
      remoteDataSource.updateHoliday(holiday);

  @override
  Future<void> deleteHoliday(String holidayId) =>
      remoteDataSource.deleteHoliday(holidayId);
}
