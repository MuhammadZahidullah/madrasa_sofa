import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance_sync_snapshot.dart';
import 'package:madrasa_soffa/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/save_attendance_records.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/repositories/teaching_assignment_repository.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';

class MockStudentRepository implements StudentRepository {
  final List<Student> students;
  MockStudentRepository(this.students);

  @override
  Future<List<Student>> getStudents() async => students;

  @override
  Future<List<Student>> getStudentsByClassId(String classId) async {
    return students.where((s) => s.classId == classId).toList();
  }

  @override
  Future<Student> getStudentById(String id) async =>
      students.firstWhere((s) => s.id == id);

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
  }) async {}

  @override
  Future<List<Student>> getPendingStudents() async => [];

  @override
  Future<void> approveStudentAccount({
    required Student student,
    required String password,
  }) async {}
}

class MockAttendanceRepository implements AttendanceRepository {
  List<Attendance> records;
  MockAttendanceRepository(this.records);

  @override
  Future<List<Attendance>> getAttendanceForClassAndDate(
      String classId, String dateKey) async {
    return records
        .where((r) => r.classId == classId && r.dateKey == dateKey)
        .toList();
  }

  @override
  Future<List<Attendance>> getAttendanceForStudent(String studentId) async {
    return records.where((r) => r.studentId == studentId).toList();
  }

  @override
  Future<bool> saveAttendanceRecords(List<Attendance> newRecords) async {
    for (var nr in newRecords) {
      records.removeWhere((r) => r.id == nr.id);
      records.add(nr);
    }
    return true;
  }

  @override
  Future<List<Attendance>> getAttendanceForDate(String dateKey) async =>
      records.where((r) => r.dateKey == dateKey).toList();

  @override
  Stream<AttendanceSyncSnapshot> streamAttendanceForClassAndDate(
      String classId, String dateKey) =>
      Stream.value(AttendanceSyncSnapshot(
        records: records.where((r) => r.classId == classId && r.dateKey == dateKey).toList(),
        hasPendingWrites: false,
        isFromCache: false,
      ));

  @override
  Future<List<Attendance>> getAttendanceForClassAndDateRange(
      String classId, String startDateKey, String endDateKey) async {
    return records
        .where((r) =>
            r.classId == classId &&
            r.dateKey.compareTo(startDateKey) >= 0 &&
            r.dateKey.compareTo(endDateKey) <= 0)
        .toList();
  }
}

class MockAssignmentRepository implements TeachingAssignmentRepository {
  @override
  Future<List<TeachingAssignment>> getAssignmentsByTeacher(String teacherId) async => [];

  @override
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignment> assignments) async {}

  @override
  Future<void> deleteAssignmentsByTeacher(String teacherId) async {}
}

void main() {
  group('AttendanceProvider Tests', () {
    late AttendanceProvider provider;
    late MockStudentRepository studentRepo;
    late MockAttendanceRepository attendanceRepo;
    late MockAssignmentRepository assignmentRepo;

    final testStudents = [
      Student(
        id: 's1',
        name: 'Ahmad Khan',
        fatherName: 'Tariq Khan',
        classId: 'class_1',
        rollNumber: '101',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      Student(
        id: 's2',
        name: 'Bilal Ali',
        fatherName: 'Muhammad Ali',
        classId: 'class_1',
        rollNumber: '102',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      Student(
        id: 's3',
        name: 'Hamza Farooq',
        fatherName: 'Farooq Ahmad',
        classId: 'class_1',
        rollNumber: '103',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      Student(
        id: 's4',
        name: 'Usman Ghani',
        fatherName: 'Ghani Rahman',
        classId: 'class_1',
        rollNumber: '104',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
      // Inactive student in class_1 should be excluded
      Student(
        id: 's5_inactive',
        name: 'Inactive Student',
        fatherName: 'Father',
        classId: 'class_1',
        rollNumber: '105',
        isActive: false,
        createdAt: DateTime(2026, 1, 1),
      ),
      // Student in another class
      Student(
        id: 's6',
        name: 'Zaid Class 2',
        fatherName: 'Father 2',
        classId: 'class_2',
        rollNumber: '201',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];

    final testAttendance = [
      Attendance(
        id: 'class_1_s1_2026-11-01',
        studentId: 's1',
        classId: 'class_1',
        teacherId: 'teacher_1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      Attendance(
        id: 'class_1_s2_2026-11-01',
        studentId: 's2',
        classId: 'class_1',
        teacherId: 'teacher_1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.absent,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      Attendance(
        id: 'class_1_s3_2026-11-01',
        studentId: 's3',
        classId: 'class_1',
        teacherId: 'teacher_1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.leave,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      // Note: s4 has NO record in testAttendance (Unmarked)
    ];

    setUp(() {
      studentRepo = MockStudentRepository(List.from(testStudents));
      attendanceRepo = MockAttendanceRepository(List.from(testAttendance));
      assignmentRepo = MockAssignmentRepository();

      provider = AttendanceProvider(
        getAssignmentsByTeacher: GetAssignmentsByTeacher(assignmentRepo),
        getStudentsByClassId: GetStudentsByClassId(studentRepo),
        getAttendanceForClassAndDate: GetAttendanceForClassAndDate(attendanceRepo),
        saveAttendanceRecords: SaveAttendanceRecords(attendanceRepo),
      );
    });

    test('selectClass loads active students and existing attendance accurately', () async {
      await provider.selectClass('class_1', '2026-11-01');

      expect(provider.hasLoaded, isTrue);
      expect(provider.selectedClassId, equals('class_1'));
      expect(provider.currentDateKey, equals('2026-11-01'));
      // Only active students in class_1 (s1, s2, s3, s4)
      expect(provider.students.length, equals(4));
      expect(provider.totalStudentsCount, equals(4));

      // Counts
      expect(provider.presentCount, equals(1));
      expect(provider.absentCount, equals(1));
      expect(provider.leaveCount, equals(1));
      expect(provider.unmarkedCount, equals(1));

      // Attendance percentage: 1 present out of 4 total = 25.0%
      expect(provider.attendancePercentage, equals(25.0));

      // Filtered lists
      expect(provider.presentStudents.map((s) => s.id), contains('s1'));
      expect(provider.absentStudents.map((s) => s.id), contains('s2'));
      expect(provider.leaveStudents.map((s) => s.id), contains('s3'));
      expect(provider.unmarkedStudents.map((s) => s.id), contains('s4'));

      // Missing records must NOT be counted as present
      expect(provider.presentStudents.any((s) => s.id == 's4'), isFalse);
      // Missing records must NOT be counted as absent without explicit mark
      expect(provider.absentStudents.any((s) => s.id == 's4'), isFalse);
    });

    test('changeDate updates dateKey and reloads historical records', () async {
      // First load 2026-11-01
      await provider.selectClass('class_1', '2026-11-01');
      expect(provider.presentCount, equals(1));

      // Change date to historical date with no attendance
      await provider.changeDate('2026-10-15');
      expect(provider.currentDateKey, equals('2026-10-15'));
      expect(provider.presentCount, equals(0));
      expect(provider.absentCount, equals(0));
      expect(provider.unmarkedCount, equals(4));
      expect(provider.attendancePercentage, equals(0.0));

      // Add record for 2026-10-15
      attendanceRepo.records.add(
        Attendance(
          id: 'class_1_s1_2026-10-15',
          studentId: 's1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-10-15',
          status: AttendanceStatus.present,
          createdAt: DateTime(2026, 10, 15),
          updatedAt: DateTime(2026, 10, 15),
        ),
      );
      attendanceRepo.records.add(
        Attendance(
          id: 'class_1_s2_2026-10-15',
          studentId: 's2',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-10-15',
          status: AttendanceStatus.present,
          createdAt: DateTime(2026, 10, 15),
          updatedAt: DateTime(2026, 10, 15),
        ),
      );

      // Reload
      await provider.changeDate('2026-10-15');
      expect(provider.presentCount, equals(2));
      expect(provider.attendancePercentage, equals(50.0));
    });

    test('clearSelection resets provider state', () async {
      await provider.selectClass('class_1', '2026-11-01');
      expect(provider.students.isNotEmpty, isTrue);

      provider.clearSelection();
      expect(provider.selectedClassId, isNull);
      expect(provider.students.isEmpty, isTrue);
      expect(provider.totalStudentsCount, equals(0));
      expect(provider.attendancePercentage, equals(0.0));
    });
  });
}
