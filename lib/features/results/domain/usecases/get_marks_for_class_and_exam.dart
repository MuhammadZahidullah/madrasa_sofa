import '../entities/mark.dart';
import '../repositories/marks_repository.dart';

class GetMarksForClassAndExam {
  final MarksRepository repository;

  GetMarksForClassAndExam(this.repository);

  Future<List<Mark>> execute({
    required String classId,
    required String examId,
  }) async {
    return await repository.getMarksForClassAndExam(
      classId: classId,
      examId: examId,
    );
  }
}
