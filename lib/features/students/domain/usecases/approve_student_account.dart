import '../entities/student.dart';
import '../repositories/student_repository.dart';

class ApproveStudentAccount {
  final StudentRepository repository;

  ApproveStudentAccount(this.repository);

  Future<void> execute({
    required Student student,
    required String password,
  }) {
    return repository.approveStudentAccount(
      student: student,
      password: password,
    );
  }
}
