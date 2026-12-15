import '../entities/lesson_progress.dart';

/// Abstract repository for Firestore-backed lesson/book progress.
///
/// All string IDs use Firestore document IDs (not legacy integer IDs).
abstract class BookProgressRepository {
  /// Fetch all lesson progress records for every student in [classId].
  Future<List<LessonProgress>> getProgressByClass(String classId);

  /// Fetch all lesson progress records for a specific [classId] and [subjectId].
  Future<List<LessonProgress>> getProgressByClassAndSubject({
    required String classId,
    required String subjectId,
  });

  /// Fetch all lesson progress records for a single [studentId].
  Future<List<LessonProgress>> getProgressByStudent(String studentId);

  /// Fetch a single progress record (may return null if not yet created).
  Future<LessonProgress?> getProgressRecord({
    required String classId,
    required String subjectId,
    required String studentId,
  });

  /// Create or overwrite a progress record using the deterministic document ID.
  ///
  /// Callers must ensure:
  ///   - [progress.completedLessons] >= 0
  ///   - [progress.totalLessons] > 0
  ///   - [progress.completedLessons] <= [progress.totalLessons]
  Future<void> saveProgress(LessonProgress progress);

  /// Delete a single progress record by [docId].
  Future<void> deleteProgress(String docId);

  /// Server-only, throwing read of one student's progress in [classId],
  /// optionally limited to [subjectId] (required for teachers by the rules).
  /// An empty list means no progress is recorded; failures throw.
  Future<List<LessonProgress>> getStudentProgressStrict({
    required String classId,
    required String studentId,
    String? subjectId,
  });
}

