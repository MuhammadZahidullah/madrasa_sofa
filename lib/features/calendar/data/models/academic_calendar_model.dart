import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/academic_calendar.dart';
import 'academic_holiday_model.dart';

class AcademicCalendarModel extends AcademicCalendar {
  const AcademicCalendarModel({
    required super.id,
    required super.institutionId,
    required super.weeklyOffDays,
    required super.holidays,
    super.updatedAt,
    super.updatedBy,
  });

  factory AcademicCalendarModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String institutionId,
  ) {
    final data = doc.data() ?? {};
    final rawOffDays = data['weeklyOffDays'] as List<dynamic>? ?? [DateTime.friday];
    final weeklyOffDays = rawOffDays.map((e) => (e as num).toInt()).toList();

    final rawHolidays = data['holidays'] as List<dynamic>? ?? [];
    final holidays = rawHolidays.map((item) {
      if (item is Map<String, dynamic>) {
        return AcademicHolidayModel.fromMap(item);
      }
      return AcademicHolidayModel.fromMap(Map<String, dynamic>.from(item as Map));
    }).toList();

    DateTime? updatedAt;
    if (data['updatedAt'] is Timestamp) {
      updatedAt = (data['updatedAt'] as Timestamp).toDate();
    }

    return AcademicCalendarModel(
      id: doc.id,
      institutionId: data['institutionId'] as String? ?? institutionId,
      weeklyOffDays: weeklyOffDays,
      holidays: holidays,
      updatedAt: updatedAt,
      updatedBy: data['updatedBy'] as String?,
    );
  }

  factory AcademicCalendarModel.empty(String institutionId) {
    return AcademicCalendarModel(
      id: institutionId,
      institutionId: institutionId,
      weeklyOffDays: const [DateTime.friday],
      holidays: const [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'institutionId': institutionId,
      'weeklyOffDays': weeklyOffDays,
      'holidays': holidays
          .map((h) => AcademicHolidayModel.fromEntity(h).toMap())
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
      if (updatedBy != null) 'updatedBy': updatedBy,
    };
  }
}
