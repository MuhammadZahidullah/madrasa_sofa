import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:madrasa_soffa/core/pdf/report_pdf_kit.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/auth_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/books/domain/entities/lesson_progress.dart';
import 'package:madrasa_soffa/features/books/domain/entities/student_book_progress_report.dart';
import 'package:madrasa_soffa/features/books/domain/repositories/book_progress_repository.dart';
import 'package:madrasa_soffa/features/books/domain/usecases/get_student_progress_strict.dart';
import 'package:madrasa_soffa/features/books/presentation/pdf/student_book_progress_report_pdf.dart';
import 'package:madrasa_soffa/features/books/presentation/providers/student_book_progress_report_provider.dart';
import 'package:madrasa_soffa/features/books/presentation/screens/student_book_progress_report_screen.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution.dart';
import 'package:madrasa_soffa/features/institutions/domain/repositories/institution_repository.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institution_by_id.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/features/subjects/domain/entities/subject.dart';
import 'package:madrasa_soffa/features/subjects/domain/repositories/subject_repository.dart';
import 'package:madrasa_soffa/features/subjects/domain/usecases/get_subjects.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/entities/teaching_assignment.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/repositories/teaching_assignment_repository.dart';
import 'package:madrasa_soffa/features/teaching_assignments/domain/usecases/get_assignments_by_teacher.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

/// Records every strict query and applies the same filters Firestore would.
/// [deniedSubjects] simulates the rules rejecting a teacher's subject query.
class FakeBookProgressRepository implements BookProgressRepository {
  List<LessonProgress> records;
  Object? error;
  final Map<String, Object> deniedSubjects = {};
  final List<Map<String, String?>> calls = [];
  FakeBookProgressRepository(this.records);

  @override
  Future<List<LessonProgress>> getStudentProgressStrict({
    required String classId,
    required String studentId,
    String? subjectId,
  }) async {
    calls.add({'classId': classId, 'studentId': studentId, 'subjectId': subjectId});
    if (error != null) throw error!;
    if (subjectId != null && deniedSubjects.containsKey(subjectId)) {
      throw deniedSubjects[subjectId]!;
    }
    return records
        .where((r) =>
            r.classId == classId &&
            r.studentId == studentId &&
            (subjectId == null || r.subjectId == subjectId))
        .toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSubjectRepository implements SubjectRepository {
  List<Subject> subjects;
  Object? error;
  FakeSubjectRepository(this.subjects);

  @override
  Future<List<Subject>> getSubjects() async {
    if (error != null) throw error!;
    return subjects;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAssignmentRepository implements TeachingAssignmentRepository {
  List<TeachingAssignment> assignments;
  Object? error;
  final List<String> requestedTeacherIds = [];
  FakeAssignmentRepository(this.assignments);

  @override
  Future<List<TeachingAssignment>> getAssignmentsByTeacher(String teacherId) async {
    requestedTeacherIds.add(teacherId);
    if (error != null) throw error!;
    return assignments.where((a) => a.teacherId == teacherId).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeInstitutionRepository implements InstitutionRepository {
  Institution? institution;
  FakeInstitutionRepository(this.institution);

  @override
  Future<Institution?> getInstitutionById(String institutionId) async =>
      institution;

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

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

final institution = Institution(
  id: 'inst1',
  name: 'Suffah Education',
  code: 'SUF',
  phone: '0300-0000000',
  contactEmail: 'office@example.test',
  createdAt: DateTime(2024, 1, 1),
);

Subject subject(String id, String en, String ur, String ar,
        {bool active = true}) =>
    Subject(
      id: id,
      nameEn: en,
      nameUr: ur,
      nameAr: ar,
      isActive: active,
      createdAt: DateTime(2024, 1, 1),
      institutionId: 'inst1',
    );

final subjects = [
  subject('quran', 'Quran', 'قرآن مجید', 'القرآن الكريم'),
  subject('fiqh', 'Fiqh', 'فقہ', 'الفقه'),
  subject('urdu', 'Urdu Reader', 'اردو کی کتاب', 'كتاب الأردية'),
  subject('old', 'Old Book', 'پرانی کتاب', 'كتاب قديم', active: false),
];

Student makeStudent({
  String id = 's1',
  String classId = 'c1',
  String name = 'Ahmad Ali',
  String fatherName = 'Ali Khan',
  String? institutionId = 'inst1',
}) =>
    Student(
      id: id,
      name: name,
      fatherName: fatherName,
      classId: classId,
      rollNumber: '12',
      createdAt: DateTime(2025, 2, 1),
      institutionId: institutionId,
    );

LessonProgress progress(
  String subjectId,
  int completed,
  int total, {
  String studentId = 's1',
  String classId = 'c1',
  DateTime? updatedAt,
}) =>
    LessonProgress(
      id: LessonProgress.buildId(
          classId: classId, subjectId: subjectId, studentId: studentId),
      studentId: studentId,
      subjectId: subjectId,
      classId: classId,
      completedLessons: completed,
      totalLessons: total,
      updatedBy: 't1',
      updatedAt: updatedAt ?? DateTime(2025, 3, 10),
      institutionId: 'inst1',
    );

List<LessonProgress> sampleRecords() => [
      progress('quran', 15, 30), // 50.0%
      progress('fiqh', 9, 10), // 90.0%
      progress('urdu', 0, 8), // 0.0%
      progress('old', 5, 5), // inactive subject: excluded
      progress('ghost', 1, 2), // subject not found: excluded
      progress('quran', 30, 30, studentId: 's2'), // other student
      progress('fiqh', 1, 10, classId: 'c0'), // previous class
    ];

TeachingAssignment assignment(String subjectId,
        {String teacherId = 't1', String classId = 'c1', bool active = true}) =>
    TeachingAssignment(
      id: '${teacherId}_${classId}_$subjectId',
      teacherId: teacherId,
      classId: classId,
      subjectId: subjectId,
      isActive: active,
      createdAt: DateTime(2025, 1, 1),
      institutionId: 'inst1',
    );

AppUser user(String role, {String? teacherId, bool active = true}) => AppUser(
      uid: 'uid',
      name: 'User',
      email: 'user@example.test',
      role: role,
      isActive: active,
      institutionId: 'inst1',
      teacherId: teacherId,
      studentId: role == 'student' ? 's1' : null,
      classId: role == 'student' ? 'c1' : null,
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
    await initializeDateFormatting('ar');
  });

  group('StudentBookProgressReport.build', () {
    test('uses only this student, current class and active subjects', () {
      final report = StudentBookProgressReport.build(
        institution: institution,
        student: makeStudent(),
        className: 'Hifz A',
        records: sampleRecords(),
        subjects: subjects,
        limitedToTeacherBooks: false,
        asOf: DateTime(2025, 3, 11, 9),
      );
      expect(report.items.map((i) => i.subject.id).toList(),
          ['fiqh', 'quran', 'urdu']); // sorted by English name
      final quran = report.items[1];
      expect(quran.completedLessons, 15);
      expect(quran.totalLessons, 30);
      expect(quran.remainingLessons, 15);
      expect(quran.progressPercentage, 50.0);
      expect(report.totalCompletedLessons, 24);
      expect(report.totalLessons, 48);
      expect(report.totalRemainingLessons, 24);
      // Same formula as the in-app screens: average of book percentages.
      expect(report.averageProgressPercentage, 46.7); // (90 + 50 + 0) / 3
      expect(report.asOf, DateTime(2025, 3, 11, 9));
    });

    test('no records -> empty report with no invented progress', () {
      final report = StudentBookProgressReport.build(
        institution: institution,
        student: makeStudent(),
        className: 'Hifz A',
        records: const [],
        subjects: subjects,
        limitedToTeacherBooks: false,
      );
      expect(report.items, isEmpty);
      expect(report.averageProgressPercentage, isNull);
      expect(report.totalLessons, 0);
    });
  });

  group('StudentBookProgressReportProvider', () {
    late FakeBookProgressRepository progressRepo;
    late FakeSubjectRepository subjectRepo;
    late FakeAssignmentRepository assignmentRepo;
    late FakeInstitutionRepository institutionRepo;
    AppUser? currentUser;
    String? institutionId;

    setUp(() {
      progressRepo = FakeBookProgressRepository(sampleRecords());
      subjectRepo = FakeSubjectRepository(subjects);
      assignmentRepo = FakeAssignmentRepository([
        assignment('quran'),
        assignment('urdu'),
        assignment('fiqh', active: false), // inactive: not requested
        assignment('fiqh', classId: 'c9'), // other class: not requested
        assignment('fiqh', teacherId: 't2'), // other teacher
      ]);
      institutionRepo = FakeInstitutionRepository(institution);
      currentUser = user('admin');
      institutionId = 'inst1';
    });

    Future<StudentBookProgressReportProvider> load({Student? student}) async {
      final provider = StudentBookProgressReportProvider(
        getStudentProgress: GetStudentProgressStrict(progressRepo),
        getSubjects: GetSubjects(subjectRepo),
        getAssignmentsByTeacher: GetAssignmentsByTeacher(assignmentRepo),
        getInstitutionById: GetInstitutionById(institutionRepo),
        institutionIdResolver: () => institutionId,
        currentUserResolver: () => currentUser,
      );
      await provider.loadReport(
        student: student ?? makeStudent(),
        className: 'Hifz A',
      );
      return provider;
    }

    test('admin: one class+student query, all active books', () async {
      final provider = await load();
      expect(provider.error, isNull);
      expect(progressRepo.calls, [
        {'classId': 'c1', 'studentId': 's1', 'subjectId': null},
      ]);
      expect(assignmentRepo.requestedTeacherIds, isEmpty);
      final report = provider.report!;
      expect(report.items.map((i) => i.subject.id).toSet(),
          {'quran', 'fiqh', 'urdu'});
      expect(report.limitedToTeacherBooks, isFalse);
      expect(report.institution.name, 'Suffah Education');
    });

    test('teacher: only own active books in the student class, each query '
        'scoped to class + subject', () async {
      currentUser = user('teacher', teacherId: 't1');
      final provider = await load();
      expect(provider.error, isNull);
      expect(assignmentRepo.requestedTeacherIds, ['t1']);
      expect(
        progressRepo.calls.map((c) => c['subjectId']).toSet(),
        {'quran', 'urdu'},
      );
      expect(progressRepo.calls.every((c) => c['subjectId'] != null), isTrue,
          reason: 'teacher queries must always be subject-scoped');
      final report = provider.report!;
      expect(report.items.map((i) => i.subject.id).toSet(), {'quran', 'urdu'});
      expect(report.limitedToTeacherBooks, isTrue);
    });

    test('teacher with no active book in the class -> noAssignedBooks',
        () async {
      currentUser = user('teacher', teacherId: 't1');
      assignmentRepo.assignments = [assignment('fiqh', active: false)];
      final provider = await load();
      expect(provider.error, StudentBookProgressReportError.noAssignedBooks);
      expect(provider.report, isNull);
      expect(progressRepo.calls, isEmpty);
    });

    for (final (label, u) in [
      ('student', user('student')),
      ('inactive admin', user('admin', active: false)),
      ('teacher without teacherId', user('teacher')),
      ('signed out', null),
    ]) {
      test('$label -> notAuthorized, nothing is read', () async {
        currentUser = u;
        final provider = await load();
        expect(provider.error, StudentBookProgressReportError.notAuthorized);
        expect(progressRepo.calls, isEmpty);
        expect(assignmentRepo.requestedTeacherIds, isEmpty);
      });
    }

    test('student without class -> noClass', () async {
      final provider = await load(student: makeStudent(classId: ''));
      expect(provider.error, StudentBookProgressReportError.noClass);
      expect(progressRepo.calls, isEmpty);
    });

    test('student from another institution -> institutionUnavailable',
        () async {
      final provider = await load(student: makeStudent(institutionId: 'other'));
      expect(provider.error,
          StudentBookProgressReportError.institutionUnavailable);
      expect(progressRepo.calls, isEmpty);
    });

    test('institution not readable -> institutionUnavailable', () async {
      institutionRepo.institution = null;
      final provider = await load();
      expect(provider.error,
          StudentBookProgressReportError.institutionUnavailable);
    });

    for (final failure in <Object>[
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      TimeoutException('server read timed out'),
    ]) {
      test('admin progress failure ($failure) -> loadFailed, no empty report',
          () async {
        progressRepo.error = failure;
        final provider = await load();
        expect(provider.error, StudentBookProgressReportError.loadFailed);
        expect(provider.report, isNull);
      });
    }

    test('teacher: one denied subject fails the report (no partial data)',
        () async {
      currentUser = user('teacher', teacherId: 't1');
      progressRepo.deniedSubjects['urdu'] =
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
      final provider = await load();
      expect(provider.error, StudentBookProgressReportError.loadFailed);
      expect(provider.report, isNull);
    });

    test('assignment or subject read failure -> loadFailed', () async {
      currentUser = user('teacher', teacherId: 't1');
      assignmentRepo.error = Exception('no-offline-data');
      expect((await load()).error, StudentBookProgressReportError.loadFailed);

      currentUser = user('admin');
      subjectRepo.error =
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      expect((await load()).error, StudentBookProgressReportError.loadFailed);
    });

    test('successful empty result is a valid report, not an error', () async {
      progressRepo.records = [];
      final provider = await load();
      expect(provider.error, isNull);
      expect(provider.report, isNotNull);
      expect(provider.report!.items, isEmpty);
    });
  });

  group('StudentBookProgressReportPdf', () {
    late ReportPdfFonts fonts;

    setUpAll(() {
      pw.Font font(String path) =>
          pw.Font.ttf(ByteData.sublistView(File(path).readAsBytesSync()));
      fonts = ReportPdfFonts(
        arabicRegular: font(ReportPdfFonts.regularAsset),
        arabicBold: font(ReportPdfFonts.boldAsset),
      );
    });

    StudentBookProgressReport report({
      Student? student,
      List<LessonProgress>? records,
      bool teacher = false,
    }) =>
        StudentBookProgressReport.build(
          institution: institution,
          student: student ?? makeStudent(),
          className: 'Hifz A',
          records: records ?? sampleRecords(),
          subjects: subjects,
          limitedToTeacherBooks: teacher,
          asOf: DateTime(2025, 3, 11, 9, 30),
        );

    Future<(Uint8List, List<String>)> buildPdf(
      String lang,
      StudentBookProgressReport r,
    ) async {
      final warnings = <String>[];
      final bytes = await runZoned(
        () => StudentBookProgressReportPdf.build(
          report: r,
          l10n: lookupAppLocalizations(Locale(lang)),
          languageCode: lang,
          fonts: fonts,
        ),
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) {
            if (line.contains('Unable to find a font') ||
                line.contains('Cannot decode')) {
              warnings.add(line);
            }
          },
        ),
      );
      return (bytes, warnings);
    }

    for (final lang in ['en', 'ur', 'ar']) {
      test('$lang: renders all glyphs (Latin/Urdu names, teacher note, empty)',
          () async {
        final cases = [
          report(),
          report(
            student: makeStudent(
                name: 'محمد ٹیپو ڈار', fatherName: 'عبداللہ گڑھی والے'),
            teacher: true,
          ),
          report(records: const []),
        ];
        for (final r in cases) {
          final (bytes, warnings) = await buildPdf(lang, r);
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          expect(warnings, isEmpty, reason: warnings.join('\n'));
        }
      });
    }

    test('subject names follow the report language with English fallback', () {
      final s = subject('x', 'Tafsir', '', 'التفسير');
      expect(StudentBookProgressReportPdf.subjectName(s, 'ur'), 'Tafsir');
      expect(StudentBookProgressReportPdf.subjectName(s, 'ar'), 'التفسير');
      expect(StudentBookProgressReportPdf.subjectName(s, 'en'), 'Tafsir');
    });

    test('file name is ASCII, dated as-of, without the student name', () {
      expect(
        StudentBookProgressReportPdf.fileName(
            report(student: makeStudent(name: 'محمد'))),
        'book_progress_report_12_20250311.pdf',
      );
    });
  });

  group('StudentBookProgressReportScreen', () {
    Future<AuthProvider> authAs(AppUser u) async {
      final repo = FakeAuthRepository()..users['uid'] = u;
      final auth = AuthProvider(
        loginUser: LoginUser(repo),
        logoutUser: LogoutUser(repo),
        getCurrentUser: GetCurrentUser(repo),
      );
      expect(await auth.fetchProfile('uid'), isTrue);
      return auth;
    }

    Future<FakeBookProgressRepository> pump(
      WidgetTester tester, {
      required AppUser u,
      Object? progressError,
      List<TeachingAssignment>? assignments,
      String lang = 'en',
    }) async {
      final auth = await authAs(u);
      final progressRepo = FakeBookProgressRepository(sampleRecords())
        ..error = progressError;
      final reports = StudentBookProgressReportProvider(
        getStudentProgress: GetStudentProgressStrict(progressRepo),
        getSubjects: GetSubjects(FakeSubjectRepository(subjects)),
        getAssignmentsByTeacher: GetAssignmentsByTeacher(
            FakeAssignmentRepository(assignments ?? [assignment('quran')])),
        getInstitutionById:
            GetInstitutionById(FakeInstitutionRepository(institution)),
        institutionIdResolver: () => 'inst1',
        currentUserResolver: () => auth.appUser,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StudentBookProgressReportProvider>.value(
                value: reports),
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
            home: StudentBookProgressReportScreen(
              student: makeStudent(),
              className: 'Hifz A',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return progressRepo;
    }

    testWidgets('student role is denied and nothing is loaded', (tester) async {
      final repo = await pump(tester, u: user('student'));
      expect(find.text('Access Denied'), findsOneWidget);
      expect(find.byTooltip('Share Report'), findsNothing);
      expect(repo.calls, isEmpty);
    });

    for (final (lang, u) in [
      ('en', user('admin')),
      ('ur', user('teacher', teacherId: 't1')),
      ('ar', user('admin')),
    ]) {
      testWidgets('$lang/${u.role}: load failure shows localized error + retry',
          (tester) async {
        final l10n = lookupAppLocalizations(Locale(lang));
        await pump(tester,
            u: u,
            lang: lang,
            progressError: FirebaseException(
                plugin: 'cloud_firestore', code: 'permission-denied'));
        expect(find.text(l10n.bookProgressReportLoadError), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, l10n.retry), findsOneWidget);
      });
    }

    testWidgets('teacher without books in class: localized message, no retry',
        (tester) async {
      final l10n = lookupAppLocalizations(const Locale('ar'));
      final repo = await pump(tester,
          u: user('teacher', teacherId: 't1'),
          lang: 'ar',
          assignments: [assignment('quran', classId: 'c9')]);
      expect(find.text(l10n.noAssignedBooksForStudentClass), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, l10n.retry), findsNothing);
      expect(repo.calls, isEmpty);
    });
  });
}
