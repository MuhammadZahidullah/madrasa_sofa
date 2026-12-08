import '../entities/student.dart';
import '../repositories/student_repository.dart';

class CreateStudentWithAccount {
  final StudentRepository repository;

  CreateStudentWithAccount(this.repository);

  Future<void> execute({
    required Student student,
    required String email,
    required String password,
  }) {
    return repository.createStudentWithAccount(
      student: student,
      email: email,
      password: password,
    );
  }
}
