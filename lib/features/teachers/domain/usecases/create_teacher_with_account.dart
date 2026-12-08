import '../entities/teacher.dart';
import '../repositories/teacher_repository.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';

class CreateTeacherWithAccount {
  final TeacherRepository repository;

  CreateTeacherWithAccount(this.repository);

  Future<void> execute({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) {
    return repository.createTeacherWithAccount(
      teacher: teacher,
      email: email,
      password: password,
      assignments: assignments,
    );
  }
}
