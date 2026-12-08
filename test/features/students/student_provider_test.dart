import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_pending_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/approve_student_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';

class MockStudentRepository implements StudentRepository {
  final List<Student> students = [];
  bool shouldThrowFirebaseAuthException = false;
  String firebaseAuthErrorCode = 'email-already-in-use';
  bool shouldThrowGenericException = false;
  bool createWithAccountCalled = false;
  bool updateCalled = false;
  bool approveCalled = false;

  @override
  Future<List<Student>> getStudents() async {
    return List.from(students);
  }

  @override
  Future<List<Student>> getStudentsByClassId(String classId) async {
    return students.where((s) => s.classId == classId).toList();
  }

  @override
  Future<Student> getStudentById(String id) async {
    final matches = students.where((s) => s.id == id);
    if (matches.isEmpty) throw Exception('Student not found');
    return matches.first;
  }

  @override
  Future<void> addStudent(Student student) async {
    students.add(student);
  }

  @override
  Future<void> updateStudent(Student student) async {
    updateCalled = true;
    final idx = students.indexWhere((s) => s.id == student.id);
    if (idx != -1) {
      students[idx] = student;
    }
  }

  @override
  Future<void> deleteStudent(String id) async {
    students.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> createStudentWithAccount({
    required Student student,
    required String email,
    required String password,
  }) async {
    createWithAccountCalled = true;
    if (shouldThrowFirebaseAuthException) {
      throw FirebaseAuthException(code: firebaseAuthErrorCode);
    }
    if (shouldThrowGenericException) {
      throw Exception('Firestore commit failed');
    }
    students.add(student);
  }

  @override
  Future<List<Student>> getPendingStudents() async {
    return students.where((s) => s.accountStatus == 'pending').toList();
  }

  @override
  Future<void> approveStudentAccount({
    required Student student,
    required String password,
  }) async {
    approveCalled = true;
    if (shouldThrowFirebaseAuthException) {
      throw FirebaseAuthException(code: firebaseAuthErrorCode);
    }
    if (shouldThrowGenericException) {
      throw Exception('Firestore commit failed');
    }
    final idx = students.indexWhere((s) => s.id == student.id);
    if (idx != -1) {
      students[idx] = Student(
        id: student.id,
        name: student.name,
        fatherName: student.fatherName,
        rollNumber: student.rollNumber,
        classId: student.classId,
        phone: student.phone,
        address: student.address,
        isActive: student.isActive,
        createdAt: student.createdAt,
        email: student.email,
        authUid: 'mock_approved_uid',
        accountStatus: 'active',
        requestedByTeacherId: student.requestedByTeacherId,
      );
    }
  }
}

class _ErrorSimulatingStudentRepository implements StudentRepository {
  final Object errorToThrow;

  _ErrorSimulatingStudentRepository(this.errorToThrow);

  @override
  Future<List<Student>> getStudents() async => [];

  @override
  Future<List<Student>> getStudentsByClassId(String classId) async => [];

  @override
  Future<Student> getStudentById(String id) async => throw UnimplementedError();

  @override
  Future<void> addStudent(Student student) async {}

  @override
  Future<void> updateStudent(Student student) async {}

  @override
  Future<void> deleteStudent(String id) async {}

  @override
  Future<void> createStudentWithAccount({
    required Student student,
    required String email,
    required String password,
  }) async {
    throw errorToThrow;
  }

  @override
  Future<List<Student>> getPendingStudents() async => [];

  @override
  Future<void> approveStudentAccount({
    required Student student,
    required String password,
  }) async {
    throw errorToThrow;
  }
}

void main() {
  group('StudentProvider createStudentWithAccount & updateStudent Tests', () {
    late MockStudentRepository mockRepo;
    late StudentProvider studentProvider;

    setUp(() {
      mockRepo = MockStudentRepository();

      studentProvider = StudentProvider(
        getStudents: GetStudents(mockRepo),
        getStudentsByClassId: GetStudentsByClassId(mockRepo),
        addStudent: AddStudent(mockRepo),
        updateStudent: UpdateStudent(mockRepo),
        deleteStudent: DeleteStudent(mockRepo),
        createStudentWithAccount: CreateStudentWithAccount(mockRepo),
        getPendingStudents: GetPendingStudents(mockRepo),
        approveStudentAccount: ApproveStudentAccount(mockRepo),
      );
    });

    test('successfully creates student with account and refreshes list', () async {
      final newStudent = Student(
        id: 'student_123',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
      );

      final result = await studentProvider.createStudentWithAccount(
        student: newStudent,
        email: 'usman@madrasasoffa.org',
        password: 'password123',
      );

      expect(result, isTrue);
      expect(mockRepo.createWithAccountCalled, isTrue);
      expect(studentProvider.error, isNull);
      expect(studentProvider.students.length, 1);
      expect(studentProvider.students.first.name, 'Usman Ali');
    });

    test('handles FirebaseAuthException and sets error code', () async {
      mockRepo.shouldThrowFirebaseAuthException = true;
      mockRepo.firebaseAuthErrorCode = 'email-already-in-use';

      final newStudent = Student(
        id: 'student_123',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
      );

      final result = await studentProvider.createStudentWithAccount(
        student: newStudent,
        email: 'duplicate@madrasasoffa.org',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(studentProvider.error, equals('email-already-in-use'));
      expect(studentProvider.students.isEmpty, isTrue);
    });

    test('handles generic exception and sets error message', () async {
      mockRepo.shouldThrowGenericException = true;

      final newStudent = Student(
        id: 'student_123',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
      );

      final result = await studentProvider.createStudentWithAccount(
        student: newStudent,
        email: 'usman@madrasasoffa.org',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(studentProvider.error, contains('Firestore commit failed'));
      expect(studentProvider.students.isEmpty, isTrue);
    });

    test('handles definitive permission-denied failure and reports error code', () async {
      final newStudent = Student(
        id: 'student_perm_test',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
      );

      final permissionDeniedRepo = _ErrorSimulatingStudentRepository(
        Exception('permission-denied'),
      );
      final testProvider = StudentProvider(
        getStudents: GetStudents(permissionDeniedRepo),
        addStudent: AddStudent(permissionDeniedRepo),
        updateStudent: UpdateStudent(permissionDeniedRepo),
        deleteStudent: DeleteStudent(permissionDeniedRepo),
        createStudentWithAccount: CreateStudentWithAccount(permissionDeniedRepo),
      );

      final result = await testProvider.createStudentWithAccount(
        student: newStudent,
        email: 'usman@madrasasoffa.org',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(testProvider.error, equals('permission-denied'));
    });

    test('handles ambiguous commit failure and reports student-creation-uncertain', () async {
      final newStudent = Student(
        id: 'student_ambiguous_test',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
      );

      final uncertainRepo = _ErrorSimulatingStudentRepository(
        Exception('student-creation-uncertain'),
      );
      final testProvider = StudentProvider(
        getStudents: GetStudents(uncertainRepo),
        addStudent: AddStudent(uncertainRepo),
        updateStudent: UpdateStudent(uncertainRepo),
        deleteStudent: DeleteStudent(uncertainRepo),
        createStudentWithAccount: CreateStudentWithAccount(uncertainRepo),
      );

      final result = await testProvider.createStudentWithAccount(
        student: newStudent,
        email: 'usman@madrasasoffa.org',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(testProvider.error, equals('student-creation-uncertain'));
    });

    test('preserves existing editing behavior without creating auth account', () async {
      final existingStudent = Student(
        id: 'student_123',
        name: 'Usman Ali',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
        authUid: 'existing_uid',
        email: 'usman@madrasasoffa.org',
      );
      mockRepo.students.add(existingStudent);
      await studentProvider.fetchStudents();

      final updatedStudent = Student(
        id: 'student_123',
        name: 'Usman Ali Updated',
        fatherName: 'Tariq Ali',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: existingStudent.createdAt,
        authUid: 'existing_uid',
        email: 'usman@madrasasoffa.org',
      );

      final result = await studentProvider.updateStudent(updatedStudent);

      expect(result, isTrue);
      expect(mockRepo.updateCalled, isTrue);
      expect(mockRepo.createWithAccountCalled, isFalse);
      expect(studentProvider.students.first.name, equals('Usman Ali Updated'));
    });

    test('teacher adds student as pending academic profile without authUid', () async {
      final pendingStudent = Student(
        id: 'student_teacher_added',
        name: 'Bilal Ahmad',
        fatherName: 'Farooq Ahmad',
        classId: 'class_1',
        rollNumber: '105',
        createdAt: DateTime.now(),
        accountStatus: 'pending',
        requestedByTeacherId: 'teacher_naveed',
        email: 'bilal@madrasasoffa.org',
      );

      final result = await studentProvider.addStudent(pendingStudent);

      expect(result, isTrue);
      expect(studentProvider.students.length, 1);
      final added = studentProvider.students.first;
      expect(added.name, 'Bilal Ahmad');
      expect(added.accountStatus, 'pending');
      expect(added.authUid, isNull);
      expect(added.requestedByTeacherId, 'teacher_naveed');
    });

    test('fetchPendingStudents loads only pending accounts', () async {
      final activeStudent = Student(
        id: 'student_active',
        name: 'Active Student',
        fatherName: 'Father',
        classId: 'class_1',
        rollNumber: '101',
        createdAt: DateTime.now(),
        accountStatus: 'active',
      );
      final pendingStudent = Student(
        id: 'student_pending',
        name: 'Pending Student',
        fatherName: 'Father',
        classId: 'class_1',
        rollNumber: '102',
        createdAt: DateTime.now(),
        accountStatus: 'pending',
      );

      mockRepo.students.addAll([activeStudent, pendingStudent]);

      await studentProvider.fetchPendingStudents();

      expect(studentProvider.pendingStudents.length, 1);
      expect(studentProvider.pendingStudents.first.id, 'student_pending');
      expect(studentProvider.pendingStudents.first.name, 'Pending Student');
    });

    test('admin approves student: links authUid, marks active, and removes from pending list', () async {
      final pendingStudent = Student(
        id: 'student_pending_1',
        name: 'Zayd Khan',
        fatherName: 'Imran Khan',
        classId: 'class_1',
        rollNumber: '103',
        createdAt: DateTime.now(),
        accountStatus: 'pending',
        requestedByTeacherId: 'teacher_naveed',
        email: 'zayd@madrasasoffa.org',
      );

      mockRepo.students.add(pendingStudent);
      await studentProvider.fetchStudents();
      await studentProvider.fetchPendingStudents();

      expect(studentProvider.pendingStudents.length, 1);

      final success = await studentProvider.approveStudentAccount(
        student: pendingStudent,
        password: 'initialPass123',
      );

      expect(success, isTrue);
      expect(mockRepo.approveCalled, isTrue);
      expect(studentProvider.pendingStudents.isEmpty, isTrue);

      final approvedInRepo = mockRepo.students.firstWhere((s) => s.id == 'student_pending_1');
      expect(approvedInRepo.accountStatus, 'active');
      expect(approvedInRepo.authUid, 'mock_approved_uid');
      // Verify existing student profile was preserved (not duplicated)
      expect(mockRepo.students.length, 1);
    });

    test('admin approval handles FirebaseAuthException correctly', () async {
      mockRepo.shouldThrowFirebaseAuthException = true;
      mockRepo.firebaseAuthErrorCode = 'email-already-in-use';

      final pendingStudent = Student(
        id: 'student_dup',
        name: 'Duplicate Student',
        fatherName: 'Father',
        classId: 'class_1',
        rollNumber: '104',
        createdAt: DateTime.now(),
        accountStatus: 'pending',
        email: 'existing@madrasasoffa.org',
      );

      final success = await studentProvider.approveStudentAccount(
        student: pendingStudent,
        password: 'password123',
      );

      expect(success, isFalse);
      expect(studentProvider.error, 'email-already-in-use');
    });
  });
}
