import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:madrasa_soffa/features/teachers/domain/entities/teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/repositories/teacher_repository.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teachers.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/add_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/update_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/delete_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/create_teacher_with_account.dart';
import 'package:madrasa_soffa/features/teachers/presentation/providers/teacher_provider.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/repositories/teaching_assignment_repository.dart';

class MockTeacherRepository implements TeacherRepository {
  final List<Teacher> teachers = [];
  bool shouldThrowFirebaseAuthException = false;
  String firebaseAuthErrorCode = 'email-already-in-use';
  bool shouldThrowGenericException = false;

  @override
  Future<List<Teacher>> getTeachers() async {
    return List.from(teachers);
  }

  @override
  Future<Teacher?> getTeacherById(String id) async {
    final matches = teachers.where((t) => t.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }

  @override
  Future<void> addTeacher(Teacher teacher) async {
    teachers.add(teacher);
  }

  @override
  Future<void> updateTeacher(Teacher teacher) async {
    final idx = teachers.indexWhere((t) => t.id == teacher.id);
    if (idx != -1) {
      teachers[idx] = teacher;
    }
  }

  @override
  Future<void> deleteTeacher(String id) async {
    teachers.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) async {
    if (shouldThrowFirebaseAuthException) {
      throw FirebaseAuthException(code: firebaseAuthErrorCode);
    }
    if (shouldThrowGenericException) {
      throw Exception('Firestore commit failed');
    }
    teachers.add(teacher);
  }
}

class MockTeachingAssignmentRepository implements TeachingAssignmentRepository {
  @override
  Future<List<TeachingAssignment>> getAssignmentsByTeacher(String teacherId) async => [];

  @override
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignment> assignments) async {}

  @override
  Future<void> deleteAssignmentsByTeacher(String teacherId) async {}
}

void main() {
  group('TeacherProvider createTeacherWithAccount Tests', () {
    late MockTeacherRepository mockTeacherRepo;
    late MockTeachingAssignmentRepository mockAssignmentRepo;
    late TeacherProvider teacherProvider;

    setUp(() {
      mockTeacherRepo = MockTeacherRepository();
      mockAssignmentRepo = MockTeachingAssignmentRepository();

      teacherProvider = TeacherProvider(
        getTeachers: GetTeachers(mockTeacherRepo),
        addTeacher: AddTeacher(mockTeacherRepo),
        updateTeacher: UpdateTeacher(mockTeacherRepo),
        deleteTeacher: DeleteTeacher(mockTeacherRepo, mockAssignmentRepo),
        createTeacherWithAccount: CreateTeacherWithAccount(mockTeacherRepo),
      );
    });

    test('successfully creates teacher with account and refreshes list', () async {
      final newTeacher = Teacher(
        id: 'teacher_123',
        name: 'Ahmad Khan',
        fatherName: 'Muhammad Khan',
        assignedClassIds: [],
        createdAt: DateTime.now(),
      );

      final assignments = [
        TeachingAssignment(
          id: 'a1',
          teacherId: 'teacher_123',
          classId: 'class_1',
          subjectId: 'sub_1',
          createdAt: DateTime.now(),
        ),
      ];

      final result = await teacherProvider.createTeacherWithAccount(
        teacher: newTeacher,
        email: 'ahmad@madrasasoffa.org',
        password: 'password123',
        assignments: assignments,
      );

      expect(result, isTrue);
      expect(teacherProvider.error, isNull);
      expect(teacherProvider.teachers.length, 1);
      expect(teacherProvider.teachers.first.name, 'Ahmad Khan');
    });

    test('handles FirebaseAuthException and sets error code', () async {
      mockTeacherRepo.shouldThrowFirebaseAuthException = true;
      mockTeacherRepo.firebaseAuthErrorCode = 'email-already-in-use';

      final newTeacher = Teacher(
        id: 'teacher_123',
        name: 'Ahmad Khan',
        fatherName: 'Muhammad Khan',
        assignedClassIds: [],
        createdAt: DateTime.now(),
      );

      final result = await teacherProvider.createTeacherWithAccount(
        teacher: newTeacher,
        email: 'duplicate@madrasasoffa.org',
        password: 'password123',
        assignments: [],
      );

      expect(result, isFalse);
      expect(teacherProvider.error, equals('email-already-in-use'));
      expect(teacherProvider.teachers.isEmpty, isTrue);
    });

    test('handles generic exception and sets error message', () async {
      mockTeacherRepo.shouldThrowGenericException = true;

      final newTeacher = Teacher(
        id: 'teacher_123',
        name: 'Ahmad Khan',
        fatherName: 'Muhammad Khan',
        assignedClassIds: [],
        createdAt: DateTime.now(),
      );

      final result = await teacherProvider.createTeacherWithAccount(
        teacher: newTeacher,
        email: 'ahmad@madrasasoffa.org',
        password: 'password123',
        assignments: [],
      );

      expect(result, isFalse);
      expect(teacherProvider.error, contains('Firestore commit failed'));
      expect(teacherProvider.teachers.isEmpty, isTrue);
    });

    test('handles definitive permission-denied failure and reports error code', () async {
      mockTeacherRepo.shouldThrowFirebaseAuthException = false;
      mockTeacherRepo.shouldThrowGenericException = false;

      // Simulate a definitive permission-denied error reported from data layer
      final newTeacher = Teacher(
        id: 'teacher_perm_test',
        name: 'Ahmad Khan',
        fatherName: 'Muhammad Khan',
        assignedClassIds: [],
        createdAt: DateTime.now(),
      );

      // Create a repo that throws permission-denied
      final permissionDeniedRepo = _ErrorSimulatingTeacherRepository(
        Exception('permission-denied'),
      );
      final testProvider = TeacherProvider(
        getTeachers: GetTeachers(permissionDeniedRepo),
        addTeacher: AddTeacher(permissionDeniedRepo),
        updateTeacher: UpdateTeacher(permissionDeniedRepo),
        deleteTeacher: DeleteTeacher(permissionDeniedRepo, mockAssignmentRepo),
        createTeacherWithAccount: CreateTeacherWithAccount(permissionDeniedRepo),
      );

      final result = await testProvider.createTeacherWithAccount(
        teacher: newTeacher,
        email: 'ahmad@madrasasoffa.org',
        password: 'password123',
        assignments: [],
      );

      expect(result, isFalse);
      expect(testProvider.error, equals('permission-denied'));
    });

    test('handles ambiguous commit failure and reports teacher-creation-uncertain', () async {
      final newTeacher = Teacher(
        id: 'teacher_ambiguous_test',
        name: 'Ahmad Khan',
        fatherName: 'Muhammad Khan',
        assignedClassIds: [],
        createdAt: DateTime.now(),
      );

      final uncertainRepo = _ErrorSimulatingTeacherRepository(
        Exception('teacher-creation-uncertain'),
      );
      final testProvider = TeacherProvider(
        getTeachers: GetTeachers(uncertainRepo),
        addTeacher: AddTeacher(uncertainRepo),
        updateTeacher: UpdateTeacher(uncertainRepo),
        deleteTeacher: DeleteTeacher(uncertainRepo, mockAssignmentRepo),
        createTeacherWithAccount: CreateTeacherWithAccount(uncertainRepo),
      );

      final result = await testProvider.createTeacherWithAccount(
        teacher: newTeacher,
        email: 'ahmad@madrasasoffa.org',
        password: 'password123',
        assignments: [],
      );

      expect(result, isFalse);
      expect(testProvider.error, equals('teacher-creation-uncertain'));
    });
  });
}

class _ErrorSimulatingTeacherRepository implements TeacherRepository {
  final Object errorToThrow;

  _ErrorSimulatingTeacherRepository(this.errorToThrow);

  @override
  Future<List<Teacher>> getTeachers() async => [];

  @override
  Future<Teacher?> getTeacherById(String id) async => null;

  @override
  Future<void> addTeacher(Teacher teacher) async {}

  @override
  Future<void> updateTeacher(Teacher teacher) async {}

  @override
  Future<void> deleteTeacher(String id) async {}

  @override
  Future<void> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) async {
    throw errorToThrow;
  }
}
