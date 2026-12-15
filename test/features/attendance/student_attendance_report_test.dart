import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/attendance.dart';
import 'package:madrasa_soffa/features/attendance/domain/entities/student_attendance_report.dart';
import 'package:madrasa_soffa/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:madrasa_soffa/features/attendance/domain/usecases/get_attendance_for_class_and_date_range.dart';
import 'package:madrasa_soffa/features/attendance/presentation/pdf/student_attendance_report_pdf.dart';
import 'package:madrasa_soffa/features/attendance/presentation/providers/student_attendance_report_provider.dart';
import 'package:madrasa_soffa/features/attendance/presentation/screens/student_attendance_report_screen.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/auth_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/get_current_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/login_user.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/logout_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/calendar/domain/entities/academic_calendar.dart';
import 'package:madrasa_soffa/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution.dart';
import 'package:madrasa_soffa/features/institutions/domain/repositories/institution_repository.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institution_by_id.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Fakes (only the members used by the report are implemented).
// ---------------------------------------------------------------------------

/// Mirrors the real repository: the lenient range read swallows failures and
/// returns an empty list (as the production data source does), while the
/// strict read used by the report throws [error].
class FakeAttendanceRepository
    implements AttendanceRepository, StrictAttendanceRangeRepository {
  List<Attendance> records;
  Object? error;
  final List<List<String>> rangeCalls = [];
  int lenientCalls = 0;
  FakeAttendanceRepository(this.records);

  List<Attendance> _inRange(String classId, String start, String end) => records
      .where((r) =>
          r.classId == classId &&
          r.dateKey.compareTo(start) >= 0 &&
          r.dateKey.compareTo(end) <= 0)
      .toList();

  @override
  Future<List<Attendance>> getAttendanceForClassAndDateRange(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    lenientCalls++;
    if (error != null) return []; // masks the failure, like production
    return _inRange(classId, startDateKey, endDateKey);
  }

  @override
  Future<List<Attendance>> getAttendanceForClassAndDateRangeStrict(
    String classId,
    String startDateKey,
    String endDateKey,
  ) async {
    rangeCalls.add([classId, startDateKey, endDateKey]);
    if (error != null) throw error!;
    return _inRange(classId, startDateKey, endDateKey);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeInstitutionRepository implements InstitutionRepository {
  Institution? institution;
  Object? error;
  final List<String> requestedIds = [];
  FakeInstitutionRepository(this.institution);

  @override
  Future<Institution?> getInstitutionById(String institutionId) async {
    requestedIds.add(institutionId);
    if (error != null) throw error!;
    return institution;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCalendarRepository implements CalendarRepository {
  AcademicCalendar calendar;
  Object? error;
  FakeCalendarRepository(this.calendar);

  @override
  Future<AcademicCalendar> getCalendar() async {
    if (error != null) throw error!;
    return calendar;
  }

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
// Fixtures. March 2025: the 1st is a Saturday, the 7th a Friday.
// ---------------------------------------------------------------------------

const fridayOff = AcademicCalendar(
  id: 'cal',
  institutionId: 'inst1',
  weeklyOffDays: [DateTime.friday],
  holidays: [],
);

final institution = Institution(
  id: 'inst1',
  name: 'Suffah Education',
  code: 'SUF',
  phone: '0300-0000000',
  contactEmail: 'office@example.test',
  createdAt: DateTime(2024, 1, 1),
);

Student makeStudent({
  String id = 's1',
  String classId = 'c1',
  String name = 'Ahmad Ali',
  String fatherName = 'Ali Khan',
  DateTime? createdAt,
}) =>
    Student(
      id: id,
      name: name,
      fatherName: fatherName,
      classId: classId,
      rollNumber: '12',
      createdAt: createdAt ?? DateTime(2025, 2, 1),
      institutionId: 'inst1',
    );

Attendance rec(
  String studentId,
  String dateKey,
  AttendanceStatus status, {
  String classId = 'c1',
  DateTime? updatedAt,
}) =>
    Attendance(
      id: '${classId}_${studentId}_$dateKey',
      studentId: studentId,
      classId: classId,
      teacherId: 't1',
      dateKey: dateKey,
      status: status,
      createdAt: DateTime(2025, 3, 1),
      updatedAt: updatedAt ?? DateTime(2025, 3, 1),
      institutionId: 'inst1',
    );

List<Attendance> marchRecords() => [
      rec('s1', '2025-03-01', AttendanceStatus.present),
      rec('s1', '2025-03-02', AttendanceStatus.absent),
      rec('s1', '2025-03-03', AttendanceStatus.leave),
      // Duplicate for the same day: the later update wins.
      rec('s1', '2025-03-04', AttendanceStatus.absent,
          updatedAt: DateTime(2025, 3, 4, 8)),
      rec('s1', '2025-03-04', AttendanceStatus.present,
          updatedAt: DateTime(2025, 3, 4, 9)),
      // Friday (weekly off) record is kept.
      rec('s1', '2025-03-07', AttendanceStatus.present),
      // Other student and out-of-range records are ignored.
      rec('s2', '2025-03-01', AttendanceStatus.absent),
      rec('s1', '2025-03-15', AttendanceStatus.absent),
    ];

StudentAttendanceReport marchReport({
  Student? student,
  List<Attendance>? records,
  DateTime? maxDate,
}) =>
    StudentAttendanceReport.build(
      institution: institution,
      student: student ?? makeStudent(),
      className: 'Hifz A',
      startDate: DateTime(2025, 3, 1),
      endDate: DateTime(2025, 3, 10),
      records: records ?? marchRecords(),
      calendar: fridayOff,
      maxDate: maxDate ?? DateTime(2025, 12, 31),
      generatedAt: DateTime(2025, 3, 11, 10, 30),
    );

StudentAttendanceReportFonts loadTestFonts() {
  pw.Font font(String path) =>
      pw.Font.ttf(ByteData.sublistView(File(path).readAsBytesSync()));
  return StudentAttendanceReportFonts(
    arabicRegular: font(StudentAttendanceReportFonts.regularAsset),
    arabicBold: font(StudentAttendanceReportFonts.boldAsset),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
    await initializeDateFormatting('ar');
  });

  group('StudentAttendanceReport.build', () {
    test('summarises only this student within the period', () {
      final report = marchReport();
      final st = report.stats;
      expect(st.presentCount, 3); // 1st, 4th (deduplicated), 7th (Friday)
      expect(st.absentCount, 1);
      expect(st.leaveCount, 1);
      expect(st.notMarkedCount, 5); // 5, 6, 8, 9, 10
      expect(st.totalWorkingDays, 10);
      expect(st.attendancePercentage, 75.0);
      expect(st.recordingCompleteness, 50.0);
    });

    test('daily records list working days and marked off-days in order', () {
      final entries = marchReport().dailyEntries;
      expect(entries.map((e) => e.date.day).toList(),
          [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      expect(entries.map((e) => e.status).toList(), [
        AttendanceStatus.present,
        AttendanceStatus.absent,
        AttendanceStatus.leave,
        AttendanceStatus.present,
        null,
        null,
        AttendanceStatus.present,
        null,
        null,
        null,
      ]);
    });

    test('days before enrollment are not reported as not marked', () {
      final report = marchReport(
        student: makeStudent(createdAt: DateTime(2025, 3, 5)),
        records: const [],
      );
      expect(report.dailyEntries.map((e) => e.date.day).toList(),
          [5, 6, 8, 9, 10]);
      expect(report.dailyEntries.every((e) => e.isNotMarked), isTrue);
    });

    test('future days are excluded', () {
      final report = marchReport(maxDate: DateTime(2025, 3, 5));
      expect(report.dailyEntries.map((e) => e.date.day).toList(),
          [1, 2, 3, 4, 5]);
      expect(report.stats.notMarkedCount, 1);
    });
  });

  group('StudentAttendanceReportProvider', () {
    late FakeAttendanceRepository attendance;
    late FakeInstitutionRepository institutions;
    late FakeCalendarRepository calendar;
    String? institutionId;

    StudentAttendanceReportProvider makeProvider() =>
        StudentAttendanceReportProvider(
          getAttendanceForClassAndDateRange:
              GetAttendanceForClassAndDateRangeStrict(attendance),
          getInstitutionById: GetInstitutionById(institutions),
          institutionIdResolver: () => institutionId,
          calendarRepository: calendar,
        );

    Future<StudentAttendanceReportProvider> load({Student? student}) async {
      final provider = makeProvider();
      await provider.loadReport(
        student: student ?? makeStudent(),
        className: 'Hifz A',
        startDate: DateTime(2025, 3, 1),
        endDate: DateTime(2025, 3, 10),
      );
      return provider;
    }

    setUp(() {
      attendance = FakeAttendanceRepository(marchRecords());
      institutions = FakeInstitutionRepository(institution);
      calendar = FakeCalendarRepository(fridayOff);
      institutionId = 'inst1';
    });

    test('loads with the class-scoped date-range query and own institution',
        () async {
      final provider = await load();
      expect(provider.error, isNull);
      expect(provider.isLoading, isFalse);
      expect(attendance.rangeCalls, [
        ['c1', '2025-03-01', '2025-03-10'],
      ]);
      expect(institutions.requestedIds, ['inst1']);
      final report = provider.report!;
      expect(report.institution.name, 'Suffah Education');
      expect(report.className, 'Hifz A');
      expect(report.stats.presentCount, 3);
    });

    test('student without a class -> noClass, no attendance query', () async {
      final provider = await load(student: makeStudent(classId: ''));
      expect(provider.error, StudentAttendanceReportError.noClass);
      expect(provider.report, isNull);
      expect(attendance.rangeCalls, isEmpty);
    });

    test('missing institution context -> institutionUnavailable', () async {
      institutionId = null;
      final provider = await load();
      expect(provider.error, StudentAttendanceReportError.institutionUnavailable);
      expect(attendance.rangeCalls, isEmpty);
    });

    test('institution document missing or unreadable -> institutionUnavailable',
        () async {
      institutions.institution = null;
      expect((await load()).error,
          StudentAttendanceReportError.institutionUnavailable);

      institutions.error = Exception('permission-denied');
      expect((await load()).error,
          StudentAttendanceReportError.institutionUnavailable);
    });

    // Firebase / network / permission failures must not become an empty
    // report (the lenient shared query would mask them as []).
    for (final failure in <Object>[
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      TimeoutException('server read timed out'),
      StateError('Missing institution context'),
    ]) {
      test('attendance failure ($failure) -> loadFailed, no empty report',
          () async {
        attendance.error = failure;
        final provider = await load();
        expect(provider.error, StudentAttendanceReportError.loadFailed);
        expect(provider.report, isNull);
        expect(attendance.rangeCalls, hasLength(1));
        expect(attendance.lenientCalls, 0,
            reason: 'report must use the strict, non-masking query');
      });
    }

    test('successful empty result is a valid report, not an error', () async {
      attendance.records = [];
      final provider = await load();
      expect(provider.error, isNull);
      final report = provider.report!;
      expect(report.stats.totalRecordedDays, 0);
      expect(report.stats.notMarkedCount, 9); // March 1-10 minus Friday 7th
      expect(report.dailyEntries, hasLength(9));
      expect(report.dailyEntries.every((e) => e.isNotMarked), isTrue);
      expect(attendance.lenientCalls, 0);
    });

    test('calendar failure falls back to the default calendar', () async {
      calendar.error = Exception('offline');
      final provider = await load();
      expect(provider.error, isNull);
      expect(provider.report, isNotNull);
    });
  });

  group('StudentAttendanceReportPdf', () {
    late StudentAttendanceReportFonts fonts;

    setUpAll(() => fonts = loadTestFonts());

    /// Builds the PDF and returns its bytes and any missing-glyph warnings
    /// the pdf package prints.
    Future<(Uint8List, List<String>)> buildPdf(
      String lang,
      StudentAttendanceReport report,
    ) async {
      final warnings = <String>[];
      final l10n = lookupAppLocalizations(Locale(lang));
      final bytes = await runZoned(
        () => StudentAttendanceReportPdf.build(
          report: report,
          l10n: l10n,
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
      test('$lang: renders every glyph for Latin and Urdu/Arabic names',
          () async {
        // Urdu-script student data (incl. ٹ ڈ ڑ ں ھ ہ ے) and Latin data.
        final urduStudent = makeStudent(
          name: 'محمد ٹیپو ڈار',
          fatherName: 'عبداللہ گڑھی والے',
        );
        for (final student in [makeStudent(), urduStudent]) {
          final (bytes, warnings) =
              await buildPdf(lang, marchReport(student: student));
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          expect(warnings, isEmpty, reason: warnings.join('\n'));
        }
      });

      test('$lang: empty period renders the localized empty message', () async {
        final (bytes, warnings) = await buildPdf(
          lang,
          marchReport(
            student: makeStudent(createdAt: DateTime(2025, 4, 1)),
            records: const [],
          ),
        );
        expect(bytes.length, greaterThan(1000));
        expect(warnings, isEmpty, reason: warnings.join('\n'));
      });
    }

    test('file name is ASCII and does not include the student name', () {
      final name = StudentAttendanceReportPdf.fileName(
        marchReport(student: makeStudent(name: 'محمد')),
      );
      expect(name, 'attendance_report_12_20250301_20250310.pdf');
    });
  });

  group('StudentAttendanceReportScreen', () {
    Future<AuthProvider> authAs(String role) async {
      final repo = FakeAuthRepository()
        ..users['uid'] = AppUser(
          uid: 'uid',
          name: 'User',
          email: 'user@example.test',
          role: role,
          isActive: true,
          institutionId: 'inst1',
          teacherId: role == 'teacher' ? 't1' : null,
          studentId: role == 'student' ? 's1' : null,
          classId: role == 'student' ? 'c1' : null,
        );
      final auth = AuthProvider(
        loginUser: LoginUser(repo),
        logoutUser: LogoutUser(repo),
        getCurrentUser: GetCurrentUser(repo),
      );
      expect(await auth.fetchProfile('uid'), isTrue);
      return auth;
    }

    Future<void> pump(
      WidgetTester tester, {
      required AuthProvider auth,
      required StudentAttendanceReportProvider reports,
      required Student student,
      String lang = 'en',
    }) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StudentAttendanceReportProvider>.value(
              value: reports,
            ),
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
            home: StudentAttendanceReportScreen(
              student: student,
              className: 'Hifz A',
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    StudentAttendanceReportProvider reportsProvider(
      FakeAttendanceRepository attendance,
    ) =>
        StudentAttendanceReportProvider(
          getAttendanceForClassAndDateRange:
              GetAttendanceForClassAndDateRangeStrict(attendance),
          getInstitutionById:
              GetInstitutionById(FakeInstitutionRepository(institution)),
          institutionIdResolver: () => 'inst1',
          calendarRepository: FakeCalendarRepository(fridayOff),
        );

    testWidgets('student role is denied and nothing is loaded', (tester) async {
      final auth = await authAs('student');
      final attendance = FakeAttendanceRepository(marchRecords());
      await pump(tester,
          auth: auth,
          reports: reportsProvider(attendance),
          student: makeStudent());
      expect(find.text('Access Denied'), findsOneWidget);
      expect(find.byTooltip('Share Report'), findsNothing);
    });

    for (final (lang, role) in [('en', 'admin'), ('ur', 'teacher'), ('ar', 'admin')]) {
      testWidgets('$lang/$role: attendance failure shows localized error and retry',
          (tester) async {
        final l10n = lookupAppLocalizations(Locale(lang));
        final auth = await authAs(role);
        final attendance = FakeAttendanceRepository(marchRecords())
          ..error = FirebaseException(
            plugin: 'cloud_firestore',
            code: lang == 'ur' ? 'unavailable' : 'permission-denied',
          );
        await pump(tester,
            auth: auth,
            reports: reportsProvider(attendance),
            student: makeStudent(),
            lang: lang);
        expect(find.text(l10n.attendanceReportLoadError), findsOneWidget);
        expect(find.text(l10n.retry), findsOneWidget);
        expect(find.byTooltip(l10n.changePeriod), findsOneWidget);
        expect(attendance.rangeCalls.single[0], 'c1');
      });
    }

    testWidgets('student without class shows localized message, no retry',
        (tester) async {
      final auth = await authAs('admin');
      final attendance = FakeAttendanceRepository(marchRecords());
      await pump(tester,
          auth: auth,
          reports: reportsProvider(attendance),
          student: makeStudent(classId: ''),
          lang: 'ur');
      final l10n = lookupAppLocalizations(const Locale('ur'));
      expect(find.text(l10n.studentHasNoClassForReport), findsOneWidget);
      expect(find.text(l10n.retry), findsNothing);
      expect(attendance.rangeCalls, isEmpty);
    });
  });
}
