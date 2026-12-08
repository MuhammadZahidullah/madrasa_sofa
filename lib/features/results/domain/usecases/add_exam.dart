import '../entities/exam.dart';
import '../repositories/exam_repository.dart';

class AddExam {
  final ExamRepository repository;

  AddExam(this.repository);

  Future<void> execute(Exam exam) async {
    return await repository.addExam(exam);
  }
}
