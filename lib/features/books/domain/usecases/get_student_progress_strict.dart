import '../entities/lesson_progress.dart';
import '../repositories/book_progress_repository.dart';

/// Report read: one student's lesson progress, server-only; throws on failure.
class GetStudentProgressStrict {
  final BookProgressRepository repository;

  GetStudentProgressStrict(this.repository);

  Future<List<LessonProgress>> execute({
    required String classId,
    required String studentId,
    String? subjectId,
  }) {
    return repository.getStudentProgressStrict(
      classId: classId,
      studentId: studentId,
      subjectId: subjectId,
    );
  }
}
