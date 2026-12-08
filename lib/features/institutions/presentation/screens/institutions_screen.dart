import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution.dart';
import 'package:madrasa_soffa/features/institutions/presentation/providers/institution_provider.dart';
import 'package:madrasa_soffa/features/institutions/presentation/screens/add_institution_screen.dart';
import 'package:madrasa_soffa/features/institutions/presentation/screens/create_institution_admin_screen.dart';
import 'package:madrasa_soffa/features/institutions/presentation/screens/institution_requests_screen.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class InstitutionsScreen extends StatefulWidget {
  const InstitutionsScreen({super.key});

  @override
  State<InstitutionsScreen> createState() => _InstitutionsScreenState();
}

class _InstitutionsScreenState extends State<InstitutionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<InstitutionProvider>().fetchInstitutions();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _navigateToAddInstitution() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const AddInstitutionScreen(),
      ),
    );
    if (result == true && mounted) {
      context.read<InstitutionProvider>().fetchInstitutions();
    }
  }

  Future<void> _navigateToCreateAdmin(Institution institution) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateInstitutionAdminScreen(institution: institution),
      ),
    );
    if (result == true && mounted) {
      context.read<InstitutionProvider>().fetchInstitutions();
    }
  }

  Future<void> _confirmToggleStatus(Institution institution) async {
    final l10n = AppLocalizations.of(context)!;
    final isActivating = !institution.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isActivating ? l10n.activateInstitution : l10n.suspendInstitution,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isActivating
                ? l10n.activateInstitutionConfirm
                : l10n.suspendInstitutionConfirm,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isActivating ? AppTheme.primaryColor : Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(isActivating ? l10n.activate : l10n.suspend),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<InstitutionProvider>();
    final success = await provider.toggleInstitutionStatus(
      institutionId: institution.id,
      isActive: isActivating,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActivating
                ? l10n.institutionActivatedSuccess
                : l10n.institutionSuspendedSuccess,
          ),
          backgroundColor:
              isActivating ? AppTheme.primaryColor : Colors.orange[800],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? l10n.failedToUpdateInstitutionStatus),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _confirmApprovalStatus(
    Institution institution,
    String targetStatus,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final isApproving = targetStatus == 'approved';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isApproving ? l10n.approveInstitution : l10n.rejectInstitution,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            isApproving
                ? l10n.approveInstitutionConfirm
                : l10n.rejectInstitutionConfirm,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isApproving ? AppTheme.primaryColor : Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(isApproving ? l10n.approve : l10n.reject),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<InstitutionProvider>();
    final success = await provider.updateInstitutionApprovalStatus(
      institutionId: institution.id,
      status: targetStatus,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isApproving
                ? l10n.institutionApprovedSuccess
                : l10n.institutionRejectedSuccess,
          ),
          backgroundColor:
              isApproving ? AppTheme.primaryColor : Colors.redAccent,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? l10n.failedToUpdateInstitutionStatus),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final authProvider = Provider.of<AuthProvider>(context);
    final isSuperAdmin = authProvider.appUser?.isSuperAdmin == true;

    // Restrict access strictly to authenticated Super Admin users
    if (!isSuperAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.manageInstitutions),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.accessDeniedSuperAdminOnly,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l10n.back),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.amber.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.shield,
                color: Colors.amber,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.manageInstitutions,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.inbox_outlined, color: AppTheme.primaryColor),
            tooltip: l10n.institutionRequests,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InstitutionRequestsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryColor),
            tooltip: l10n.addInstitution,
            onPressed: _navigateToAddInstitution,
          ),
          Consumer<InstitutionProvider>(
            builder: (context, provider, child) {
              final count = provider.institutions.length;
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 12.0),
              child: Consumer<InstitutionProvider>(
                builder: (context, provider, child) {
                  return TextField(
                    controller: _searchController,
                    onChanged: (value) => provider.setSearchQuery(value),
                    decoration: InputDecoration(
                      hintText: l10n.searchInstitutions,
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.grey[500] : Colors.grey[400],
                        fontSize: 13.5,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                provider.clearSearch();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B)
                          : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppTheme.primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Content List
            Expanded(
              child: Consumer<InstitutionProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 56,
                              color: Colors.redAccent,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.failedToLoadInstitutions,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              provider.error!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: Text(l10n.retry),
                              onPressed: () => provider.fetchInstitutions(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (provider.filteredInstitutions.isEmpty) {
                    final hasSearch = provider.searchQuery.trim().isNotEmpty;
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              hasSearch
                                  ? Icons.search_off
                                  : Icons.domain_disabled_outlined,
                              size: 56,
                              color: isDark ? Colors.grey[600] : Colors.grey[400],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              hasSearch
                                  ? l10n.noInstitutionsFound
                                  : l10n.noInstitutionsYet,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              hasSearch
                                  ? l10n.noInstitutionsDescription
                                  : l10n.superAdminPlaceholderMessage,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (hasSearch) ...[
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.clear, size: 16),
                                label: Text(l10n.clearSearch),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.clearSearch();
                                },
                              ),
                            ] else ...[
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(l10n.addInstitution),
                                onPressed: _navigateToAddInstitution,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => provider.fetchInstitutions(),
                    color: AppTheme.primaryColor,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 20.0),
                      itemCount: provider.filteredInstitutions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final institution = provider.filteredInstitutions[index];
                        return _buildInstitutionCard(
                          context,
                          institution,
                          l10n,
                          theme,
                          isDark,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        tooltip: l10n.addInstitution,
        onPressed: _navigateToAddInstitution,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInstitutionCard(
    BuildContext context,
    Institution institution,
    AppLocalizations l10n,
    ThemeData theme,
    bool isDark,
  ) {
    final hasCode = institution.code.trim().isNotEmpty;
    final hasEmail = institution.contactEmail?.trim().isNotEmpty == true;
    final hasPhone = institution.phone?.trim().isNotEmpty == true;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leading Icon Badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.corporate_fare,
                color: AppTheme.primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Main Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Institution Name
                  Text(
                    institution.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Code and Status Badges
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Approval Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: institution.isPending
                              ? Colors.orangeAccent.withValues(alpha: 0.12)
                              : (institution.isApproved
                                  ? AppTheme.primaryColor.withValues(alpha: 0.12)
                                  : Colors.redAccent.withValues(alpha: 0.12)),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: institution.isPending
                                ? Colors.orangeAccent.withValues(alpha: 0.5)
                                : (institution.isApproved
                                    ? AppTheme.primaryColor.withValues(alpha: 0.5)
                                    : Colors.redAccent.withValues(alpha: 0.5)),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              institution.isPending
                                  ? Icons.hourglass_top_outlined
                                  : (institution.isApproved
                                      ? Icons.check_circle_outline
                                      : Icons.cancel_outlined),
                              size: 11,
                              color: institution.isPending
                                  ? Colors.orangeAccent
                                  : (institution.isApproved
                                      ? AppTheme.primaryColor
                                      : Colors.redAccent),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              institution.isPending
                                  ? l10n.statusPending
                                  : (institution.isApproved
                                      ? l10n.statusApproved
                                      : l10n.statusRejected),
                              style: TextStyle(
                                color: institution.isPending
                                    ? Colors.orangeAccent
                                    : (institution.isApproved
                                        ? AppTheme.primaryColor
                                        : Colors.redAccent),
                                fontWeight: FontWeight.bold,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Active/Inactive Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: institution.isActive
                              ? AppTheme.primaryColor.withValues(alpha: 0.12)
                              : Colors.redAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: institution.isActive
                                ? AppTheme.primaryColor.withValues(alpha: 0.4)
                                : Colors.redAccent.withValues(alpha: 0.4),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: institution.isActive
                                    ? AppTheme.primaryColor
                                    : Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              institution.isActive
                                  ? l10n.active
                                  : l10n.inactive,
                              style: TextStyle(
                                color: institution.isActive
                                    ? AppTheme.primaryColor
                                    : Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Code Badge (if available)
                      if (hasCode)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.black.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? Colors.white24 : Colors.black12,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tag,
                                size: 11,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                              const SizedBox(width: 2),
                              Text(
                                institution.code,
                                style: TextStyle(
                                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  // Optional Contact Info
                  if (hasEmail || hasPhone) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (hasEmail)
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: 12,
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    institution.contactEmail!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                                      fontSize: 11,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (hasEmail && hasPhone) const SizedBox(width: 8),
                        if (hasPhone)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.phone_outlined,
                                size: 12,
                                color: isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                institution.phone!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],

                  // Action Buttons: Approve / Reject / Suspend / Create Admin
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Approve Button (for pending or rejected institutions)
                        if (!institution.isApproved)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryColor,
                              side: BorderSide(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 15,
                            ),
                            label: Text(
                              l10n.approve,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => _confirmApprovalStatus(
                              institution,
                              'approved',
                            ),
                          ),

                        // Reject Button (for pending or approved institutions)
                        if (!institution.isRejected)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: BorderSide(
                                color:
                                    Colors.redAccent.withValues(alpha: 0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            icon: const Icon(
                              Icons.cancel_outlined,
                              size: 15,
                            ),
                            label: Text(
                              l10n.reject,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => _confirmApprovalStatus(
                              institution,
                              'rejected',
                            ),
                          ),

                        // Suspend / Activate Button (only for approved institutions)
                        if (institution.isApproved)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: institution.isActive
                                  ? Colors.orangeAccent
                                  : AppTheme.primaryColor,
                              side: BorderSide(
                                color: institution.isActive
                                    ? Colors.orangeAccent
                                        .withValues(alpha: 0.5)
                                    : AppTheme.primaryColor
                                        .withValues(alpha: 0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            icon: Icon(
                              institution.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              size: 15,
                            ),
                            label: Text(
                              institution.isActive
                                  ? l10n.suspend
                                  : l10n.activate,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => _confirmToggleStatus(institution),
                          ),

                        // Create Admin Button (only for approved & active institutions)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: (institution.isActive &&
                                    institution.isApproved)
                                ? AppTheme.primaryColor
                                : (isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[400]),
                            side: BorderSide(
                              color: (institution.isActive &&
                                      institution.isApproved)
                                  ? AppTheme.primaryColor.withValues(alpha: 0.4)
                                  : (isDark
                                      ? Colors.white12
                                      : Colors.black12),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                          icon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 15,
                          ),
                          label: Text(
                            l10n.createAdmin,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: (institution.isActive &&
                                  institution.isApproved)
                              ? () => _navigateToCreateAdmin(institution)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
