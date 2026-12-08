class AcademicHoliday {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? createdAt;

  const AcademicHoliday({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.createdAt,
  });

  bool includes(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  int get durationDays {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return end.difference(start).inDays + 1;
  }

  AcademicHoliday copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
  }) {
    return AcademicHoliday(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcademicHoliday &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      startDate.hashCode ^
      endDate.hashCode ^
      createdAt.hashCode;
}
