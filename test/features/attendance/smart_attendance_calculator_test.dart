import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/services/smart_attendance_calculator.dart';
import 'package:madrasa_soffa/features/calendar/domain/entities/academic_calendar.dart';
import 'package:madrasa_soffa/features/calendar/domain/entities/academic_holiday.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';

void main() {
  group('SmartAttendanceCalculator', () {
    final tStudent1 = Student(
      id: 'student_1',
      name: 'Ahmed Ali',
      fatherName: 'Muhammad Ali',
      classId: 'class_1',
      rollNumber: '101',
      createdAt: DateTime(2026, 1, 1),
      institutionId: 'inst_1',
    );

    // Student enrolled midway through January
    final tStudentLateEnrolled = Student(
      id: 'student_late',
      name: 'Bilal Khan',
      fatherName: 'Tariq Khan',
      classId: 'class_1',
      rollNumber: '102',
      createdAt: DateTime(2026, 1, 15),
      institutionId: 'inst_1',
    );

    // Friday is weekly off-day; Holiday from Jan 5 to Jan 7 (3 days: Mon, Tue, Wed)
    final tCalendar = AcademicCalendar(
      id: 'cal_1',
      institutionId: 'inst_1',
      weeklyOffDays: const [DateTime.friday],
      holidays: [
        AcademicHoliday(
          id: 'h_1',
          title: 'Winter Break',
          startDate: DateTime(2026, 1, 5),
          endDate: DateTime(2026, 1, 7),
        ),
      ],
    );

    test('getWorkingDaysInRange excludes weekly off-days and holidays', () {
      // Jan 1 to Jan 10, 2026:
      // Jan 1: Thursday (working)
      // Jan 2: Friday (off-day)
      // Jan 3: Saturday (working)
      // Jan 4: Sunday (working)
      // Jan 5: Monday (holiday)
      // Jan 6: Tuesday (holiday)
      // Jan 7: Wednesday (holiday)
      // Jan 8: Thursday (working)
      // Jan 9: Friday (off-day)
      // Jan 10: Saturday (working)
      final workingDays = SmartAttendanceCalculator.getWorkingDaysInRange(
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 10),
        calendar: tCalendar,
        maxDate: DateTime(2026, 1, 31),
      );

      expect(workingDays.length, 5); // Jan 1, 3, 4, 8, 10
      expect(workingDays.map(SmartAttendanceCalculator.formatDateKey), [
        '2026-01-01',
        '2026-01-03',
        '2026-01-04',
        '2026-01-08',
        '2026-01-10',
      ]);
    });

    test('Never counts future dates past maxDate as working days or Not Marked', () {
      // Current date is Jan 4, 2026
      final maxDate = DateTime(2026, 1, 4);

      final workingDays = SmartAttendanceCalculator.getWorkingDaysInRange(
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 10),
        calendar: tCalendar,
        maxDate: maxDate,
      );

      // Only Jan 1, 3, 4 (Jan 2 was Friday off; Jan 5-10 are after maxDate)
      expect(workingDays.length, 3);
      expect(workingDays.map(SmartAttendanceCalculator.formatDateKey), [
        '2026-01-01',
        '2026-01-03',
        '2026-01-04',
      ]);
    });

    test('Separates Attendance Percentage from Recording Completeness accurately', () {
      final maxDate = DateTime(2026, 1, 10);
      // Working days in range Jan 1..Jan 10 are: Jan 1, Jan 3, Jan 4, Jan 8, Jan 10 (5 days)
      final records = {
        '2026-01-01': Attendance(
          id: 'r_1',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-01',
          status: AttendanceStatus.present,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
        '2026-01-03': Attendance(
          id: 'r_2',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-03',
          status: AttendanceStatus.absent,
          createdAt: DateTime(2026, 1, 3),
          updatedAt: DateTime(2026, 1, 3),
        ),
        '2026-01-04': Attendance(
          id: 'r_3',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-04',
          status: AttendanceStatus.leave,
          createdAt: DateTime(2026, 1, 4),
          updatedAt: DateTime(2026, 1, 4),
        ),
        // Jan 8 and Jan 10 have NO records -> should be Not Marked!
      };

      final stats = SmartAttendanceCalculator.calculateStudentStats(
        student: tStudent1,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 10),
        studentRecordsByDateKey: records,
        calendar: tCalendar,
        maxDate: maxDate,
      );

      expect(stats.presentCount, 1);
      expect(stats.absentCount, 1);
      expect(stats.leaveCount, 1);
      expect(stats.notMarkedCount, 2); // Jan 8 and Jan 10
      expect(stats.totalRecordedDays, 3); // 1 + 1 + 1
      expect(stats.totalWorkingDays, 5); // 1 + 1 + 1 + 2

      // 1. Attendance Percentage = Present / (Present + Absent) * 100
      // 1 / (1 + 1) * 100 = 50.0%
      expect(stats.attendancePercentage, 50.0);
      expect(stats.attendancePercentageDisplay, '50.0%');

      // 2. Recording Completeness = (Present + Absent + Leave) / Eligible Working Days * 100
      // (1 + 1 + 1) / 5 * 100 = 60.0%
      expect(stats.recordingCompleteness, 60.0);
      expect(stats.recordingCompletenessDisplay, '60.0%');
    });

    test('Zero denominators return null (N/A) instead of misleading 100% or 0%', () {
      final maxDate = DateTime(2026, 1, 10);

      // Student has only Leave records (no Present, no Absent)
      final recordsOnlyLeave = {
        '2026-01-01': Attendance(
          id: 'r_leave',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-01',
          status: AttendanceStatus.leave,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      };

      final stats = SmartAttendanceCalculator.calculateStudentStats(
        student: tStudent1,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 1),
        studentRecordsByDateKey: recordsOnlyLeave,
        calendar: tCalendar,
        maxDate: maxDate,
      );

      // Present = 0, Absent = 0 -> Denominator is 0!
      // Must be null (N/A) rather than 0% or 100%
      expect(stats.attendancePercentage, isNull);
      expect(stats.attendancePercentageDisplay, 'N/A');

      // Recording Completeness: 1 recorded / 1 working day = 100%
      expect(stats.recordingCompleteness, 100.0);
      expect(stats.recordingCompletenessDisplay, '100.0%');

      // Student on vacation with 0 working days:
      final statsZeroWorking = SmartAttendanceCalculator.calculateStudentStats(
        student: tStudent1,
        startDate: DateTime(2026, 1, 5), // Jan 5 is holiday
        endDate: DateTime(2026, 1, 7),   // Jan 7 is holiday
        studentRecordsByDateKey: {},
        calendar: tCalendar,
        maxDate: maxDate,
      );

      expect(statsZeroWorking.totalWorkingDays, 0);
      expect(statsZeroWorking.attendancePercentage, isNull);
      expect(statsZeroWorking.attendancePercentageDisplay, 'N/A');
      expect(statsZeroWorking.recordingCompleteness, isNull);
      expect(statsZeroWorking.recordingCompletenessDisplay, 'N/A');
    });

    test('Current-day missing records are counted as Not Marked, not Absent', () {
      // Suppose today is Jan 3 (Saturday, a working day). No record marked yet.
      final todayDate = DateTime(2026, 1, 3);

      final stats = SmartAttendanceCalculator.calculateStudentStats(
        student: tStudent1,
        startDate: DateTime(2026, 1, 3),
        endDate: DateTime(2026, 1, 3),
        studentRecordsByDateKey: {},
        calendar: tCalendar,
        maxDate: todayDate,
      );

      // Must be Not Marked: 1, Absent: 0
      expect(stats.notMarkedCount, 1);
      expect(stats.absentCount, 0);
      expect(stats.presentCount, 0);
      expect(stats.totalRecordedDays, 0);
      expect(stats.attendancePercentage, isNull); // N/A
      expect(stats.attendancePercentageDisplay, 'N/A');
      expect(stats.recordingCompleteness, 0.0);
    });

    test('Does not count days before a student enrolled', () {
      final maxDate = DateTime(2026, 1, 20);

      // Student enrolled on Jan 15. Working days prior to Jan 15 must NOT count as Not Marked!
      final stats = SmartAttendanceCalculator.calculateStudentStats(
        student: tStudentLateEnrolled,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 20),
        studentRecordsByDateKey: {},
        calendar: tCalendar,
        maxDate: maxDate,
      );

      // Working days from Jan 15 to Jan 20:
      // Jan 15 (Thu - work), Jan 16 (Fri - off), Jan 17 (Sat - work),
      // Jan 18 (Sun - work), Jan 19 (Mon - work), Jan 20 (Tue - work) -> 5 working days
      expect(stats.notMarkedCount, 5);
      expect(stats.totalWorkingDays, 5);
      expect(stats.presentCount, 0);
      expect(stats.absentCount, 0);
      expect(stats.attendancePercentage, isNull); // N/A
      expect(stats.recordingCompleteness, 0.0);
    });

    test('Deduplicates duplicate records correctly taking latest updatedAt', () {
      final earlier = DateTime(2026, 1, 1, 8, 0);
      final later = DateTime(2026, 1, 1, 14, 0);

      final records = [
        Attendance(
          id: 'r_dup1',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-01',
          status: AttendanceStatus.absent,
          createdAt: earlier,
          updatedAt: earlier,
        ),
        Attendance(
          id: 'r_dup2',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-01',
          status: AttendanceStatus.present, // Teacher updated to present later
          createdAt: earlier,
          updatedAt: later,
        ),
      ];

      final deduped = SmartAttendanceCalculator.deduplicateRecords(records);
      expect(deduped['student_1']!['2026-01-01']!.status, AttendanceStatus.present);
    });

    test('Handles missing calendar configuration safely with Friday off default', () {
      final workingDays = SmartAttendanceCalculator.getWorkingDaysInRange(
        startDate: DateTime(2026, 1, 1), // Thursday
        endDate: DateTime(2026, 1, 3),   // Saturday (Friday is Jan 2)
        calendar: null, // missing calendar
        maxDate: DateTime(2026, 1, 31),
      );

      // Jan 1 (Thu - work), Jan 2 (Fri - off), Jan 3 (Sat - work) -> 2 days
      expect(workingDays.length, 2);
      expect(workingDays.map(SmartAttendanceCalculator.formatDateKey), [
        '2026-01-01',
        '2026-01-03',
      ]);
    });

    test('calculateClassStats separates Attendance % and Recording Completeness', () {
      final maxDate = DateTime(2026, 1, 10);
      final records = [
        Attendance(
          id: 'r_1',
          studentId: 'student_1',
          classId: 'class_1',
          teacherId: 'teacher_1',
          dateKey: '2026-01-01',
          status: AttendanceStatus.present,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      ];

      final classStats = SmartAttendanceCalculator.calculateClassStats(
        classId: 'class_1',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 10),
        students: [tStudent1],
        records: records,
        calendar: tCalendar,
        maxDate: maxDate,
      );

      expect(classStats.workingDaysCount, 5);
      expect(classStats.totalStudents, 1);
      expect(classStats.totalPresent, 1);
      expect(classStats.totalAbsent, 0);
      expect(classStats.totalLeave, 0);
      expect(classStats.totalNotMarked, 4); // 5 working days - 1 present

      // Attendance % = Present(1) / (Present(1) + Absent(0)) = 100.0%
      expect(classStats.overallAttendancePercentage, 100.0);
      expect(classStats.overallAttendancePercentageDisplay, '100.0%');

      // Recording Completeness = Recorded(1) / Eligible(5) = 20.0%
      expect(classStats.overallRecordingCompleteness, 20.0);
      expect(classStats.overallRecordingCompletenessDisplay, '20.0%');
    });
  });
}
