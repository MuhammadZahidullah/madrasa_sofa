import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/permanently_delete_account.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/set_account_active_status.dart';
import 'package:madrasa_soffa/features/auth/presentation/widgets/account_action_dialogs.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/students/domain/repositories/student_repository.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/teachers/domain/entities/teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/repositories/teacher_repository.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/add_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/create_teacher_with_account.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/delete_teacher.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/get_teachers.dart';
import 'package:madrasa_soffa/features/teachers/domain/usecases/update_teacher.dart';
import 'package:madrasa_soffa/features/teachers/presentation/providers/teacher_provider.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class _StatusCall {
  final ManagedAccountType type;
  final String id;
  final bool isActive;
  _StatusCall(this.type, this.id, this.isActive);
}

class FakeAccountManagementRepository implements AccountManagementRepository {
  final List<_StatusCall> statusCalls = [];
  final List<String> permanentDeletes = [];
  String? failWith;

  @override
  Future<void> setAccountActiveStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  }) async {
    if (failWith != null) throw Exception(failWith);
    statusCalls.add(_StatusCall(type, id, isActive));
  }

  @override
  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  }) async {
    if (failWith != null) throw Exception(failWith);
    permanentDeletes.add('${type.name}:$id');
  }

  // User-initiated deletion is covered in account_deletion_test.dart.
  @override
  Future<void> requestOwnAccountDeletion() async {}

  @override
  Future<void> processAccountDeletion(String uid) async {}

  @override
  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  }) =>
      const Stream.empty();
}

/// Teacher repository whose deleteTeacher simulates the server-side soft
/// delete (isActive=false) and never removes the profile.
class FakeTeacherRepository implements TeacherRepository {
  final List<Teacher> teachers;
  final List<String> softDeleted = [];
  final List<Teacher> updates = [];

  FakeTeacherRepository(this.teachers);

  @override
  Future<List<Teacher>> getTeachers() async => List.from(teachers);

  @override
  Future<Teacher?> getTeacherById(String id) async =>
      teachers.where((t) => t.id == id).firstOrNull;

  @override
  Future<void> addTeacher(Teacher teacher) async => teachers.add(teacher);

  @override
  Future<void> updateTeacher(Teacher teacher) async => updates.add(teacher);

  @override
  Future<void> deleteTeacher(String id) async => softDeleted.add(id);

  @override
  Future<void> createTeacherWithAccount({
    required Teacher teacher,
    required String email,
    required String password,
    required List<TeachingAssignment> assignments,
  }) async {}
}

class FakeStudentRepository implements StudentRepository {
  final List<Student> students;
  final List<String> softDeleted = [];
  final List<Student> updates = [];

  FakeStudentRepository(this.students);

  @override
  Future<List<Student>> getStudents() async => List.from(students);

  @override
  Future<List<Student>> getStudentsByClassId(String classId) async =>
      students.where((s) => s.classId == classId).toList();

  @override
  Future<Student> getStudentById(String id) async =>
      students.firstWhere((s) => s.id == id);

  @override
  Future<void> addStudent(Student student) async => students.add(student);

  @override
  Future<void> updateStudent(Student student) async => updates.add(student);

  @override
  Future<void> deleteStudent(String id) async => softDeleted.add(id);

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

Teacher _teacher(String id, {bool isActive = true}) => Teacher(
      id: id,
      name: 'Teacher $id',
      fatherName: 'Father',
      assignedClassIds: const [],
      isActive: isActive,
      createdAt: DateTime(2026, 1, 1),
    );

Student _student(String id, {bool isActive = true}) => Student(
      id: id,
      name: 'Student $id',
      fatherName: 'Father',
      classId: 'class_1',
      rollNumber: '1',
      isActive: isActive,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  group('TeacherProvider account lifecycle', () {
    late FakeTeacherRepository repo;
    late FakeAccountManagementRepository accounts;
    late TeacherProvider provider;

    setUp(() async {
      repo = FakeTeacherRepository([_teacher('t1'), _teacher('t2', isActive: false)]);
      accounts = FakeAccountManagementRepository();
      provider = TeacherProvider(
        getTeachers: GetTeachers(repo),
        addTeacher: AddTeacher(repo),
        updateTeacher: UpdateTeacher(repo),
        deleteTeacher: DeleteTeacher(repo),
        createTeacherWithAccount: CreateTeacherWithAccount(repo),
        setAccountActiveStatus: SetAccountActiveStatus(accounts),
        permanentlyDeleteAccount: PermanentlyDeleteAccount(accounts),
      );
      await provider.fetchTeachers();
    });

    test('delete is a soft deactivation that keeps the teacher listed', () async {
      final ok = await provider.deleteTeacher('t1');

      expect(ok, isTrue);
      expect(repo.softDeleted, ['t1']);
      expect(provider.teachers.map((t) => t.id), contains('t1'));
      expect(provider.teachers.firstWhere((t) => t.id == 't1').isActive, isFalse);
    });

    test('reactivation goes through the server and updates the list', () async {
      final ok = await provider.setTeacherActive('t2', true);

      expect(ok, isTrue);
      expect(accounts.statusCalls.single.type, ManagedAccountType.teacher);
      expect(accounts.statusCalls.single.id, 't2');
      expect(accounts.statusCalls.single.isActive, isTrue);
      expect(provider.teachers.firstWhere((t) => t.id == 't2').isActive, isTrue);
    });

    test('failed status change keeps the previous status and reports a code', () async {
      accounts.failWith = AccountManagementErrorCodes.permissionDenied;

      final ok = await provider.setTeacherActive('t2', true);

      expect(ok, isFalse);
      expect(provider.error, AccountManagementErrorCodes.permissionDenied);
      expect(provider.teachers.firstWhere((t) => t.id == 't2').isActive, isFalse);
    });

    test('editing a teacher status routes the change through the server', () async {
      final ok = await provider.updateTeacher(_teacher('t1', isActive: false));

      expect(ok, isTrue);
      expect(repo.updates, hasLength(1));
      expect(accounts.statusCalls.single.id, 't1');
      expect(accounts.statusCalls.single.isActive, isFalse);
      expect(provider.teachers.firstWhere((t) => t.id == 't1').isActive, isFalse);
    });

    test('editing other fields does not call the server status function', () async {
      final ok = await provider.updateTeacher(
        _teacher('t1').copyWith(name: 'Renamed'),
      );

      expect(ok, isTrue);
      expect(accounts.statusCalls, isEmpty);
      expect(provider.teachers.firstWhere((t) => t.id == 't1').name, 'Renamed');
    });

    test('failed status change while editing keeps the old status', () async {
      accounts.failWith = AccountManagementErrorCodes.failed;

      final ok = await provider.updateTeacher(_teacher('t1', isActive: false));

      expect(ok, isFalse);
      expect(provider.error, AccountManagementErrorCodes.failed);
      expect(provider.teachers.firstWhere((t) => t.id == 't1').isActive, isTrue);
    });

    test('permanent deletion removes the teacher only when the server succeeds', () async {
      accounts.failWith = AccountManagementErrorCodes.accountHasHistory;
      expect(await provider.permanentlyDeleteTeacher('t2'), isFalse);
      expect(provider.error, AccountManagementErrorCodes.accountHasHistory);
      expect(provider.teachers.map((t) => t.id), contains('t2'));

      accounts.failWith = null;
      expect(await provider.permanentlyDeleteTeacher('t2'), isTrue);
      expect(accounts.permanentDeletes, ['teacher:t2']);
      expect(provider.teachers.map((t) => t.id), isNot(contains('t2')));
    });
  });

  group('StudentProvider account lifecycle', () {
    late FakeStudentRepository repo;
    late FakeAccountManagementRepository accounts;
    late StudentProvider provider;

    setUp(() async {
      repo = FakeStudentRepository([_student('s1'), _student('s2', isActive: false)]);
      accounts = FakeAccountManagementRepository();
      provider = StudentProvider(
        getStudents: GetStudents(repo),
        addStudent: AddStudent(repo),
        updateStudent: UpdateStudent(repo),
        deleteStudent: DeleteStudent(repo),
        createStudentWithAccount: CreateStudentWithAccount(repo),
        setAccountActiveStatus: SetAccountActiveStatus(accounts),
        permanentlyDeleteAccount: PermanentlyDeleteAccount(accounts),
      );
      await provider.fetchStudents();
    });

    test('delete is a soft deactivation that keeps the student listed', () async {
      final ok = await provider.deleteStudent('s1');

      expect(ok, isTrue);
      expect(repo.softDeleted, ['s1']);
      expect(provider.students.firstWhere((s) => s.id == 's1').isActive, isFalse);
    });

    test('reactivation and permanent deletion use the student account type', () async {
      expect(await provider.setStudentActive('s2', true), isTrue);
      expect(accounts.statusCalls.single.type, ManagedAccountType.student);
      expect(provider.students.firstWhere((s) => s.id == 's2').isActive, isTrue);

      expect(await provider.permanentlyDeleteStudent('s2'), isTrue);
      expect(accounts.permanentDeletes, ['student:s2']);
      expect(provider.students.map((s) => s.id), isNot(contains('s2')));
    });

    test('editing a student status routes the change through the server', () async {
      final ok = await provider.updateStudent(_student('s1', isActive: false));

      expect(ok, isTrue);
      expect(accounts.statusCalls.single.id, 's1');
      expect(accounts.statusCalls.single.isActive, isFalse);
    });

    test('without the server use case a status edit is not applied locally', () async {
      final legacyProvider = StudentProvider(
        getStudents: GetStudents(repo),
        addStudent: AddStudent(repo),
        updateStudent: UpdateStudent(repo),
        deleteStudent: DeleteStudent(repo),
        createStudentWithAccount: CreateStudentWithAccount(repo),
      );
      await legacyProvider.fetchStudents();

      expect(await legacyProvider.updateStudent(_student('s1', isActive: false)), isTrue);
      expect(legacyProvider.students.firstWhere((s) => s.id == 's1').isActive, isTrue);
      expect(await legacyProvider.setStudentActive('s1', false), isFalse);
    });
  });

  group('Cloud Function error mapping', () {
    test('maps server errors to app error codes', () {
      String map(String code, [String? message]) =>
          AccountManagementRemoteDataSourceImpl.mapErrorCode(code, message);

      expect(map('failed-precondition', 'account-has-history'),
          AccountManagementErrorCodes.accountHasHistory);
      expect(map('failed-precondition', 'account-must-be-deactivated'),
          AccountManagementErrorCodes.accountMustBeDeactivated);
      expect(map('failed-precondition', 'confirmation-mismatch'),
          AccountManagementErrorCodes.failed);
      expect(map('permission-denied'), AccountManagementErrorCodes.permissionDenied);
      expect(map('unauthenticated'), AccountManagementErrorCodes.permissionDenied);
      expect(map('not-found'), AccountManagementErrorCodes.notFound);
      expect(map('unavailable'), AccountManagementErrorCodes.failed);
    });
  });

  group('Account action messages and dialogs', () {
    Widget host(Locale locale, Widget Function(BuildContext) builder) {
      return MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Builder(builder: builder)),
      );
    }

    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      testWidgets('error codes are localized (${locale.languageCode})', (tester) async {
        late AppLocalizations l10n;
        await tester.pumpWidget(host(locale, (context) {
          l10n = AppLocalizations.of(context)!;
          return const SizedBox();
        }));

        expect(accountActionErrorMessage(l10n, AccountManagementErrorCodes.accountHasHistory),
            l10n.accountHasHistoryError);
        expect(accountActionErrorMessage(l10n, AccountManagementErrorCodes.notFound),
            l10n.accountNotFoundError);
        expect(accountActionErrorMessage(l10n, null), l10n.accountActionFailed);
        expect(accountActionErrorMessage(l10n, 'other error'), 'other error');
        expect(l10n.permanentDeleteWarning('X'), contains('X'));
      });
    }

    testWidgets('permanent delete requires typing the exact name', (tester) async {
      bool? result;
      await tester.pumpWidget(host(const Locale('en'), (context) {
        return ElevatedButton(
          onPressed: () async {
            result = await showPermanentDeleteDialog(context, name: 'Ahmad Ali');
          },
          child: const Text('open'),
        );
      }));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      ElevatedButton confirmButton() => tester.widget<ElevatedButton>(
            find.byKey(const Key('permanentDeleteConfirmButton')),
          );

      expect(confirmButton().onPressed, isNull);

      await tester.enterText(find.byKey(const Key('permanentDeleteConfirmField')), 'Ahmad');
      await tester.pump();
      expect(confirmButton().onPressed, isNull);

      await tester.enterText(find.byKey(const Key('permanentDeleteConfirmField')), 'Ahmad Ali');
      await tester.pump();
      expect(confirmButton().onPressed, isNotNull);

      await tester.tap(find.byKey(const Key('permanentDeleteConfirmButton')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });
}
