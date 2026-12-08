import '../../domain/entities/mark.dart';
import '../../domain/repositories/marks_repository.dart';
import '../datasources/marks_remote_data_source.dart';
import '../models/mark_model.dart';

class MarksRepositoryImpl implements MarksRepository {
  final MarksRemoteDataSource remoteDataSource;

  MarksRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Mark>> getMarksForClassSubjectExam({
    required String classId,
    required String subjectId,
    required String examId,
  }) async {
    return await remoteDataSource.getMarksForClassSubjectExam(
      classId: classId,
      subjectId: subjectId,
      examId: examId,
    );
  }

  @override
  Future<List<Mark>> getMarksForStudent(String studentId) async {
    return await remoteDataSource.getMarksForStudent(studentId);
  }

  @override
  Future<List<Mark>> getMarksForClassAndExam({
    required String classId,
    required String examId,
  }) async {
    return await remoteDataSource.getMarksForClassAndExam(
      classId: classId,
      examId: examId,
    );
  }

  @override
  Future<void> saveMarks(List<Mark> marks) async {
    final models = marks
        .map((m) => m is MarkModel ? m : MarkModel.fromEntity(m))
        .toList();
    await remoteDataSource.saveMarks(models);
  }
}
