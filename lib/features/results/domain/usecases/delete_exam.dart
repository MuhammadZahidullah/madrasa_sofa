import '../repositories/exam_repository.dart';

class DeleteExam {
  final ExamRepository repository;

  DeleteExam(this.repository);

  Future<void> execute(String id) async {
    return await repository.deleteExam(id);
  }
}
