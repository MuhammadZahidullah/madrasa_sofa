import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance_sync_snapshot.dart';
import 'package:madrasa_soffa/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date_range.dart';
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
  Future<List<Student>> getStudentsByClassId(String classId) async =>
      students.where((s) => s.classId == classId).toList();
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
  Future<List<Attendance>> getAttendanceForStudent(String studentId) async =>
      records.where((r) => r.studentId == studentId).toList();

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
  Future<bool> saveAttendanceRecords(List<Attendance> newRecords) async {
    for (var nr in newRecords) {
      records.removeWhere((r) => r.id == nr.id);
      records.add(nr);
    }
    return true;
  }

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
  final List<TeachingAssignment> assignments;
  MockAssignmentRepository(this.assignments);

  @override
  Future<List<TeachingAssignment>> getAssignmentsByTeacher(String teacherId) async =>
      assignments.where((a) => a.teacherId == teacherId).toList();
  @override
  Future<void> saveTeacherAssignments(String teacherId, List<TeachingAssignment> a) async {}
  @override
  Future<void> deleteAssignmentsByTeacher(String teacherId) async {}
}

void main() {
  group('Attendance Reports Tests', () {
    late AttendanceProvider provider;
    late MockStudentRepository studentRepo;
    late MockAttendanceRepository attendanceRepo;
    late MockAssignmentRepository assignmentRepo;

    final testStudents = [
      Student(
        id: 's1',
        name: 'Zaid Khan',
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
        id: 's4_unmarked',
        name: 'Late Entrant',
        fatherName: 'Father',
        classId: 'class_1',
        rollNumber: '104',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];

    // Attendance across November 2026
    // s1: 3 Present, 0 Absent, 0 Leave (on days 01, 02, 03)
    // s2: 1 Present, 2 Absent, 0 Leave (on days 01, 02, 03)
    // s3: 1 Present, 0 Absent, 1 Leave (on days 01, 02) -> Missing on day 03!
    // s4: 0 records across the entire month! (Missing all days)
    final testAttendance = [
      // Day 1
      Attendance(
        id: 'class_1_s1_2026-11-01',
        studentId: 's1',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      Attendance(
        id: 'class_1_s2_2026-11-01',
        studentId: 's2',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      Attendance(
        id: 'class_1_s3_2026-11-01',
        studentId: 's3',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-01',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
      ),
      // Day 2
      Attendance(
        id: 'class_1_s1_2026-11-02',
        studentId: 's1',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-02',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 2),
        updatedAt: DateTime(2026, 11, 2),
      ),
      Attendance(
        id: 'class_1_s2_2026-11-02',
        studentId: 's2',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-02',
        status: AttendanceStatus.absent,
        createdAt: DateTime(2026, 11, 2),
        updatedAt: DateTime(2026, 11, 2),
      ),
      Attendance(
        id: 'class_1_s3_2026-11-02',
        studentId: 's3',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-02',
        status: AttendanceStatus.leave,
        createdAt: DateTime(2026, 11, 2),
        updatedAt: DateTime(2026, 11, 2),
      ),
      // Day 3
      Attendance(
        id: 'class_1_s1_2026-11-03',
        studentId: 's1',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-03',
        status: AttendanceStatus.present,
        createdAt: DateTime(2026, 11, 3),
        updatedAt: DateTime(2026, 11, 3),
      ),
      Attendance(
        id: 'class_1_s2_2026-11-03',
        studentId: 's2',
        classId: 'class_1',
        teacherId: 't1',
        dateKey: '2026-11-03',
        status: AttendanceStatus.absent,
        createdAt: DateTime(2026, 11, 3),
        updatedAt: DateTime(2026, 11, 3),
      ),
      // Note: s3 is missing on Day 3!
      // s4 has NO records at all in November!
    ];

    final testAssignments = [
      TeachingAssignment(
        id: 'ta1',
        teacherId: 'teacher_1',
        classId: 'class_1',
        subjectId: 'sub_1',
        institutionId: 'inst_1',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    ];

    setUp(() {
      studentRepo = MockStudentRepository(List.from(testStudents));
      attendanceRepo = MockAttendanceRepository(List.from(testAttendance));
      assignmentRepo = MockAssignmentRepository(List.from(testAssignments));

      provider = AttendanceProvider(
        getAssignmentsByTeacher: GetAssignmentsByTeacher(assignmentRepo),
        getStudentsByClassId: GetStudentsByClassId(studentRepo),
        getAttendanceForClassAndDate: GetAttendanceForClassAndDate(attendanceRepo),
        saveAttendanceRecords: SaveAttendanceRecords(attendanceRepo),
        getAttendanceForClassAndDateRange:
            GetAttendanceForClassAndDateRange(attendanceRepo),
      );
    });

    test('Requirement 2 & 3: Monthly attendance summary loads correctly', () async {
      await provider.loadReportData(
        classId: 'class_1',
        timeframe: AttendanceReportTimeframe.monthly,
        year: 2026,
        month: 11,
      );

      expect(provider.reportTimeframe, equals(AttendanceReportTimeframe.monthly));
      expect(provider.reportYear, equals(2026));
      expect(provider.reportMonth, equals(11));
      expect(provider.reportTotalSessions, equals(3)); // 3 unique days recorded
      expect(provider.reportTotalPresent, equals(5)); // 3 (s1) + 1 (s2) + 1 (s3)
      expect(provider.reportTotalAbsent, equals(2)); // 0 (s1) + 2 (s2) + 0 (s3)
      expect(provider.reportTotalLeave, equals(1)); // 0 (s1) + 0 (s2) + 1 (s3)

      // Total marked = 5 present + 2 absent = 7 eligible sessions. 5/7 = 71.4%
      expect(provider.reportClassPercentage, equals(71.4));
    });

    test('Requirement 7: Missing attendance records do NOT count as absent', () async {
      await provider.loadReportData(
        classId: 'class_1',
        timeframe: AttendanceReportTimeframe.monthly,
        year: 2026,
        month: 11,
      );

      final s3Summary = provider.reportSummaries.firstWhere((s) => s.student.id == 's3');
      // s3 had 1 present, 1 leave, and day 3 was missing
      expect(s3Summary.presentCount, equals(1));
      expect(s3Summary.absentCount, equals(0),
          reason: 'Missing record on Day 3 must NOT be counted as absent');
      expect(s3Summary.leaveCount, equals(1));
      expect(s3Summary.percentage, equals(100.0),
          reason: '1 present / (1 present + 0 absent) = 100%');

      final s4Summary =
          provider.reportSummaries.firstWhere((s) => s.student.id == 's4_unmarked');
      // s4 had NO records for the entire month
      expect(s4Summary.presentCount, equals(0));
      expect(s4Summary.absentCount, equals(0),
          reason: 'Completely unrecorded student must have 0 absent count, NOT 3 absents');
      expect(s4Summary.leaveCount, equals(0));
      expect(s4Summary.percentage, equals(0.0));
    });

    test('Requirement 5: Sort highest attendance first by default and lowest first when toggled', () async {
      await provider.loadReportData(
        classId: 'class_1',
        timeframe: AttendanceReportTimeframe.monthly,
        year: 2026,
        month: 11,
      );

      // Default sort: highest first
      expect(provider.reportSortAscending, isFalse);
      final sorted = provider.filteredAndSortedSummaries;
      expect(sorted[0].percentage >= sorted[1].percentage, isTrue);
      expect(sorted.first.student.id, anyOf('s1', 's3')); // 100%
      expect(sorted.last.student.id, equals('s4_unmarked')); // 0%

      // Toggle sort: lowest first
      provider.toggleReportSortOrder();
      expect(provider.reportSortAscending, isTrue);
      final lowestFirst = provider.filteredAndSortedSummaries;
      expect(lowestFirst.first.percentage <= lowestFirst.last.percentage, isTrue);
      expect(lowestFirst.first.student.id, anyOf('s4_unmarked', 's2'));
    });

    test('Requirement 4: Search students by name or roll number', () async {
      await provider.loadReportData(
        classId: 'class_1',
        timeframe: AttendanceReportTimeframe.monthly,
        year: 2026,
        month: 11,
      );

      // Search by name
      provider.setReportSearchQuery('Hamza');
      var results = provider.filteredAndSortedSummaries;
      expect(results.length, equals(1));
      expect(results.first.student.name, equals('Hamza Farooq'));

      // Search by roll number
      provider.setReportSearchQuery('102');
      results = provider.filteredAndSortedSummaries;
      expect(results.length, equals(1));
      expect(results.first.student.name, equals('Bilal Ali'));

      // Empty search restores all active students
      provider.setReportSearchQuery('');
      results = provider.filteredAndSortedSummaries;
      expect(results.length, equals(4));
    });

    test('Requirement 6: Teachers see only assigned classes', () async {
      await provider.initForTeacher('teacher_1');
      expect(provider.authorizedClassIds, contains('class_1'));
      expect(provider.authorizedClassIds, isNot(contains('class_unauthorized')));
    });
  });
}
