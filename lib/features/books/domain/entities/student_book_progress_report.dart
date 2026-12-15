import '../../../institutions/domain/entities/institution.dart';
import '../../../students/domain/entities/student.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../services/book_progress_calculator.dart';
import 'lesson_progress.dart';

/// One book (subject) row of the progress report.
class BookProgressReportItem {
  final Subject subject;
  final int completedLessons;
  final int totalLessons;
  final int remainingLessons;
  final double progressPercentage;
  final DateTime updatedAt;

  const BookProgressReportItem({
    required this.subject,
    required this.completedLessons,
    required this.totalLessons,
    required this.remainingLessons,
    required this.progressPercentage,
    required this.updatedAt,
  });
}

/// Book/lesson progress report for one student. Firestore stores only the
/// current progress per book (no history), so the report is a snapshot
/// "as of" [asOf], not a reporting period.
class StudentBookProgressReport {
  final Institution institution;
  final Student student;
  final String className;
  final DateTime asOf;
  final List<BookProgressReportItem> items;

  /// True when only the requesting teacher's assigned books are included.
  final bool limitedToTeacherBooks;

  const StudentBookProgressReport({
    required this.institution,
    required this.student,
    required this.className,
    required this.asOf,
    required this.items,
    required this.limitedToTeacherBooks,
  });

  int get totalCompletedLessons =>
      items.fold(0, (sum, i) => sum + i.completedLessons);
  int get totalLessons => items.fold(0, (sum, i) => sum + i.totalLessons);
  int get totalRemainingLessons =>
      items.fold(0, (sum, i) => sum + i.remainingLessons);

  /// Same formula as the in-app progress screens: average of book percentages.
  double? get averageProgressPercentage => items.isEmpty
      ? null
      : BookProgressCalculator.calculateAverage(
          items.map((i) => i.progressPercentage).toList());

  /// Builds the report from Firestore progress records. Only this student's
  /// records in their current class are used, and only for active subjects
  /// (as the in-app progress screens do). Nothing is invented for books
  /// without a record.
  factory StudentBookProgressReport.build({
    required Institution institution,
    required Student student,
    required String className,
    required List<LessonProgress> records,
    required List<Subject> subjects,
    required bool limitedToTeacherBooks,
    DateTime? asOf,
  }) {
    final activeSubjects = {
      for (final s in subjects)
        if (s.isActive) s.id: s,
    };
    final latestBySubject = <String, LessonProgress>{};
    for (final r in records) {
      if (r.studentId != student.id || r.classId != student.classId) continue;
      if (!activeSubjects.containsKey(r.subjectId)) continue;
      final existing = latestBySubject[r.subjectId];
      if (existing == null || r.updatedAt.isAfter(existing.updatedAt)) {
        latestBySubject[r.subjectId] = r;
      }
    }

    final items = latestBySubject.values.map((r) {
      return BookProgressReportItem(
        subject: activeSubjects[r.subjectId]!,
        completedLessons: r.completedLessons,
        totalLessons: r.totalLessons,
        remainingLessons: BookProgressCalculator.calculateRemainingLessons(
            r.completedLessons, r.totalLessons),
        progressPercentage: BookProgressCalculator.calculateProgressPercentage(
            r.completedLessons, r.totalLessons),
        updatedAt: r.updatedAt,
      );
    }).toList()
      ..sort((a, b) => a.subject.nameEn
          .toLowerCase()
          .compareTo(b.subject.nameEn.toLowerCase()));

    return StudentBookProgressReport(
      institution: institution,
      student: student,
      className: className,
      asOf: asOf ?? DateTime.now(),
      items: items,
      limitedToTeacherBooks: limitedToTeacherBooks,
    );
  }
}
