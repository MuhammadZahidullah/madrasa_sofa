import '../entities/teacher.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';

abstract class TeacherRepository {
  Future<List<Teacher>> getTeachers();
  Future<Teacher?> getTeacherById(String id);
  Future<void> addTeacher(Teacher teacher);
  Future<void> updateTeacher(Teacher teacher);
  Future<void> deleteTeacher(String id);
  Future<void> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  });
}
