import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';

/// The kinds of institution accounts an Admin can deactivate, reactivate or
/// permanently delete.
enum ManagedAccountType { teacher, student }

/// Account lifecycle operations. They run on the server (Cloud Functions)
/// because they also change Firebase Auth accounts, which a client cannot do
/// for other users.
abstract class AccountManagementRepository {
  /// Soft-deactivates (`isActive == false`) or reactivates an account.
  /// History (attendance, marks, fees, progress) is never deleted.
  Future<void> setAccountActiveStatus({
    required ManagedAccountType type,
    required String id,
    required bool isActive,
  });

  /// Permanently deletes a deactivated account that has no history.
  Future<void> permanentlyDeleteAccount({
    required ManagedAccountType type,
    required String id,
  });

  /// The signed-in user asks for their own account to be deleted. Sign-in is
  /// turned off immediately; deletion is completed by an Admin or
  /// automatically after 30 days.
  Future<void> requestOwnAccountDeletion();

  /// Completes the pending deletion request of the user [uid].
  Future<void> processAccountDeletion(String uid);

  /// Pending deletion requests of [institutionId], or of every institution
  /// when it is null (Super Admin), soonest due first.
  Stream<List<AccountDeletionRequest>> watchPendingDeletionRequests({
    String? institutionId,
  });
}

/// Error codes returned by account lifecycle operations. The presentation
/// layer maps them to localized messages.
class AccountManagementErrorCodes {
  static const accountHasHistory = 'account-has-history';
  static const accountMustBeDeactivated = 'account-must-be-deactivated';
  static const permissionDenied = 'permission-denied';
  static const notFound = 'account-not-found';
  static const failed = 'account-action-failed';
  static const lastAdmin = 'last-admin';
  static const deletionRequested = 'deletion-requested';
  static const accountDeleted = 'account-deleted';
  static const adminRequestNeedsSuperAdmin = 'admin-request-needs-super-admin';
  static const requestNotPending = 'request-not-pending';
}
