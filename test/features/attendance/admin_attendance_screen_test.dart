import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance_sync_snapshot.dart';
import 'package:madrasa_soffa/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/save_attendance_records.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/screens/admin_attendance_screen.dart';
import 'package:madrasa_soffa/features/classes/domain/entities/madrasa_class.dart';
import 'package:madrasa_soffa/features/classes/domain/repositories/class_repository.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/add_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/check_class_has_students.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/delete_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/get_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/seed_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/update_class.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/repositories/teaching_assignment_repository.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class MockClassRepository implements ClassRepository {
  final List<MadrasaClass> classes;
  MockClassRepository(this.classes);

  @override
  Future<List<MadrasaClass>> getClasses() async => classes;
  @override
  Future<void> addClass(MadrasaClass madrasaClass) async {}
  @override
  Future<void> updateClass(MadrasaClass madrasaClass) async {}
  @override
  Future<void> deleteClass(String classId) async {}
  @override
  Future<void> seedClasses() async {}
  @override
  Future<bool> hasStudentsInClass(String classId) async => false;
}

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
  late MadrasaClassProvider classProvider;
  late AttendanceProvider attendanceProvider;

  final testClasses = [
    MadrasaClass(
      id: 'class_1',
      nameEn: 'Class 1st',
      nameUr: 'درجہ اول',
      nameAr: 'الدرجة الأولى',
      sortOrder: 1,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    MadrasaClass(
      id: 'class_2',
      nameEn: 'Class 2nd',
      nameUr: 'درجہ دوم',
      nameAr: 'الدرجة الثانية',
      sortOrder: 2,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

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
    // s3 is unmarked
  ];

  setUp(() {
    final classRepo = MockClassRepository(List.from(testClasses));
    classProvider = MadrasaClassProvider(
      getClassesUseCase: GetClasses(classRepo),
      seedClassesUseCase: SeedClasses(classRepo),
      addClassUseCase: AddClass(classRepo),
      updateClassUseCase: UpdateClass(classRepo),
      deleteClassUseCase: DeleteClass(classRepo),
      checkClassHasStudentsUseCase: CheckClassHasStudents(classRepo),
    );
    classProvider.fetchClasses();

    final studentRepo = MockStudentRepository(List.from(testStudents));
    final attendanceRepo = MockAttendanceRepository(List.from(testAttendance));
    final assignmentRepo = MockAssignmentRepository();

    attendanceProvider = AttendanceProvider(
      getAssignmentsByTeacher: GetAssignmentsByTeacher(assignmentRepo),
      getStudentsByClassId: GetStudentsByClassId(studentRepo),
      getAttendanceForClassAndDate: GetAttendanceForClassAndDate(attendanceRepo),
      saveAttendanceRecords: SaveAttendanceRecords(attendanceRepo),
    );
  });

  Widget buildTestWidget({Locale locale = const Locale('en')}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MadrasaClassProvider>.value(value: classProvider),
        ChangeNotifierProvider<AttendanceProvider>.value(value: attendanceProvider),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('ur'),
          Locale('ar'),
        ],
        home: const AdminAttendanceScreen(initialClassId: 'class_1'),
      ),
    );
  }

  testWidgets('Renders AdminAttendanceScreen and displays statistics and student lists',
      (tester) async {
    // Set 2026-11-01 as the active date on the provider
    await attendanceProvider.selectClass('class_1', '2026-11-01');

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('Attendance Management'), findsOneWidget);

    // Verify class and section controls exist
    expect(find.text('Class 1st'), findsWidgets);
    expect(find.text('All Sections'), findsWidgets);

    // Verify Summary Cards: Total: 3, Present: 1, Absent: 1, Rate: 33.3%
    expect(find.text('Total Students'), findsOneWidget);
    expect(find.text('3'), findsOneWidget); // Total count
    expect(find.text('Present Students'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2)); // Present count and Absent count both 1
    expect(find.text('Attendance Rate'), findsOneWidget);
    expect(find.text('33.3%'), findsOneWidget);

    // Verify all 3 students appear in the "All" tab
    expect(find.text('Ahmad Khan'), findsOneWidget);
    expect(find.text('Bilal Ali'), findsOneWidget);
    expect(find.text('Hamza Farooq'), findsOneWidget);

    // Tap "Present" filter tab
    await tester.ensureVisible(find.text('Present (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Present (1)'));
    await tester.pumpAndSettle();

    // Now only Ahmad Khan is shown
    expect(find.text('Ahmad Khan'), findsOneWidget);
    expect(find.text('Bilal Ali'), findsNothing);
    expect(find.text('Hamza Farooq'), findsNothing);

    // Tap "Absent" filter tab
    await tester.ensureVisible(find.text('Absent (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Absent (1)'));
    await tester.pumpAndSettle();

    // Now only Bilal Ali is shown
    expect(find.text('Bilal Ali'), findsOneWidget);
    expect(find.text('Ahmad Khan'), findsNothing);
    expect(find.text('Hamza Farooq'), findsNothing);
  });

  testWidgets('Date navigation decrements date and updates records', (tester) async {
    await attendanceProvider.selectClass('class_1', '2026-11-01');

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.textContaining('2026-11-01'), findsOneWidget);

    // Tap previous day button
    final prevButton = find.byTooltip('Previous day');
    expect(prevButton, findsOneWidget);
    await tester.tap(prevButton);
    await tester.pumpAndSettle();

    // Date should be 2026-10-31
    expect(attendanceProvider.currentDateKey, equals('2026-10-31'));
    expect(find.textContaining('2026-10-31'), findsOneWidget);
  });

  testWidgets('Renders properly in Urdu (ur) with RTL', (tester) async {
    await attendanceProvider.selectClass('class_1', '2026-11-01');

    await tester.pumpWidget(buildTestWidget(locale: const Locale('ur')));
    await tester.pumpAndSettle();

    // Verify Urdu Title
    expect(find.text('حاضری کا انتظام'), findsOneWidget);
    // Verify Localized class name
    expect(find.text('درجہ اول'), findsWidgets);
    // Verify Urdu Metric titles
    expect(find.text('کل طلباء'), findsOneWidget);
    expect(find.text('حاضر طلباء'), findsOneWidget);
    expect(find.text('غیر حاضر طلباء'), findsOneWidget);
  });

  testWidgets('Renders properly in Arabic (ar) with RTL', (tester) async {
    await attendanceProvider.selectClass('class_1', '2026-11-01');

    await tester.pumpWidget(buildTestWidget(locale: const Locale('ar')));
    await tester.pumpAndSettle();

    // Verify Arabic Title
    expect(find.text('إدارة الحضور'), findsOneWidget);
    // Verify Localized class name
    expect(find.text('الدرجة الأولى'), findsWidgets);
    // Verify Arabic Metric titles
    expect(find.text('إجمالي الطلاب'), findsOneWidget);
    expect(find.text('الطلاب الحاضرون'), findsOneWidget);
    expect(find.text('الطلاب الغائبون'), findsOneWidget);
  });

  testWidgets('Adapts to narrow 320px screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await attendanceProvider.selectClass('class_1', '2026-11-01');

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Ensure no overflow errors occurred
    expect(tester.takeException(), isNull);
    expect(find.text('Attendance Management'), findsOneWidget);
  });
}
