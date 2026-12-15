import '../../domain/entities/lesson_progress.dart';
import '../../domain/repositories/book_progress_repository.dart';
import '../datasources/book_progress_remote_data_source.dart';

class BookProgressRepositoryImpl implements BookProgressRepository {
  final BookProgressRemoteDataSource _dataSource;

  BookProgressRepositoryImpl({required BookProgressRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<LessonProgress>> getProgressByClass(String classId) async {
    final models = await _dataSource.getProgressByClass(classId);
    return List<LessonProgress>.from(models);
  }

  @override
  Future<List<LessonProgress>> getProgressByClassAndSubject({
    required String classId,
    required String subjectId,
  }) async {
    final models = await _dataSource.getProgressByClassAndSubject(
      classId: classId,
      subjectId: subjectId,
    );
    return List<LessonProgress>.from(models);
  }

  @override
  Future<List<LessonProgress>> getProgressByStudent(String studentId) async {
    final models = await _dataSource.getProgressByStudent(studentId);
    return List<LessonProgress>.from(models);
  }

  @override
  Future<LessonProgress?> getProgressRecord({
    required String classId,
    required String subjectId,
    required String studentId,
  }) {
    return _dataSource.getProgressRecord(
      classId: classId,
      subjectId: subjectId,
      studentId: studentId,
    );
  }

  @override
  Future<void> saveProgress(LessonProgress progress) {
    return _dataSource.saveProgress(progress);
  }

  @override
  Future<void> deleteProgress(String docId) {
    return _dataSource.deleteProgress(docId);
  }

  @override
  Future<List<LessonProgress>> getStudentProgressStrict({
    required String classId,
    required String studentId,
    String? subjectId,
  }) async {
    final models = await _dataSource.getStudentProgressStrict(
      classId: classId,
      studentId: studentId,
      subjectId: subjectId,
    );
    return List<LessonProgress>.from(models);
  }
}

