import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/auth_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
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
import 'package:madrasa_soffa/features/students/domain/usecases/add_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/create_student_with_account.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/delete_student.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/get_students_by_class_id.dart';
import 'package:madrasa_soffa/features/students/domain/usecases/update_student.dart';
import 'package:madrasa_soffa/features/students/presentation/providers/student_provider.dart';
import 'package:madrasa_soffa/features/students/presentation/screens/students_screen.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class FakeClassRepository implements ClassRepository {
  final List<MadrasaClass> classes;
  FakeClassRepository(this.classes);

  @override
  Future<List<MadrasaClass>> getClasses() async => classes;

  @override
  Future<void> seedClasses() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeStudentRepository implements StudentRepository {
  final List<Student> students;
  FakeStudentRepository(this.students);

  @override
  Future<List<Student>> getStudents() async => students;

  @override
  Future<List<Student>> getStudentsByClassId(String classId) async =>
      students.where((s) => s.classId == classId).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthRepository implements AuthRepository {
  final Map<String, AppUser> users = {};

  @override
  Future<AppUser?> getUserProfile(String uid) async => users[uid];

  @override
  Future<User?> login(String email, String password) async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {}
}

const longName = 'Muhammad Abdullah Ibn Abdul Rahman Al-Hashimi Qureshi';
const longUrduName = 'محمد عبداللہ بن عبدالرحمٰن الہاشمی قریشی صاحبزادہ';

final classes = [
  MadrasaClass(
    id: 'c1',
    nameEn: 'Hifz A',
    nameUr: 'حفظ الف',
    nameAr: 'تحفيظ أ',
    sortOrder: 1,
    monthlyFee: 1000,
    createdAt: DateTime(2024, 1, 1),
  ),
];

Student student(String id, String name, {String classId = 'c1'}) => Student(
      id: id,
      name: name,
      fatherName: 'Abdul Rahman Al-Hashimi Qureshi Sahib',
      classId: classId,
      rollNumber: '12',
      isActive: true,
      createdAt: DateTime(2024, 2, 1),
      institutionId: 'inst1',
    );

AppUser user(String role) => AppUser(
      uid: 'uid',
      name: 'User',
      email: 'user@example.test',
      role: role,
      isActive: true,
      institutionId: 'inst1',
      teacherId: role == 'teacher' ? 't1' : null,
      studentId: role == 'student' ? 's9' : null,
      classId: role == 'student' ? 'c1' : null,
    );

Future<void> pumpStudents(
  WidgetTester tester, {
  required String role,
  String lang = 'en',
  List<Student>? students,
  double width = 320,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, 720);
  addTearDown(tester.view.reset);

  final authRepo = FakeAuthRepository()..users['uid'] = user(role);
  final auth = AuthProvider(
    loginUser: LoginUser(authRepo),
    logoutUser: LogoutUser(authRepo),
    getCurrentUser: GetCurrentUser(authRepo),
  );
  expect(await auth.fetchProfile('uid'), isTrue);

  final classRepo = FakeClassRepository(classes);
  final classProvider = MadrasaClassProvider(
    getClassesUseCase: GetClasses(classRepo),
    seedClassesUseCase: SeedClasses(classRepo),
    addClassUseCase: AddClass(classRepo),
    updateClassUseCase: UpdateClass(classRepo),
    deleteClassUseCase: DeleteClass(classRepo),
    checkClassHasStudentsUseCase: CheckClassHasStudents(classRepo),
  );
  final studentRepo = FakeStudentRepository(
    students ?? [student('s1', longName), student('s2', longUrduName)],
  );
  final studentProvider = StudentProvider(
    getStudents: GetStudents(studentRepo),
    getStudentsByClassId: GetStudentsByClassId(studentRepo),
    addStudent: AddStudent(studentRepo),
    updateStudent: UpdateStudent(studentRepo),
    deleteStudent: DeleteStudent(studentRepo),
    createStudentWithAccount: CreateStudentWithAccount(studentRepo),
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<MadrasaClassProvider>.value(
            value: classProvider),
        ChangeNotifierProvider<StudentProvider>.value(value: studentProvider),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const StudentsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The name is rendered whole: no line limit, no ellipsis, nothing clipped.
void expectFullName(WidgetTester tester, String id, String name) {
  final finder = find.byKey(ValueKey('student-name-$id'));
  expect(finder, findsOneWidget);
  final text = tester.widget<Text>(finder);
  expect(text.data, name);
  expect(text.maxLines, isNull);
  expect(text.overflow, isNull);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  expect(paragraph.didExceedMaxLines, isFalse);
}

void main() {
  for (final lang in ['en', 'ur', 'ar']) {
    testWidgets('$lang admin, 320px: full names, labeled actions incl. Fee PDF, '
        'no overflow', (tester) async {
      final l10n = lookupAppLocalizations(Locale(lang));
      await pumpStudents(tester, role: 'admin', lang: lang);

      expect(tester.takeException(), isNull); // no RenderFlex overflow
      expectFullName(tester, 's1', longName);
      expectFullName(tester, 's2', longUrduName);

      for (final id in ['s1', 's2']) {
        for (final (key, label) in [
          ('attendance-pdf-$id', l10n.attendancePdf),
          ('book-progress-pdf-$id', l10n.bookProgressPdf),
          ('fee-pdf-$id', l10n.feePdf),
        ]) {
          final button = find.byKey(ValueKey(key));
          expect(button, findsOneWidget);
          expect(find.descendant(of: button, matching: find.text(label)),
              findsOneWidget);
        }
      }
      if (lang != 'en') {
        expect(
          Directionality.of(tester.element(find.byKey(const ValueKey('fee-pdf-s1')))),
          TextDirection.rtl,
        );
      }
    });
  }

  testWidgets('English labels read exactly as specified', (tester) async {
    await pumpStudents(tester, role: 'admin', width: 400);
    expect(find.text('Attendance PDF'), findsNWidgets(2));
    expect(find.text('Book Progress PDF'), findsNWidgets(2));
    expect(find.text('Fee PDF'), findsNWidgets(2));
  });

  testWidgets('teacher: attendance and book actions, no Fee PDF',
      (tester) async {
    await pumpStudents(tester, role: 'teacher', lang: 'ur');
    final l10n = lookupAppLocalizations(const Locale('ur'));
    expect(tester.takeException(), isNull);
    expectFullName(tester, 's1', longName);
    expect(find.text(l10n.attendancePdf), findsNWidgets(2));
    expect(find.text(l10n.bookProgressPdf), findsNWidgets(2));
    expect(find.text(l10n.feePdf), findsNothing);
    expect(find.byKey(const ValueKey('fee-pdf-s1')), findsNothing);
  });

  testWidgets('admin: no Fee PDF when the class is not loaded', (tester) async {
    await pumpStudents(
      tester,
      role: 'admin',
      students: [student('s1', longName, classId: 'unknown')],
    );
    expect(find.byKey(const ValueKey('attendance-pdf-s1')), findsOneWidget);
    expect(find.byKey(const ValueKey('fee-pdf-s1')), findsNothing);
  });

  testWidgets('student without a class: no report actions', (tester) async {
    await pumpStudents(
      tester,
      role: 'admin',
      students: [student('s1', longName, classId: '')],
    );
    expectFullName(tester, 's1', longName);
    expect(find.text('Attendance PDF'), findsNothing);
    expect(find.text('Fee PDF'), findsNothing);
  });
}
