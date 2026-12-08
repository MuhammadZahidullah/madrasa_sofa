import '../entities/exam.dart';
import '../repositories/exam_repository.dart';

class UpdateExam {
  final ExamRepository repository;

  UpdateExam(this.repository);

  Future<void> execute(Exam exam) async {
    return await repository.updateExam(exam);
  }
}
