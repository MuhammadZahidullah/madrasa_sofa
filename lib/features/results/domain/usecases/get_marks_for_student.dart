import '../entities/mark.dart';
import '../repositories/marks_repository.dart';

class GetMarksForStudent {
  final MarksRepository repository;

  GetMarksForStudent(this.repository);

  Future<List<Mark>> execute(String studentId) async {
    return await repository.getMarksForStudent(studentId);
  }
}
