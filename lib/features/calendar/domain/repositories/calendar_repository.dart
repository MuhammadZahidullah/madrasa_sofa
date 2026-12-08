import '../entities/academic_calendar.dart';
import '../entities/academic_holiday.dart';

abstract class CalendarRepository {
  Future<AcademicCalendar> getCalendar();
  Stream<AcademicCalendar> streamCalendar();
  Future<void> saveWeeklyOffDays(List<int> offDays);
  Future<void> addHoliday(AcademicHoliday holiday);
  Future<void> updateHoliday(AcademicHoliday holiday);
  Future<void> deleteHoliday(String holidayId);
}
