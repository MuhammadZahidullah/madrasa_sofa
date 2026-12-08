class LessonStatus {
  final int lessonNumber;
  final String title;
  final bool isCompleted;
  final DateTime? completedAt;

  const LessonStatus({
    required this.lessonNumber,
    required this.title,
    this.isCompleted = false,
    this.completedAt,
  });
}

class StudentSubjectProgress {
  final String subjectId;
  final String subjectNameEn;
  final String subjectNameUr;
  final String subjectNameAr;
  final int totalLessons;
  final int completedLessons;
  final int remainingLessons;
  final double progressPercentage;
  final bool hasTrackedLessons;
  final List<LessonStatus> lessonDetails;

  const StudentSubjectProgress({
    required this.subjectId,
    required this.subjectNameEn,
    required this.subjectNameUr,
    required this.subjectNameAr,
    this.totalLessons = 0,
    this.completedLessons = 0,
    this.remainingLessons = 0,
    this.progressPercentage = 0.0,
    this.hasTrackedLessons = false,
    this.lessonDetails = const [],
  });

  bool get isBehind => hasTrackedLessons && progressPercentage < 50.0;
}

class StudentBookProgress {
  final String studentId;
  final String studentName;
  final String fatherName;
  final String rollNumber;
  final String classId;
  final String section;
  final List<StudentSubjectProgress> subjectProgresses;
  final double overallProgressPercentage;
  final int totalCompletedLessons;
  final int totalLessons;
  final bool isBehind;

  const StudentBookProgress({
    required this.studentId,
    required this.studentName,
    required this.fatherName,
    required this.rollNumber,
    required this.classId,
    this.section = 'A',
    required this.subjectProgresses,
    required this.overallProgressPercentage,
    this.totalCompletedLessons = 0,
    this.totalLessons = 0,
    required this.isBehind,
  });
}

class BookOverviewItem {
  final String subjectId;
  final String nameEn;
  final String nameUr;
  final String nameAr;
  final int totalLessons;
  final int completedLessons;
  final int remainingLessons;
  final double averageProgressPercentage;
  final int studentsBehindCount;
  final int totalStudents;

  const BookOverviewItem({
    required this.subjectId,
    required this.nameEn,
    required this.nameUr,
    required this.nameAr,
    this.totalLessons = 0,
    this.completedLessons = 0,
    this.remainingLessons = 0,
    this.averageProgressPercentage = 0.0,
    this.studentsBehindCount = 0,
    required this.totalStudents,
  });
}

class ClassProgressSummary {
  final String classId;
  final int totalStudents;
  final int totalBooks;
  final double averageProgress;
  final int studentsBehindCount;
  final int studentsOnTrackCount;

  const ClassProgressSummary({
    required this.classId,
    required this.totalStudents,
    required this.totalBooks,
    required this.averageProgress,
    required this.studentsBehindCount,
    required this.studentsOnTrackCount,
  });
}
