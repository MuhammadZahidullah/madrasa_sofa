import 'package:cloud_functions/cloud_functions.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';

/// Calls the account lifecycle Cloud Functions (`setAccountStatus` and
/// `permanentlyDeleteAccount`). Failures are rethrown as an [Exception] whose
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
}

class AccountManagementRemoteDataSourceImpl
    implements AccountManagementRemoteDataSource {
  final FirebaseFunctions? _functions;
  final String region;

  AccountManagementRemoteDataSourceImpl({
    FirebaseFunctions? functions,
    this.region = 'us-central1',
  }) : _functions = functions;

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
        return AccountManagementErrorCodes.failed;
      case 'permission-denied':
      case 'unauthenticated':
        return AccountManagementErrorCodes.permissionDenied;
      case 'not-found':
        return AccountManagementErrorCodes.notFound;
      default:
        return AccountManagementErrorCodes.failed;
    }
  }
}
