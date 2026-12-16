import 'package:flutter/material.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/features/auth/domain/repositories/account_management_repository.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Maps an account lifecycle error code to a localized message. Unknown
/// errors are returned unchanged so existing error reporting is preserved.
String accountActionErrorMessage(AppLocalizations l10n, String? error) {
  switch (error) {
    case AccountManagementErrorCodes.accountHasHistory:
      return l10n.accountHasHistoryError;
    case AccountManagementErrorCodes.accountMustBeDeactivated:
      return l10n.accountMustBeDeactivatedError;
    case AccountManagementErrorCodes.permissionDenied:
      return l10n.permissionDenied;
    case AccountManagementErrorCodes.notFound:
      return l10n.accountNotFoundError;
    case AccountManagementErrorCodes.lastAdmin:
      return l10n.lastAdminDeletionError;
    case AccountManagementErrorCodes.deletionRequested:
      return l10n.deletionRequestedReactivateError;
    case AccountManagementErrorCodes.accountDeleted:
      return l10n.accountDeletedError;
    case AccountManagementErrorCodes.adminRequestNeedsSuperAdmin:
      return l10n.adminRequestNeedsSuperAdminError;
    case AccountManagementErrorCodes.requestNotPending:
      return l10n.requestNotPendingError;
    case AccountManagementErrorCodes.failed:
    case null:
      return l10n.accountActionFailed;
    default:
      return error;
  }
}

/// Confirmation for a soft deactivation. Returns true when confirmed.
Future<bool> showDeactivateAccountDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.deactivate),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Confirmation for reactivating an account. Returns true when confirmed.
Future<bool> showReactivateAccountDialog(
  BuildContext context, {
  required String name,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.reactivateAccountTitle),
      content: Text(l10n.reactivateAccountConfirmation(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.reactivate),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Confirmation for permanent deletion. The Admin must type the account's
/// name exactly before the delete button is enabled. Returns true when
/// confirmed.
Future<bool> showPermanentDeleteDialog(
  BuildContext context, {
  required String name,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => _PermanentDeleteDialog(name: name),
  );
  return confirmed == true;
}

class _PermanentDeleteDialog extends StatefulWidget {
  final String name;

  const _PermanentDeleteDialog({required this.name});

  @override
  State<_PermanentDeleteDialog> createState() => _PermanentDeleteDialogState();
}

class _PermanentDeleteDialogState extends State<_PermanentDeleteDialog> {
  final _controller = TextEditingController();
  bool _matches = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.permanentDeleteTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.permanentDeleteWarning(widget.name)),
            const SizedBox(height: 16),
            TextField(
              key: const Key('permanentDeleteConfirmField'),
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.typeNameToConfirm(widget.name),
              ),
              onChanged: (value) => setState(
                () => _matches = value.trim() == widget.name.trim(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const Key('permanentDeleteConfirmButton'),
          onPressed: _matches ? () => Navigator.pop(context, true) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.deletePermanently),
        ),
      ],
    );
  }
}

/// Confirmation for a user asking to delete their own account. Explains what
/// is deleted and what the institution keeps; the user must tick an
/// acknowledgement before the request button is enabled. Returns true when
/// confirmed.
Future<bool> showRequestAccountDeletionDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => const _RequestAccountDeletionDialog(),
  );
  return confirmed == true;
}

class _RequestAccountDeletionDialog extends StatefulWidget {
  const _RequestAccountDeletionDialog();

  @override
  State<_RequestAccountDeletionDialog> createState() =>
      _RequestAccountDeletionDialogState();
}

class _RequestAccountDeletionDialogState
    extends State<_RequestAccountDeletionDialog> {
  bool _acknowledged = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.deleteAccountDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteAccountDialogMessage),
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const Key('deleteAccountAcknowledge'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _acknowledged,
              title: Text(l10n.deleteAccountConfirmCheckbox),
              onChanged: (value) =>
                  setState(() => _acknowledged = value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          key: const Key('deleteAccountRequestButton'),
          onPressed: _acknowledged ? () => Navigator.pop(context, true) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.requestDeletion),
        ),
      ],
    );
  }
}

/// Confirmation for an Admin completing someone's deletion request now.
/// Returns true when confirmed.
Future<bool> showCompleteDeletionDialog(
  BuildContext context, {
  required String name,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.completeDeletionTitle),
      content: Text(l10n.completeDeletionMessage(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.completeDeletion),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Public page where any signed-in user (Admin, Teacher, Student or Super
/// Admin) requests account deletion. V1 handles these requests manually.
const String accountDeletionRequestUrl =
    'https://muhammadzahidullah.github.io/madrasa_sofa/delete-account/';

/// Opens a URL in the external browser. Returns false when it cannot be opened.
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchExternalUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Profile/settings entry that opens the account deletion request page in the
/// browser.
class AccountDeletionLinkTile extends StatelessWidget {
  final ExternalUrlLauncher launcher;

  const AccountDeletionLinkTile({
    super.key = const Key('deleteMyAccountTile'),
    this.launcher = _launchExternalUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.person_remove_outlined, color: Colors.redAccent),
      title: Text(
        l10n.deleteMyAccount,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.redAccent,
        ),
      ),
      subtitle: Text(l10n.deleteMyAccountSubtitle),
      trailing: const Icon(Icons.open_in_new),
      onTap: () async {
        final opened = await launcher(Uri.parse(accountDeletionRequestUrl));
        if (!opened && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.deleteAccountPageOpenFailed),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
    );
  }
}
