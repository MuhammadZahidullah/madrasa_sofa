import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/providers/attendance_provider.dart' as legacy_attendance;
import 'package:madrasa_soffa/providers/class_provider.dart';
import 'package:madrasa_soffa/providers/fee_provider.dart';
import 'package:madrasa_soffa/providers/student_provider.dart' as legacy;
import 'package:madrasa_soffa/providers/teacher_provider.dart' as legacy_teacher;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:madrasa_soffa/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:madrasa_soffa/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/stream_attendance_for_class_and_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/save_attendance_records.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/attendance_provider.dart' as new_attendance;
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/change_password.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/data/repositories/account_management_repository_impl.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/set_account_active_status.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/permanently_delete_account.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/request_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/process_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/watch_pending_deletion_requests.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/account_deletion_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/screens/auth_wrapper.dart';
import 'package:madrasa_soffa/features/students/data/datasources/student_remote_data_source.dart';
import 'package:madrasa_soffa/features/students/data/repositories/student_repository_impl.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_pending_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/approve_student_account.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/classes/data/datasources/class_remote_data_source.dart';
import 'package:madrasa_soffa/features/classes/data/repositories/class_repository_impl.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/get_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/seed_classes.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/add_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/update_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/delete_class.dart';
import 'package:madrasa_soffa/features/classes/domain/usecases/check_class_has_students.dart';
import 'package:madrasa_soffa/features/classes/presentation/providers/madrasa_class_provider.dart';
import 'package:madrasa_soffa/features/teachers/data/datasources/teacher_remote_data_source.dart';
import 'package:madrasa_soffa/features/teachers/data/repositories/teacher_repository_impl.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teachers.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teacher_by_id.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/add_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/update_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/delete_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/create_teacher_with_account.dart';
import 'package:madrasa_soffa/features/teachers/presentation/providers/teacher_provider.dart';
import 'package:madrasa_soffa/features/subjects/data/datasources/subject_remote_data_source.dart';
import 'package:madrasa_soffa/features/subjects/data/repositories/subject_repository_impl.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/get_subjects.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/add_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/update_subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/delete_subject.dart';
import 'package:madrasa_soffa/features/subjects/presentation/providers/subject_provider.dart';
import 'package:madrasa_soffa/features/teaching_assignments/data/datasources/teaching_assignment_remote_data_source.dart';
import 'package:madrasa_soffa/features/teaching_assignments/data/repositories/teaching_assignment_repository_impl.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/save_teacher_assignments.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/backfill_teacher_class_access.dart';
import 'package:madrasa_soffa/features/teaching_assignments/presentation/providers/teaching_assignment_provider.dart';
import 'package:madrasa_soffa/features/results/data/datasources/exam_remote_data_source.dart';
import 'package:madrasa_soffa/features/results/data/datasources/marks_remote_data_source.dart';
import 'package:madrasa_soffa/features/results/data/repositories/exam_repository_impl.dart';
import 'package:madrasa_soffa/features/results/data/repositories/marks_repository_impl.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_exams.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/add_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/update_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/delete_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_subject_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_student.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/get_marks_for_class_and_exam.dart';
import 'package:madrasa_soffa/features/results/domain/usecases/save_marks.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/exam_provider.dart';
import 'package:madrasa_soffa/features/results/presentation/providers/marks_provider.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_date.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_student.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date_range.dart';
import 'package:madrasa_soffa/features/fees/data/datasources/fee_remote_data_source.dart';
import 'package:madrasa_soffa/features/fees/data/repositories/fee_repository_impl.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/student_fee_report_provider.dart';
import 'package:madrasa_soffa/features/books/data/datasources/book_progress_remote_data_source.dart';
import 'package:madrasa_soffa/features/books/data/repositories/book_progress_repository_impl.dart';
import 'package:madrasa_soffa/features/books/domain/usecases/get_student_progress_strict.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/student_book_progress_report_provider.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/book_progress_provider.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/institutions/data/datasources/institution_remote_data_source.dart';
import 'package:madrasa_soffa/features/institutions/data/repositories/institution_repository_impl.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institutions.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institution_by_id.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/student_attendance_report_provider.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/add_institution.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/create_institution_admin.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/update_institution_status.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/update_institution_approval_status.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/submit_institution_request.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institution_requests.dart';
import 'package:madrasa_soffa/features/calendar/data/datasources/calendar_remote_data_source.dart';
import 'package:madrasa_soffa/features/calendar/data/repositories/calendar_repository_impl.dart';
import 'package:madrasa_soffa/features/calendar/presentation/providers/calendar_provider.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/approve_institution_request.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/reject_institution_request.dart';
import 'package:madrasa_soffa/features/institutions/presentation/providers/institution_provider.dart';
import 'package:madrasa_soffa/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(
          create: (_) => legacy.StudentProvider()..loadStudents(),
        ),
        ChangeNotifierProvider(create: (_) => ClassProvider()..loadClasses()),
        ChangeNotifierProvider(
          create: (_) => legacy_teacher.TeacherProvider()..loadTeachers(),
        ),
        ChangeNotifierProvider(
          create: (_) => legacy_attendance.AttendanceProvider()..loadAttendance(),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final remoteDataSource = AuthRemoteDataSource();
            final authRepository = AuthRepositoryImpl(remoteDataSource);
            final loginUser = LoginUser(authRepository);
            final logoutUser = LogoutUser(authRepository);
            final getCurrentUser = GetCurrentUser(authRepository);
            final changePassword = ChangePassword(authRepository);

            final teacherRemoteDataSource = TeacherRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
            );
            final teacherRepository = TeacherRepositoryImpl(
              remoteDataSource: teacherRemoteDataSource,
            );
            final getTeacherById = GetTeacherById(teacherRepository);

            return AuthProvider(
              loginUser: loginUser,
              logoutUser: logoutUser,
              getCurrentUser: getCurrentUser,
              changePassword: changePassword,
              getTeacherById: getTeacherById,
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final accountRepository = AccountManagementRepositoryImpl(
              remoteDataSource: AccountManagementRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
              ),
            );
            return AccountDeletionProvider(
              requestAccountDeletion: RequestAccountDeletion(accountRepository),
              processAccountDeletion: ProcessAccountDeletion(accountRepository),
              watchPendingDeletionRequests:
                  WatchPendingDeletionRequests(accountRepository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final studentRemote = StudentRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final studentRepo = StudentRepositoryImpl(
              remoteDataSource: studentRemote,
            );
            final getStudentsByClassId = GetStudentsByClassId(studentRepo);

            final assignmentRemote = TeachingAssignmentRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final assignmentRepo = TeachingAssignmentRepositoryImpl(
              remoteDataSource: assignmentRemote,
            );
            final getAssignmentsByTeacher = GetAssignmentsByTeacher(assignmentRepo);

            final attendanceRemote = AttendanceRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final attendanceRepo = AttendanceRepositoryImpl(
              remoteDataSource: attendanceRemote,
            );
            final getAttendanceForClassAndDate = GetAttendanceForClassAndDate(attendanceRepo);
            final getAttendanceForStudent = GetAttendanceForStudent(attendanceRepo);
            final getAttendanceForDate = GetAttendanceForDate(attendanceRepo);
            final saveAttendanceRecords = SaveAttendanceRecords(attendanceRepo);
            final streamAttendanceForClassAndDate = StreamAttendanceForClassAndDate(attendanceRepo);
            final getAttendanceForClassAndDateRange = GetAttendanceForClassAndDateRange(attendanceRepo);

            final calendarRemote = CalendarRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final calendarRepo = CalendarRepositoryImpl(
              remoteDataSource: calendarRemote,
            );

            return new_attendance.AttendanceProvider(
              getAssignmentsByTeacher: getAssignmentsByTeacher,
              getStudentsByClassId: getStudentsByClassId,
              getAttendanceForClassAndDate: getAttendanceForClassAndDate,
              getAttendanceForStudent: getAttendanceForStudent,
              getAttendanceForDate: getAttendanceForDate,
              saveAttendanceRecords: saveAttendanceRecords,
              streamAttendanceForClassAndDate: streamAttendanceForClassAndDate,
              getAttendanceForClassAndDateRange: getAttendanceForClassAndDateRange,
              calendarRepository: calendarRepo,
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final attendanceRepo = AttendanceRepositoryImpl(
              remoteDataSource: AttendanceRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: () => authProvider.currentInstitutionId,
              ),
            );
            final institutionRepo = InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
              ),
            );
            final calendarRepo = CalendarRepositoryImpl(
              remoteDataSource: CalendarRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: () => authProvider.currentInstitutionId,
              ),
            );
            return StudentAttendanceReportProvider(
              getAttendanceForClassAndDateRange:
                  GetAttendanceForClassAndDateRangeStrict(attendanceRepo),
              getInstitutionById: GetInstitutionById(institutionRepo),
              institutionIdResolver: () => authProvider.currentInstitutionId,
              calendarRepository: calendarRepo,
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final accountDataSource = AccountManagementRemoteDataSourceImpl();
            final accountRepository = AccountManagementRepositoryImpl(
              remoteDataSource: accountDataSource,
            );
            final remoteDataSource = StudentRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
              accountManagement: accountDataSource,
            );
            final studentRepository = StudentRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return StudentProvider(
              getStudents: GetStudents(studentRepository),
              getStudentsByClassId: GetStudentsByClassId(studentRepository),
              addStudent: AddStudent(studentRepository),
              updateStudent: UpdateStudent(studentRepository),
              deleteStudent: DeleteStudent(studentRepository),
              createStudentWithAccount: CreateStudentWithAccount(studentRepository),
              getPendingStudents: GetPendingStudents(studentRepository),
              approveStudentAccount: ApproveStudentAccount(studentRepository),
              setAccountActiveStatus: SetAccountActiveStatus(accountRepository),
              permanentlyDeleteAccount: PermanentlyDeleteAccount(accountRepository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = ClassRemoteDataSourceImpl(
              FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final repository = ClassRepositoryImpl(remoteDataSource);
            return MadrasaClassProvider(
              getClassesUseCase: GetClasses(repository),
              seedClassesUseCase: SeedClasses(repository),
              addClassUseCase: AddClass(repository),
              updateClassUseCase: UpdateClass(repository),
              deleteClassUseCase: DeleteClass(repository),
              checkClassHasStudentsUseCase: CheckClassHasStudents(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final accountDataSource = AccountManagementRemoteDataSourceImpl();
            final accountRepository = AccountManagementRepositoryImpl(
              remoteDataSource: accountDataSource,
            );
            final remoteDataSource = TeacherRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
              accountManagement: accountDataSource,
            );
            final teacherRepository = TeacherRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );

            return TeacherProvider(
              getTeachers: GetTeachers(teacherRepository),
              addTeacher: AddTeacher(teacherRepository),
              updateTeacher: UpdateTeacher(teacherRepository),
              // Soft delete: deactivates on the server, keeps assignments
              // and history so the teacher can be reactivated.
              deleteTeacher: DeleteTeacher(teacherRepository),
              createTeacherWithAccount: CreateTeacherWithAccount(teacherRepository),
              setAccountActiveStatus: SetAccountActiveStatus(accountRepository),
              permanentlyDeleteAccount: PermanentlyDeleteAccount(accountRepository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = SubjectRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final subjectRepository = SubjectRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return SubjectProvider(
              getSubjects: GetSubjects(subjectRepository),
              addSubject: AddSubject(subjectRepository),
              updateSubject: UpdateSubject(subjectRepository),
              deleteSubject: DeleteSubject(subjectRepository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = TeachingAssignmentRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final repository = TeachingAssignmentRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return TeachingAssignmentProvider(
              getAssignmentsByTeacher: GetAssignmentsByTeacher(repository),
              saveTeacherAssignments: SaveTeacherAssignments(repository),
              backfillTeacherClassAccess: BackfillTeacherClassAccess(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: () => authProvider.currentInstitutionId,
              ),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = ExamRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final repository = ExamRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return ExamProvider(
              getExams: GetExams(repository),
              addExam: AddExam(repository),
              updateExam: UpdateExam(repository),
              deleteExam: DeleteExam(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = MarksRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final repository = MarksRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return MarksProvider(
              getMarksForClassSubjectExam: GetMarksForClassSubjectExam(repository),
              getMarksForStudent: GetMarksForStudent(repository),
              getMarksForClassAndExam: GetMarksForClassAndExam(repository),
              saveMarks: SaveMarks(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = BookProgressRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final bookProgressRepository = BookProgressRepositoryImpl(
              dataSource: remoteDataSource,
            );
            return BookProgressProvider(repository: bookProgressRepository);
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            String? institutionId() => authProvider.currentInstitutionId;
            final progressRepo = BookProgressRepositoryImpl(
              dataSource: BookProgressRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: institutionId,
              ),
            );
            final subjectRepo = SubjectRepositoryImpl(
              remoteDataSource: SubjectRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: institutionId,
              ),
            );
            final assignmentRepo = TeachingAssignmentRepositoryImpl(
              remoteDataSource: TeachingAssignmentRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
                institutionIdResolver: institutionId,
              ),
            );
            final institutionRepo = InstitutionRepositoryImpl(
              remoteDataSource: InstitutionRemoteDataSourceImpl(
                firestore: FirebaseFirestore.instance,
              ),
            );
            return StudentBookProgressReportProvider(
              getStudentProgress: GetStudentProgressStrict(progressRepo),
              getSubjects: GetSubjects(subjectRepo),
              getAssignmentsByTeacher: GetAssignmentsByTeacher(assignmentRepo),
              getInstitutionById: GetInstitutionById(institutionRepo),
              institutionIdResolver: institutionId,
              currentUserResolver: () => authProvider.appUser,
            );
          },
        ),
        ChangeNotifierProvider(
          create: (_) => FeeProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = FeeRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final feeRepository = FeeRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return AdminFeeProvider(feeRepository: feeRepository);
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            String? institutionId() => authProvider.currentInstitutionId;
            return StudentFeeReportProvider(
              repository: FeeRepositoryImpl(
                remoteDataSource: FeeRemoteDataSourceImpl(
                  firestore: FirebaseFirestore.instance,
                  institutionIdResolver: institutionId,
                ),
              ),
              getInstitutionById: GetInstitutionById(
                InstitutionRepositoryImpl(
                  remoteDataSource: InstitutionRemoteDataSourceImpl(
                    firestore: FirebaseFirestore.instance,
                  ),
                ),
              ),
              institutionIdResolver: institutionId,
              currentUserResolver: () => authProvider.appUser,
            );
          },
        ),
        ChangeNotifierProvider<InstitutionProvider>(
          create: (_) {
            final remoteDataSource = InstitutionRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
            );
            final repository = InstitutionRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return InstitutionProvider(
              getInstitutions: GetInstitutions(repository),
              addInstitution: AddInstitution(repository),
              createInstitutionAdmin: CreateInstitutionAdmin(repository),
              updateInstitutionStatus: UpdateInstitutionStatus(repository),
              updateInstitutionApprovalStatus:
                  UpdateInstitutionApprovalStatus(repository),
              submitInstitutionRequest: SubmitInstitutionRequest(repository),
              getInstitutionRequests: GetInstitutionRequests(repository),
              approveInstitutionRequest: ApproveInstitutionRequest(repository),
              rejectInstitutionRequest: RejectInstitutionRequest(repository),
            );
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final authProvider = context.read<AuthProvider>();
            final remoteDataSource = CalendarRemoteDataSourceImpl(
              firestore: FirebaseFirestore.instance,
              institutionIdResolver: () => authProvider.currentInstitutionId,
            );
            final repository = CalendarRepositoryImpl(
              remoteDataSource: remoteDataSource,
            );
            return CalendarProvider(repository: repository);
          },
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Suffah Education',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}
