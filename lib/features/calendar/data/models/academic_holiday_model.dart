import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/academic_holiday.dart';

class AcademicHolidayModel extends AcademicHoliday {
  const AcademicHolidayModel({
    required super.id,
    required super.title,
    required super.startDate,
    required super.endDate,
    super.createdAt,
  });

  factory AcademicHolidayModel.fromMap(Map<String, dynamic> map, [String? fallbackId]) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      } else if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return AcademicHolidayModel(
      id: map['id'] as String? ?? fallbackId ?? '',
      title: map['title'] as String? ?? '',
      startDate: parseDate(map['startDate']),
      endDate: parseDate(map['endDate']),
      createdAt: map['createdAt'] != null ? parseDate(map['createdAt']) : null,
    );
  }

  factory AcademicHolidayModel.fromEntity(AcademicHoliday entity) {
    return AcademicHolidayModel(
      id: entity.id,
      title: entity.title,
      startDate: entity.startDate,
      endDate: entity.endDate,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'startDate': Timestamp.fromDate(DateTime(startDate.year, startDate.month, startDate.day)),
      'endDate': Timestamp.fromDate(DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59)),
      'createdAt': Timestamp.fromDate(createdAt ?? DateTime.now()),
    };
  }
}
