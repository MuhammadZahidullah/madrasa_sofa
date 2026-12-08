import '../entities/teacher.dart';
import '../repositories/teacher_repository.dart';

class GetTeacherById {
  final TeacherRepository repository;

  GetTeacherById(this.repository);

  Future<Teacher?> execute(String id) async {
    return await repository.getTeacherById(id);
  }
}
