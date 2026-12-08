import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetPendingStudents {
  final StudentRepository repository;

  GetPendingStudents(this.repository);

  Future<List<Student>> execute() {
    return repository.getPendingStudents();
  }
}
