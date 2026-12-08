import '../../domain/entities/exam.dart';
import '../../domain/repositories/exam_repository.dart';
import '../datasources/exam_remote_data_source.dart';
import '../models/exam_model.dart';

class ExamRepositoryImpl implements ExamRepository {
  final ExamRemoteDataSource remoteDataSource;

  ExamRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Exam>> getExams({bool onlyActive = false}) async {
    return await remoteDataSource.getExams(onlyActive: onlyActive);
  }

  @override
  Future<Exam?> getExamById(String id) async {
    return await remoteDataSource.getExamById(id);
  }

  @override
  Future<void> addExam(Exam exam) async {
    final model = exam is ExamModel ? exam : ExamModel.fromEntity(exam);
    await remoteDataSource.addExam(model);
  }

  @override
  Future<void> updateExam(Exam exam) async {
    final model = exam is ExamModel ? exam : ExamModel.fromEntity(exam);
    await remoteDataSource.updateExam(model);
  }

  @override
  Future<void> deleteExam(String id) async {
    await remoteDataSource.deleteExam(id);
  }
}
