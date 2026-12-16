import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/features/auth/data/datasources/account_management_remote_data_source.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/process_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/request_account_deletion.dart';
import 'package:madrasa_soffa/features/auth/domain/usecases/watch_pending_deletion_requests.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/account_deletion_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/screens/account_deletion_requests_screen.dart';
import 'package:madrasa_soffa/features/auth/presentation/widgets/account_action_dialogs.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class FakeDeletionRepository implements AccountManagementRepository {
  int ownRequests = 0;
  final List<String> processed = [];
  final List<String?> watchedInstitutions = [];
  String? failWith;
  final StreamController<List<AccountDeletionRequest>> controller =
      StreamController<List<AccountDeletionRequest>>.broadcast();

  @override
  Future<void> setAccountActiveStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  }) async {}

  @override
  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  }) async {}

  @override
  Future<void> requestOwnAccountDeletion() async {
    if (failWith != null) throw Exception(failWith);
    ownRequests += 1;
  }

  @override
  Future<void> processAccountDeletion(String uid) async {
    if (failWith != null) throw Exception(failWith);
    processed.add(uid);
  }

  @override
  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  }) {
    watchedInstitutions.add(institutionId);
    return controller.stream;
  }
}

AccountDeletionProvider buildProvider(FakeDeletionRepository repo) {
  return AccountDeletionProvider(
    requestAccountDeletion: RequestAccountDeletion(repo),
    processAccountDeletion: ProcessAccountDeletion(repo),
    watchPendingDeletionRequests: WatchPendingDeletionRequests(repo),
  );
}

final _requested = DateTime(2026, 12, 1);
final _due = DateTime(2026, 12, 31);

AccountDeletionRequest request(String uid, String role, String name) {
  return AccountDeletionRequest(
    uid: uid,
    institutionId: 'inst_a',
    role: role,
    name: name,
    requestedAt: _requested,
    dueAt: _due,
  );
}

void main() {
  group('AccountDeletionProvider', () {
    test('requestOwnDeletion succeeds and clears submitting state', () async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);

      final result = await provider.requestOwnDeletion();

      expect(result, isTrue);
      expect(repo.ownRequests, 1);
      expect(provider.isSubmitting, isFalse);
      expect(provider.error, isNull);
    });

    test('requestOwnDeletion keeps the last-admin error code', () async {
      final repo = FakeDeletionRepository()
        ..failWith = AccountManagementErrorCodes.lastAdmin;
      final provider = buildProvider(repo);

      expect(await provider.requestOwnDeletion(), isFalse);
      expect(provider.error, AccountManagementErrorCodes.lastAdmin);
    });

    test('unexpected errors become the generic failure code', () async {
      final repo = FakeDeletionRepository()..failWith = 'socket closed';
      final provider = buildProvider(repo);

      expect(await provider.requestOwnDeletion(), isFalse);
      expect(provider.error, AccountManagementErrorCodes.failed);
    });

    test('watchRequests passes the institution and publishes the list',
        () async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);

      provider.watchRequests(institutionId: 'inst_a');
      expect(provider.isLoadingRequests, isTrue);
      expect(repo.watchedInstitutions, ['inst_a']);

      repo.controller.add([request('u1', 'student', 'Ali')]);
      await Future<void>.delayed(Duration.zero);

      expect(provider.isLoadingRequests, isFalse);
      expect(provider.requests.single.uid, 'u1');
      provider.dispose();
    });

    test('a stream error shows the error state', () async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);

      provider.watchRequests();
      repo.controller.addError(Exception('permission-denied'));
      await Future<void>.delayed(Duration.zero);

      expect(provider.requestsError, AccountManagementErrorCodes.failed);
      expect(provider.isLoadingRequests, isFalse);
      provider.dispose();
    });

    test('processRequest completes and maps a server refusal', () async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);

      expect(await provider.processRequest('u1'), isTrue);
      expect(repo.processed, ['u1']);
      expect(provider.processingUid, isNull);

      repo.failWith = AccountManagementErrorCodes.adminRequestNeedsSuperAdmin;
      expect(await provider.processRequest('u2'), isFalse);
      expect(provider.error,
          AccountManagementErrorCodes.adminRequestNeedsSuperAdmin);
    });
  });

  group('AccountManagementRemoteDataSourceImpl', () {
    String map(String code, [String? message]) =>
        AccountManagementRemoteDataSourceImpl.mapErrorCode(code, message);

    test('maps the deletion error codes', () {
      expect(map('failed-precondition', 'last-admin'),
          AccountManagementErrorCodes.lastAdmin);
      expect(map('failed-precondition', 'deletion-requested'),
          AccountManagementErrorCodes.deletionRequested);
      expect(map('failed-precondition', 'account-deleted'),
          AccountManagementErrorCodes.accountDeleted);
      expect(map('failed-precondition', 'request-not-pending'),
          AccountManagementErrorCodes.requestNotPending);
      expect(map('permission-denied', 'admin-request-needs-super-admin'),
          AccountManagementErrorCodes.adminRequestNeedsSuperAdmin);
      expect(map('permission-denied', 'other'),
          AccountManagementErrorCodes.permissionDenied);
    });

    test('reads a deletion request document', () {
      final r = AccountManagementRemoteDataSourceImpl.deletionRequestFromMap(
        'uid_1',
        {
          'institutionId': 'inst_a',
          'role': 'teacher',
          'name': 'Ahmad',
          'requestedAt': Timestamp.fromDate(_requested),
          'dueAt': Timestamp.fromDate(_due),
        },
      );
      expect(r.uid, 'uid_1');
      expect(r.role, 'teacher');
      expect(r.requestedAt, _requested);
      expect(r.dueAt, _due);
    });

    test('tolerates missing fields', () {
      final r =
          AccountManagementRemoteDataSourceImpl.deletionRequestFromMap('u', {});
      expect(r.name, '');
      expect(r.dueAt, isNull);
    });
  });

  Widget host(Locale locale, Widget child, {AccountDeletionProvider? provider}) {
    final app = MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LocaleProvider()..setLocale(locale),
        ),
        if (provider != null)
          ChangeNotifierProvider<AccountDeletionProvider>.value(
            value: provider,
          ),
      ],
      child: app,
    );
  }

  group('Deletion dialogs', () {
    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      testWidgets(
          'request dialog needs the acknowledgement (${locale.languageCode})',
          (tester) async {
        bool? result;
        late AppLocalizations l10n;
        await tester.pumpWidget(host(
          locale,
          Scaffold(
            body: Builder(builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return ElevatedButton(
                onPressed: () async {
                  result = await showRequestAccountDeletionDialog(context);
                },
                child: const Text('open'),
              );
            }),
          ),
        ));

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.text(l10n.deleteAccountDialogTitle), findsOneWidget);
        expect(find.text(l10n.deleteAccountDialogMessage), findsOneWidget);

        ElevatedButton requestButton() => tester.widget<ElevatedButton>(
              find.byKey(const Key('deleteAccountRequestButton')),
            );
        expect(requestButton().onPressed, isNull);

        await tester.tap(find.byKey(const Key('deleteAccountAcknowledge')));
        await tester.pump();
        expect(requestButton().onPressed, isNotNull);

        await tester.tap(find.byKey(const Key('deleteAccountRequestButton')));
        await tester.pumpAndSettle();
        expect(result, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('deletion error codes are localized (${locale.languageCode})',
          (tester) async {
        late AppLocalizations l10n;
        await tester.pumpWidget(host(
          locale,
          Builder(builder: (context) {
            l10n = AppLocalizations.of(context)!;
            return const SizedBox();
          }),
        ));

        expect(
            accountActionErrorMessage(l10n, AccountManagementErrorCodes.lastAdmin),
            l10n.lastAdminDeletionError);
        expect(
            accountActionErrorMessage(
                l10n, AccountManagementErrorCodes.deletionRequested),
            l10n.deletionRequestedReactivateError);
        expect(
            accountActionErrorMessage(
                l10n, AccountManagementErrorCodes.accountDeleted),
            l10n.accountDeletedError);
        expect(
            accountActionErrorMessage(
                l10n, AccountManagementErrorCodes.adminRequestNeedsSuperAdmin),
            l10n.adminRequestNeedsSuperAdminError);
        expect(
            accountActionErrorMessage(
                l10n, AccountManagementErrorCodes.requestNotPending),
            l10n.requestNotPendingError);
        expect(l10n.completeDeletionMessage('Ali'), contains('Ali'));
        expect(l10n.deletionDueOn('1 Jan'), contains('1 Jan'));
      });
    }

    testWidgets('cancelling the request dialog returns false', (tester) async {
      bool? result;
      await tester.pumpWidget(host(
        const Locale('en'),
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showRequestAccountDeletionDialog(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });

  group('AccountDeletionRequestsScreen', () {
    testWidgets('shows the empty state', (tester) async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);
      await tester.pumpWidget(host(
        const Locale('en'),
        const AccountDeletionRequestsScreen(institutionId: 'inst_a'),
        provider: provider,
      ));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repo.controller.add([]);
      await tester.pumpAndSettle();
      expect(find.text('No pending deletion requests'), findsOneWidget);
      expect(repo.watchedInstitutions, ['inst_a']);
    });

    testWidgets('Admin completes a student request; Admin requests stay with '
        'the Super Admin', (tester) async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);
      await tester.pumpWidget(host(
        const Locale('en'),
        const AccountDeletionRequestsScreen(institutionId: 'inst_a'),
        provider: provider,
      ));
      await tester.pump();
      repo.controller.add([
        request('uid_student', 'student', 'Bilal'),
        request('uid_admin', 'admin', 'Hamza'),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Bilal'), findsOneWidget);
      expect(find.text('Hamza'), findsOneWidget);
      expect(find.text('Requested: 1 Dec 2026'), findsNWidgets(2));
      expect(find.text('Automatic deletion: 31 Dec 2026'), findsNWidgets(2));
      // Only the student request can be completed by an institution Admin.
      expect(find.text('Delete now'), findsOneWidget);
      expect(
        find.text(
            'Deletion requests from admin accounts are handled by the super admin.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Delete now'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this account now?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete now').last);
      await tester.pumpAndSettle();

      expect(repo.processed, ['uid_student']);
      expect(find.text('Account deleted'), findsOneWidget);
    });

    testWidgets('Super Admin view can complete Admin requests', (tester) async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);
      await tester.pumpWidget(host(
        const Locale('ur'),
        const AccountDeletionRequestsScreen(),
        provider: provider,
      ));
      await tester.pump();
      repo.controller.add([request('uid_admin', 'admin', 'Hamza')]);
      await tester.pumpAndSettle();

      expect(repo.watchedInstitutions, [null]);
      expect(find.byIcon(Icons.delete_forever), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows an error state with retry', (tester) async {
      final repo = FakeDeletionRepository();
      final provider = buildProvider(repo);
      await tester.pumpWidget(host(
        const Locale('ar'),
        const AccountDeletionRequestsScreen(institutionId: 'inst_a'),
        provider: provider,
      ));
      await tester.pump();
      repo.controller.addError(Exception('offline'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.refresh), findsOneWidget);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(repo.watchedInstitutions.length, 2);
    });
  });

  group('AccountDeletionLinkTile', () {
    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      testWidgets('opens the deletion page (${locale.languageCode})',
          (tester) async {
        final opened = <Uri>[];
        late AppLocalizations l10n;
        await tester.pumpWidget(host(
          locale,
          Scaffold(
            body: Builder(builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return AccountDeletionLinkTile(
                launcher: (uri) async {
                  opened.add(uri);
                  return true;
                },
              );
            }),
          ),
        ));
        await tester.pumpAndSettle();

        expect(find.text(l10n.deleteMyAccount), findsOneWidget);
        expect(find.text(l10n.deleteMyAccountSubtitle), findsOneWidget);
        await tester.tap(find.byKey(const Key('deleteMyAccountTile')));
        await tester.pumpAndSettle();

        expect(opened, [
          Uri.parse(
              'https://muhammadzahidullah.github.io/madrasa_sofa/delete-account/'),
        ]);
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets(
          'shows a localized error when the page cannot be opened '
          '(${locale.languageCode})', (tester) async {
        late AppLocalizations l10n;
        await tester.pumpWidget(host(
          locale,
          Scaffold(
            body: Builder(builder: (context) {
              l10n = AppLocalizations.of(context)!;
              return AccountDeletionLinkTile(launcher: (_) async => false);
            }),
          ),
        ));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('deleteMyAccountTile')));
        await tester.pump();

        expect(find.text(l10n.deleteAccountPageOpenFailed), findsOneWidget);
      });
    }
  });
}
