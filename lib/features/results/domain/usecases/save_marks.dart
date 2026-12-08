import '../entities/mark.dart';
import '../repositories/marks_repository.dart';

class SaveMarks {
  final MarksRepository repository;

  SaveMarks(this.repository);

  Future<void> execute(List<Mark> marks) async {
    return await repository.saveMarks(marks);
  }
}
