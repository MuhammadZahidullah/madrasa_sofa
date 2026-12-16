import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

/// Calls the account lifecycle Cloud Functions (`setAccountStatus`,
/// `permanentlyDeleteAccount`, `requestAccountDeletion` and
/// `processAccountDeletion`) and reads pending `accountDeletionRequests`
/// (read-only for clients). Failures are rethrown as an [Exception] whose
/// message is one of [AccountManagementErrorCodes].
abstract class AccountManagementRemoteDataSource {
  Future<void> setAccountStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  });

  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  });

  Future<void> requestOwnAccountDeletion();

  Future<void> processAccountDeletion(String uid);

  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  });
}

class AccountManagementRemoteDataSourceImpl
    implements AccountManagementRemoteDataSource {
  final FirebaseFunctions? _functions;
  final FirebaseFirestore? _firestore;
  final String region;

  AccountManagementRemoteDataSourceImpl({
    FirebaseFunctions? functions,
    FirebaseFirestore? firestore,
    this.region = 'us-central1',
  })  : _functions = functions,
        _firestore = firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  // Resolved lazily so constructing the data source never requires an
  // initialized Firebase app.
  FirebaseFunctions get _callableFunctions =>
      _functions ?? FirebaseFunctions.instanceFor(region: region);

  @override
  Future<void> setAccountStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  }) {
    return _call('setAccountStatus', {
      'targetType': type.name,
      'targetId': id,
      'isActive': isActive,
    });
  }

  @override
  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  }) {
    return _call('permanentlyDeleteAccount', {
      'targetType': type.name,
      'targetId': id,
      'confirmTargetId': id,
    });
  }

  @override
  Future<void> requestOwnAccountDeletion() {
    return _call('requestAccountDeletion', {'confirm': true});
  }

  @override
  Future<void> processAccountDeletion(String uid) {
    return _call('processAccountDeletion', {'uid': uid});
  }

  @override
  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  }) {
    Query<Map<String, dynamic>> query = _db
        .collection('accountDeletionRequests')
        .where('status', isEqualTo: 'pending');
    if (institutionId != null) {
      query = query.where('institutionId', isEqualTo: institutionId);
    }
    return query.snapshots().map((snapshot) {
      final requests = snapshot.docs
          .map((doc) => deletionRequestFromMap(doc.id, doc.data()))
          .toList();
      requests.sort((a, b) {
        final aDue = a.dueAt ?? DateTime(9999);
        final bDue = b.dueAt ?? DateTime(9999);
        return aDue.compareTo(bDue);
      });
      return requests;
    });
  }

  /// Builds an [AccountDeletionRequest] from a Firestore document.
  static AccountDeletionRequest deletionRequestFromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    DateTime? asDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return AccountDeletionRequest(
      uid: id,
      institutionId: data['institutionId'] as String? ?? '',
      role: data['role'] as String? ?? '',
      name: data['name'] as String? ?? '',
      requestedAt: asDate(data['requestedAt']),
      dueAt: asDate(data['dueAt']),
    );
  }

  Future<void> _call(String name, Map<String, dynamic> payload) async {
    try {
      final result =
          await _callableFunctions.httpsCallable(name).call<dynamic>(payload);
      final data = result.data;
      if (data is! Map || data['success'] != true) {
        throw Exception(AccountManagementErrorCodes.failed);
      }
    } on FirebaseFunctionsException catch (e) {
      throw Exception(mapErrorCode(e.code, e.message));
    }
  }

  /// Maps a Cloud Function error to an [AccountManagementErrorCodes] value.
  static String mapErrorCode(String code, String? message) {
    switch (code) {
      case 'failed-precondition':
        if (message == AccountManagementErrorCodes.accountHasHistory) {
          return AccountManagementErrorCodes.accountHasHistory;
        }
        if (message == AccountManagementErrorCodes.accountMustBeDeactivated) {
          return AccountManagementErrorCodes.accountMustBeDeactivated;
        }
        if (message == AccountManagementErrorCodes.lastAdmin) {
          return AccountManagementErrorCodes.lastAdmin;
        }
        if (message == AccountManagementErrorCodes.deletionRequested) {
          return AccountManagementErrorCodes.deletionRequested;
        }
        if (message == AccountManagementErrorCodes.accountDeleted) {
          return AccountManagementErrorCodes.accountDeleted;
        }
        if (message == AccountManagementErrorCodes.requestNotPending) {
          return AccountManagementErrorCodes.requestNotPending;
        }
        return AccountManagementErrorCodes.failed;
      case 'permission-denied':
        if (message ==
            AccountManagementErrorCodes.adminRequestNeedsSuperAdmin) {
          return AccountManagementErrorCodes.adminRequestNeedsSuperAdmin;
        }
        return AccountManagementErrorCodes.permissionDenied;
      case 'unauthenticated':
        return AccountManagementErrorCodes.permissionDenied;
      case 'not-found':
        return AccountManagementErrorCodes.notFound;
      default:
        return AccountManagementErrorCodes.failed;
    }
  }
}
