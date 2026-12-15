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
import 'package:madrasa_soffa/features/fees/domain/entities/fee_category.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_payment.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_record.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/fee_structure.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_override.dart';
import 'package:madrasa_soffa/features/fees/domain/entities/student_fee_report.dart';
import 'package:madrasa_soffa/features/fees/domain/repositories/fee_repository.dart';
import 'package:madrasa_soffa/features/fees/presentation/pdf/student_fee_report_pdf.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/admin_fee_provider.dart';
import 'package:madrasa_soffa/features/fees/presentation/providers/student_fee_report_provider.dart';
import 'package:madrasa_soffa/features/fees/presentation/screens/student_fee_report_screen.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution.dart';
import 'package:madrasa_soffa/features/institutions/domain/repositories/institution_repository.dart';
import 'package:madrasa_soffa/features/institutions/domain/usecases/get_institution_by_id.dart';
import 'package:madrasa_soffa/features/students/domain/entities/student.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

/// Returns what the institution-scoped Firestore queries would: all
/// categories, the class's structures, the student's overrides and payments.
class FakeFeeReportRepository implements StudentFeeReportRepository {
  List<FeeCategory> categories;
  List<FeeStructure> structures;
  List<StudentFeeOverride> overrides;
  List<FeePayment> payments;
  Object? error;
  final List<Map<String, String>> calls = [];

  FakeFeeReportRepository({
    required this.categories,
    required this.structures,
    required this.overrides,
    required this.payments,
  });

  @override
  Future<StudentFeeReportData> getStudentFeeReportData({
    required String studentId,
    required String classId,
  }) async {
    calls.add({'studentId': studentId, 'classId': classId});
    if (error != null) throw error!;
    return StudentFeeReportData(
      categories: categories,
      structures: structures.where((s) => s.classId == classId).toList(),
      overrides: overrides.where((o) => o.studentId == studentId).toList(),
      payments: payments.where((p) => p.studentId == studentId).toList(),
    );
  }
}

class FakeInstitutionRepository implements InstitutionRepository {
  Institution? institution;
  int calls = 0;
  FakeInstitutionRepository(this.institution);

  @override
  Future<Institution?> getInstitutionById(String institutionId) async {
    calls++;
    return institution;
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

final created = DateTime(2024, 1, 1);

FeeCategory category(String id, String en, String ur, String ar,
        {bool recurring = true, bool active = true}) =>
    FeeCategory(
      id: id,
      nameEn: en,
      nameUr: ur,
      nameAr: ar,
      isRecurring: recurring,
      isActive: active,
      institutionId: 'inst1',
      createdAt: created,
    );

final categories = [
  category('monthly', 'Monthly Tuition', 'ماہانہ ٹیوشن فیس', 'الرسوم الدراسية الشهرية'),
  category('admission', 'Admission', 'داخلہ فیس', 'رسوم القبول', recurring: false),
  category('old', 'Old Fee', 'پرانی فیس', 'رسوم قديمة', active: false),
];

FeeStructure structure(String categoryId, double amount,
        {String classId = 'c1', bool active = true}) =>
    FeeStructure(
      id: FeeStructure.buildId(classId: classId, categoryId: categoryId),
      institutionId: 'inst1',
      classId: classId,
      categoryId: categoryId,
      amount: amount,
      isActive: active,
      createdAt: created,
      updatedAt: created,
    );

FeePayment payment(
  String id,
  double amount,
  String date, {
  String? categoryId,
  String? billingMonth,
  String classId = 'c1',
  String studentId = 's1',
}) =>
    FeePayment(
      id: id,
      studentId: studentId,
      classId: classId,
      amount: amount,
      date: date,
      createdAt: DateTime.parse(date),
      recordedBy: 'admin',
      institutionId: 'inst1',
      categoryId: categoryId,
      billingMonth: billingMonth,
    );

List<FeePayment> samplePayments() => [
      payment('p1', 300, '2025-03-05', categoryId: 'monthly', billingMonth: '2025-03'),
      payment('p2', 100, '2025-03-02'), // no category: counted as monthly
      payment('p3', 800, '2025-02-04', categoryId: 'monthly', billingMonth: '2025-02'),
      payment('p4', 500, '2025-01-10', categoryId: 'admission', billingMonth: '2025-01'),
      // Previous class: outside the Fees screen's scope.
      payment('p5', 1000, '2025-03-01', categoryId: 'monthly', billingMonth: '2025-03', classId: 'c0'),
      payment('p6', 999, '2025-03-01', categoryId: 'monthly', billingMonth: '2025-03', studentId: 's2'),
    ];

FakeFeeReportRepository sampleRepo() => FakeFeeReportRepository(
      categories: categories,
      structures: [
        structure('monthly', 1000),
        structure('admission', 500),
        structure('old', 50), // inactive category: ignored
        structure('monthly', 5000, classId: 'c9'),
      ],
      overrides: [
        StudentFeeOverride(
          id: StudentFeeOverride.buildId(studentId: 's1', categoryId: 'monthly'),
          institutionId: 'inst1',
          studentId: 's1',
          categoryId: 'monthly',
          discountAmount: 200,
          createdAt: created,
          updatedAt: created,
        ),
      ],
      payments: samplePayments(),
    );

Student makeStudent({
  String classId = 'c1',
  String name = 'Ahmad Ali',
  String fatherName = 'Ali Khan',
  String? institutionId = 'inst1',
  bool isActive = true,
}) =>
    Student(
      id: 's1',
      name: name,
      fatherName: fatherName,
      classId: classId,
      rollNumber: '12',
      isActive: isActive,
      createdAt: DateTime(2024, 2, 1),
      institutionId: institutionId,
    );

AppUser user(String role,
        {bool active = true, String? institutionId = 'inst1'}) =>
    AppUser(
      uid: 'uid',
      name: 'User',
      email: 'user@example.test',
      role: role,
      isActive: active,
      institutionId: institutionId,
      teacherId: role == 'teacher' ? 't1' : null,
      studentId: role == 'student' ? 's1' : null,
      classId: role == 'student' ? 'c1' : null,
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
    await initializeDateFormatting('ar');
  });

  group('StudentFeeReportProvider', () {
    late FakeFeeReportRepository repo;
    late FakeInstitutionRepository institutionRepo;
    AppUser? currentUser;

    setUp(() {
      repo = sampleRepo();
      institutionRepo = FakeInstitutionRepository(institution);
      currentUser = user('admin');
    });

    Future<StudentFeeReportProvider> load({
      Student? student,
      int year = 2025,
      int month = 3,
      double? classMonthlyFee,
    }) async {
      final provider = StudentFeeReportProvider(
        repository: repo,
        getInstitutionById: GetInstitutionById(institutionRepo),
        institutionIdResolver: () => 'inst1',
        currentUserResolver: () => currentUser,
        clock: () => DateTime(2025, 3, 20, 10, 30),
      );
      await provider.loadReport(
        student: student ?? makeStudent(),
        className: 'Hifz A',
        classMonthlyFee: classMonthlyFee,
        year: year,
        month: month,
      );
      return provider;
    }

    test('admin: billing-month status per category from Firestore records',
        () async {
      final provider = await load();
      expect(provider.error, isNull);
      expect(repo.calls, [
        {'studentId': 's1', 'classId': 'c1'},
      ]);
      final report = provider.report!;
      final r = report.record;
      expect(report.billingMonthKey, '2025-03');
      expect(report.asOf, DateTime(2025, 3, 20, 10, 30));

      final monthly = r.categoryBalances.firstWhere((b) => b.categoryId == 'monthly');
      expect(monthly.baseFee, 1000);
      expect(monthly.effectiveFee, 800); // 1000 - 200 discount
      expect(monthly.paidAmount, 400); // 300 + 100 uncategorised, March only
      expect(monthly.remainingAmount, 400);
      expect(monthly.status, StudentFeeStatus.partial);

      final admission = r.categoryBalances.firstWhere((b) => b.categoryId == 'admission');
      expect(admission.isRecurring, isFalse);
      expect(admission.paidAmount, 500); // one-time: all payments in class
      expect(admission.status, StudentFeeStatus.paid);

      expect(r.categoryBalances.map((b) => b.categoryId), isNot(contains('old')));
      expect(r.totalFee, 1300);
      expect(r.paidAmount, 900);
      expect(r.remainingAmount, 400);
      expect(r.status, StudentFeeStatus.partial);
      // Previous-class (p5) and other-student (p6) payments are excluded.
      expect(r.allTimePaidAmount, 1700);
      expect(r.unclassifiedLegacyPaymentCount, 1);
      expect(r.unclassifiedLegacyPaidAmount, 100);
      expect(report.monthPayments.map((p) => p.id), ['p2', 'p1']);
    });

    test('matches the admin Fees screen calculation for the same data',
        () async {
      final report = (await load()).report!;
      final screen = AdminFeeProvider()
        ..setMonthYear(2025, 3)
        ..computeFees(
          classId: 'c1',
          students: [makeStudent()],
          firestorePayments:
              samplePayments().where((p) => p.classId == 'c1').toList(),
          feeCategories: categories,
          feeStructures: sampleRepo().structures,
          allStudentOverrides: sampleRepo().overrides,
          studentOverrides: AdminFeeProvider.buildActiveOverrideMap(
              categories, sampleRepo().overrides),
        );
      final expected = screen.filteredFeeRecords
          .firstWhere((r) => r.studentId == 's1');
      expect(report.record.totalFee, expected.totalFee);
      expect(report.record.paidAmount, expected.paidAmount);
      expect(report.record.remainingAmount, expected.remainingAmount);
      expect(report.record.status, expected.status);
      expect(report.record.allTimePaidAmount, expected.allTimePaidAmount);
    });

    test('another billing month uses that month\'s payments', () async {
      final report = (await load(month: 2)).report!;
      final monthly = report.record.categoryBalances
          .firstWhere((b) => b.categoryId == 'monthly');
      expect(monthly.paidAmount, 800);
      expect(monthly.status, StudentFeeStatus.paid);
      expect(report.record.status, StudentFeeStatus.paid);
      expect(report.monthPayments.map((p) => p.id), ['p3']);
    });

    test('class monthly fee is used only when no monthly structure exists',
        () async {
      repo
        ..categories = []
        ..structures = []
        ..overrides = []
        ..payments = [payment('p1', 500, '2025-03-03')];
      final r = (await load(classMonthlyFee: 1200)).report!.record;
      expect(r.categoryBalances, hasLength(1));
      expect(r.categoryBalances.single.categoryId,
          AdminFeeProvider.legacyMonthlyCategoryId);
      expect(r.totalFee, 1200);
      expect(r.paidAmount, 500);
      expect(r.remainingAmount, 700);
      expect(r.status, StudentFeeStatus.partial);
    });

    test('no fee configured -> Not Set, no invented amounts', () async {
      repo
        ..categories = []
        ..structures = []
        ..overrides = []
        ..payments = [];
      final report = (await load()).report!;
      expect(report.record.categoryBalances, isEmpty);
      expect(report.record.totalFee, isNull);
      expect(report.record.status, StudentFeeStatus.notSet);
      expect(report.monthPayments, isEmpty);
    });

    test('inactive student is still reported', () async {
      final provider = await load(student: makeStudent(isActive: false));
      expect(provider.error, isNull);
      expect(provider.report!.record.totalFee, 1300);
    });

    for (final (label, u) in [
      ('teacher', user('teacher')),
      ('student', user('student')),
      ('inactive admin', user('admin', active: false)),
      ('admin of another institution', user('admin', institutionId: 'inst2')),
      ('signed out', null),
    ]) {
      test('$label -> notAuthorized before any fee or institution read',
          () async {
        currentUser = u;
        final provider = await load();
        expect(provider.error, StudentFeeReportError.notAuthorized);
        expect(provider.report, isNull);
        expect(repo.calls, isEmpty);
        expect(institutionRepo.calls, 0);
      });
    }

    test('student without class -> noClass, nothing read', () async {
      final provider = await load(student: makeStudent(classId: ''));
      expect(provider.error, StudentFeeReportError.noClass);
      expect(repo.calls, isEmpty);
    });

    test('student of another institution -> institutionUnavailable, no fee read',
        () async {
      final provider = await load(student: makeStudent(institutionId: 'inst2'));
      expect(provider.error, StudentFeeReportError.institutionUnavailable);
      expect(repo.calls, isEmpty);
    });

    test('institution not readable -> institutionUnavailable, no fee read',
        () async {
      institutionRepo.institution = null;
      final provider = await load();
      expect(provider.error, StudentFeeReportError.institutionUnavailable);
      expect(repo.calls, isEmpty);
    });

    for (final failure in <Object>[
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      TimeoutException('server read timed out'),
    ]) {
      test('fee read failure ($failure) -> loadFailed, no report', () async {
        repo.error = failure;
        final provider = await load();
        expect(provider.error, StudentFeeReportError.loadFailed);
        expect(provider.report, isNull);
      });
    }
  });

  group('StudentFeeReportPdf', () {
    late ReportPdfFonts fonts;

    setUpAll(() {
      pw.Font font(String path) =>
          pw.Font.ttf(ByteData.sublistView(File(path).readAsBytesSync()));
      fonts = ReportPdfFonts(
        arabicRegular: font(ReportPdfFonts.regularAsset),
        arabicBold: font(ReportPdfFonts.boldAsset),
      );
    });

    Future<StudentFeeReport> report({
      FakeFeeReportRepository? repo,
      Student? student,
      double? classMonthlyFee,
    }) async {
      final provider = StudentFeeReportProvider(
        repository: repo ?? sampleRepo(),
        getInstitutionById:
            GetInstitutionById(FakeInstitutionRepository(institution)),
        institutionIdResolver: () => 'inst1',
        currentUserResolver: () => user('admin'),
        clock: () => DateTime(2025, 3, 20, 10, 30),
      );
      await provider.loadReport(
        student: student ?? makeStudent(),
        className: 'Hifz A',
        classMonthlyFee: classMonthlyFee,
        year: 2025,
        month: 3,
      );
      return provider.report!;
    }

    Future<(Uint8List, List<String>)> buildPdf(
      String lang,
      StudentFeeReport r,
    ) async {
      final warnings = <String>[];
      final bytes = await runZoned(
        () => StudentFeeReportPdf.build(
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
      test('$lang: renders all glyphs (categories, Urdu names, legacy, empty)',
          () async {
        final cases = [
          await report(),
          await report(
            student: makeStudent(
                name: 'محمد ٹیپو ڈار', fatherName: 'عبداللہ گڑھی والے'),
          ),
          await report(
            classMonthlyFee: 1200,
            repo: FakeFeeReportRepository(
              categories: [],
              structures: [],
              overrides: [],
              payments: [payment('p1', 500.5, '2025-03-03')],
            ),
          ),
          await report(
            repo: FakeFeeReportRepository(
                categories: [], structures: [], overrides: [], payments: []),
          ),
        ];
        for (final r in cases) {
          final (bytes, warnings) = await buildPdf(lang, r);
          expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
          expect(warnings, isEmpty, reason: warnings.join('\n'));
        }
      });
    }

    test('amounts use the app currency format; statuses are localized', () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(StudentFeeReportPdf.amount(en, 1300), en.currencyFormat('1300'));
      expect(StudentFeeReportPdf.amount(en, 500.5), en.currencyFormat('500.50'));
      final ur = lookupAppLocalizations(const Locale('ur'));
      expect(StudentFeeReportPdf.statusLabel(ur, StudentFeeStatus.partial),
          ur.partial);
      expect(StudentFeeReportPdf.statusLabel(ur, StudentFeeStatus.notSet),
          ur.feeNotSet);
    });

    test('file name is ASCII with billing month, without the student name',
        () async {
      expect(
        StudentFeeReportPdf.fileName(
            await report(student: makeStudent(name: 'محمد'))),
        'fee_report_12_2025-03.pdf',
      );
    });
  });

  group('StudentFeeReportScreen', () {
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

    Future<FakeFeeReportRepository> pump(
      WidgetTester tester, {
      required AppUser u,
      Object? error,
      String lang = 'en',
    }) async {
      final auth = await authAs(u);
      final repo = sampleRepo()..error = error;
      final reports = StudentFeeReportProvider(
        repository: repo,
        getInstitutionById:
            GetInstitutionById(FakeInstitutionRepository(institution)),
        institutionIdResolver: () => 'inst1',
        currentUserResolver: () => auth.appUser,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ChangeNotifierProvider<StudentFeeReportProvider>.value(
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
            home: StudentFeeReportScreen(
              student: makeStudent(),
              className: 'Hifz A',
              classMonthlyFee: null,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return repo;
    }

    for (final role in ['teacher', 'student']) {
      testWidgets('$role is denied and no fee data is requested',
          (tester) async {
        final repo = await pump(tester, u: user(role));
        expect(find.text('Access Denied'), findsOneWidget);
        expect(find.byTooltip('Share Report'), findsNothing);
        expect(repo.calls, isEmpty);
      });
    }

    for (final lang in ['en', 'ur', 'ar']) {
      testWidgets('$lang: load failure shows localized error + retry',
          (tester) async {
        final l10n = lookupAppLocalizations(Locale(lang));
        await pump(tester,
            u: user('admin'),
            lang: lang,
            error: FirebaseException(
                plugin: 'cloud_firestore', code: 'permission-denied'));
        expect(find.text(l10n.feeReportLoadError), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, l10n.retry), findsOneWidget);
        expect(find.textContaining(l10n.reportBillingMonth), findsOneWidget);
      });
    }

    testWidgets('month navigation: no future months; previous month reloads',
        (tester) async {
      final repo = await pump(tester,
          u: user('admin'),
          error: FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
      expect(repo.calls, hasLength(1));
      final next = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.chevron_right));
      expect(next.onPressed, isNull);

      final now = DateTime.now();
      final prev = DateTime(now.year, now.month - 1);
      await tester.tap(find.byTooltip('Previous Month'));
      await tester.pump();
      await tester.pump();
      expect(repo.calls, hasLength(2));
      expect(
        find.text('Billing Month: ${DateFormatHelper.yMMMM(prev)}'),
        findsOneWidget,
      );
    });
  });
}

/// Mirrors the screen's month label formatting for the English locale.
class DateFormatHelper {
  static String yMMMM(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}
