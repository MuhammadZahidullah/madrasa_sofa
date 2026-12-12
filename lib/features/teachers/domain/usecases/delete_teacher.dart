import '../repositories/teacher_repository.dart';

/// Soft-deletes a teacher: the account is deactivated on the server, which
/// also disables the teacher's class access and login. Teaching assignments
/// and all history are kept so the teacher can be reactivated later.
class DeleteTeacher {
  final TeacherRepository teacherRepository;

  DeleteTeacher(this.teacherRepository);

  Future<void> execute(String id) async {
    await teacherRepository.deleteTeacher(id);
  }
}
