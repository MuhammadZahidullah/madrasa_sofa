import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/account_deletion_request.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/account_deletion_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/widgets/account_action_dialogs.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

/// Pending account deletion requests. An Admin sees their institution's
/// requests ([institutionId] set); a Super Admin sees every institution's
/// requests ([institutionId] null). Requests not completed here are completed
/// automatically on their due date.
class AccountDeletionRequestsScreen extends StatefulWidget {
  final String? institutionId;

  const AccountDeletionRequestsScreen({super.key, this.institutionId});

  @override
  State<AccountDeletionRequestsScreen> createState() =>
      _AccountDeletionRequestsScreenState();
}

class _AccountDeletionRequestsScreenState
    extends State<AccountDeletionRequestsScreen> {
  late final AccountDeletionProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<AccountDeletionProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.watchRequests(institutionId: widget.institutionId);
    });
  }

  @override
  void dispose() {
    _provider.stopWatching();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<AccountDeletionProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountDeletionRequests)),
      body: SafeArea(child: _buildBody(context, provider, l10n)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AccountDeletionProvider provider,
    AppLocalizations l10n,
  ) {
    if (provider.isLoadingRequests && provider.requests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.requestsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                accountActionErrorMessage(l10n, provider.requestsError),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () =>
                    provider.watchRequests(institutionId: widget.institutionId),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user_outlined,
                  size: 56, color: Colors.grey.shade500),
              const SizedBox(height: 12),
              Text(
                l10n.noPendingDeletionRequests,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final languageCode =
        context.watch<LocaleProvider>().locale.languageCode;
    final dateFormat = DateFormat('d MMM yyyy', languageCode);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _buildRequestCard(
        context,
        provider,
        provider.requests[index],
        l10n,
        dateFormat,
      ),
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    AccountDeletionProvider provider,
    AccountDeletionRequest request,
    AppLocalizations l10n,
    DateFormat dateFormat,
  ) {
    final name = request.name.isNotEmpty ? request.name : l10n.notAssigned;
    final isProcessing = provider.processingUid == request.uid;
    // Admin accounts are completed by the Super Admin only.
    final canProcess = widget.institutionId == null || request.role != 'admin';

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person_remove_outlined,
                    color: Colors.redAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(
                  label: Text(_localizedRole(request.role, l10n)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (request.requestedAt != null)
              Text(l10n.deletionRequestedOn(
                  dateFormat.format(request.requestedAt!))),
            if (request.dueAt != null)
              Text(l10n.deletionDueOn(dateFormat.format(request.dueAt!))),
            if (canProcess) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ElevatedButton.icon(
                  onPressed: provider.processingUid != null
                      ? null
                      : () => _completeDeletion(context, provider, request, name),
                  icon: isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_forever),
                  label: Text(l10n.completeDeletion),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                l10n.adminRequestNeedsSuperAdminError,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _completeDeletion(
    BuildContext context,
    AccountDeletionProvider provider,
    AccountDeletionRequest request,
    String name,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showCompleteDeletionDialog(context, name: name);
    if (!confirmed) return;

    final success = await provider.processRequest(request.uid);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? l10n.accountDeletionCompleted
              : accountActionErrorMessage(l10n, provider.error),
        ),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );
  }

  String _localizedRole(String role, AppLocalizations l10n) {
    switch (role) {
      case 'admin':
        return l10n.admin;
      case 'teacher':
        return l10n.teacher;
      case 'student':
        return l10n.student;
      default:
        return role;
    }
  }
}
