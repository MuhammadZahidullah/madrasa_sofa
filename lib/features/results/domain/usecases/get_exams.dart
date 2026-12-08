import '../entities/exam.dart';
import '../repositories/exam_repository.dart';

class GetExams {
  final ExamRepository repository;

  GetExams(this.repository);

  Future<List<Exam>> execute({bool onlyActive = false}) async {
    return await repository.getExams(onlyActive: onlyActive);
  }
}
