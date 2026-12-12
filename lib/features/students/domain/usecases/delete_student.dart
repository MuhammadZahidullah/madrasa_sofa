import '../repositories/student_repository.dart';

/// Soft-deletes a student: the account is deactivated on the server. The
/// profile and all attendance, marks and fee history are kept.
class DeleteStudent {
  final StudentRepository repository;

  DeleteStudent(this.repository);

  Future<void> execute(String id) async {
    return await repository.deleteStudent(id);
  }
}
