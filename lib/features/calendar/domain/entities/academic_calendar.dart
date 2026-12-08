import 'academic_holiday.dart';

class AcademicCalendar {
  final String id;
  final String institutionId;
  final List<int> weeklyOffDays;
  final List<AcademicHoliday> holidays;
  final DateTime? updatedAt;
  final String? updatedBy;

  const AcademicCalendar({
    required this.id,
    required this.institutionId,
    required this.weeklyOffDays,
    required this.holidays,
    this.updatedAt,
    this.updatedBy,
  });

  bool isWeeklyOffDay(DateTime date) {
    return weeklyOffDays.contains(date.weekday);
  }

  AcademicHoliday? getHolidayForDate(DateTime date) {
    for (final holiday in holidays) {
      if (holiday.includes(date)) {
        return holiday;
      }
    }
    return null;
  }

  bool isHoliday(DateTime date) {
    return getHolidayForDate(date) != null;
  }

  bool isWorkingDay(DateTime date) {
    return !isWeeklyOffDay(date) && !isHoliday(date);
  }

  AcademicCalendar copyWith({
    String? id,
    String? institutionId,
    List<int>? weeklyOffDays,
    List<AcademicHoliday>? holidays,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return AcademicCalendar(
      id: id ?? this.id,
      institutionId: institutionId ?? this.institutionId,
      weeklyOffDays: weeklyOffDays ?? this.weeklyOffDays,
      holidays: holidays ?? this.holidays,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcademicCalendar &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          institutionId == other.institutionId &&
          updatedAt == other.updatedAt &&
          updatedBy == other.updatedBy;

  @override
  int get hashCode =>
      id.hashCode ^
      institutionId.hashCode ^
      updatedAt.hashCode ^
      updatedBy.hashCode;
}
