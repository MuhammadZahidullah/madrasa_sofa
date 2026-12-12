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
}

/// Error codes returned by account lifecycle operations. The presentation
/// layer maps them to localized messages.
class AccountManagementErrorCodes {
  static const accountHasHistory = 'account-has-history';
  static const accountMustBeDeactivated = 'account-must-be-deactivated';
  static const permissionDenied = 'permission-denied';
  static const notFound = 'account-not-found';
  static const failed = 'account-action-failed';
}
