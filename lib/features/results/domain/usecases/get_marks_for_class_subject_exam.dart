import '../entities/mark.dart';
import '../repositories/marks_repository.dart';

class GetMarksForClassSubjectExam {
  final MarksRepository repository;

  GetMarksForClassSubjectExam(this.repository);

  Future<List<Mark>> execute({
    required String classId,
    required String subjectId,
    required String examId,
  }) async {
    return await repository.getMarksForClassSubjectExam(
      classId: classId,
      subjectId: subjectId,
      examId: examId,
    );
  }
}
