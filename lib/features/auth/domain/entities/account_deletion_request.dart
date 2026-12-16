/// A pending request by a user to delete their own account. Created by the
/// `requestAccountDeletion` Cloud Function; completed by an Admin (Super
/// Admin for Admin accounts) or automatically once [dueAt] has passed.
class AccountDeletionRequest {
  final String uid;
  final String institutionId;
  final String role;
  final String name;
  final DateTime? requestedAt;
  final DateTime? dueAt;

  const AccountDeletionRequest({
    required this.uid,
    required this.institutionId,
    required this.role,
    required this.name,
    this.requestedAt,
    this.dueAt,
  });
}
