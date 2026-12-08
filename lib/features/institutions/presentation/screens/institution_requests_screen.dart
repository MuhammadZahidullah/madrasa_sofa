import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution_request.dart';
import 'package:madrasa_soffa/features/institutions/presentation/providers/institution_provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class InstitutionRequestsScreen extends StatefulWidget {
  const InstitutionRequestsScreen({super.key});

  @override
  State<InstitutionRequestsScreen> createState() =>
      _InstitutionRequestsScreenState();
}

class _InstitutionRequestsScreenState extends State<InstitutionRequestsScreen> {
  String _selectedFilter = 'all'; // 'all' | 'pending' | 'approved' | 'rejected'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<InstitutionProvider>().fetchRequests();
      }
    });
  }

  Future<void> _handleApprove(InstitutionRequest request) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            l10n.approveRequestTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(l10n.approveRequestConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.approve),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<InstitutionProvider>();
    final success = await provider.approveRequest(request);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.requestApprovedSuccess),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    } else {
      final msg = provider.requestError ?? l10n.failedToApproveRequest;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _handleReject(InstitutionRequest request) async {
    final l10n = AppLocalizations.of(context)!;
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            l10n.rejectRequestTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.rejectRequestConfirm),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                maxLength: 200,
                decoration: InputDecoration(
                  labelText: l10n.rejectionReasonOptional,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  counterText: '',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reject),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<InstitutionProvider>();
    final success = await provider.rejectRequest(
      request.id,
      reason: reasonController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.requestRejectedSuccess),
          backgroundColor: Colors.redAccent,
        ),
      );
    } else {
      final msg = provider.requestError ?? l10n.failedToRejectRequest;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final isSuperAdmin = authProvider.appUser?.isSuperAdmin == true;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!isSuperAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.institutionRequests),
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
                  l10n.accessDenied,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.accessDeniedSuperAdminOnly,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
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
                size: 15,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.institutionRequests,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: () {
              context.read<InstitutionProvider>().fetchRequests();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<InstitutionProvider>(
        builder: (context, provider, child) {
          final requests = provider.requests;
          final isLoading = provider.isLoadingRequests;

          final filteredRequests = requests.where((r) {
            if (_selectedFilter == 'pending') return r.isPending;
            if (_selectedFilter == 'approved') return r.isApproved;
            if (_selectedFilter == 'rejected') return r.isRejected;
            return true;
          }).toList();

          return Column(
            children: [
              // Filter chips bar (Smooth scrolling & Compact fit)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: l10n.allRequests,
                        count: requests.length,
                        selected: _selectedFilter == 'all',
                        isDark: isDark,
                        onSelected: () {
                          setState(() => _selectedFilter = 'all');
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: l10n.pendingRequests,
                        count: requests.where((r) => r.isPending).length,
                        selected: _selectedFilter == 'pending',
                        accentColor: Colors.amber[700],
                        isDark: isDark,
                        onSelected: () {
                          setState(() => _selectedFilter = 'pending');
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: l10n.approvedRequests,
                        count: requests.where((r) => r.isApproved).length,
                        selected: _selectedFilter == 'approved',
                        accentColor: AppTheme.primaryColor,
                        isDark: isDark,
                        onSelected: () {
                          setState(() => _selectedFilter = 'approved');
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: l10n.rejectedRequests,
                        count: requests.where((r) => r.isRejected).length,
                        selected: _selectedFilter == 'rejected',
                        accentColor: Colors.redAccent,
                        isDark: isDark,
                        onSelected: () {
                          setState(() => _selectedFilter = 'rejected');
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Request list or empty/loading state
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredRequests.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 56,
                                    color: isDark
                                        ? Colors.grey[600]
                                        : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n.noRequestsFound,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.noRequestsDescription,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: filteredRequests.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final request = filteredRequests[index];
                              return _buildRequestCard(
                                context,
                                request,
                                theme,
                                isDark,
                                l10n,
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onSelected,
    required bool isDark,
    Color? accentColor,
  }) {
    final theme = Theme.of(context);
    final effectiveColor = accentColor ?? theme.primaryColor;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
      avatar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.25)
              : effectiveColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$count',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : effectiveColor,
          ),
        ),
      ),
      label: Text(
        label,
        style: TextStyle(
          color: selected
              ? Colors.white
              : (isDark ? Colors.grey[200] : Colors.grey[800]),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 12.5,
        ),
      ),
      selectedColor: effectiveColor,
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.grey[100],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? effectiveColor
              : (isDark ? Colors.white24 : Colors.grey[300]!),
          width: 1,
        ),
      ),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    InstitutionRequest request,
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n,
  ) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (request.isApproved) {
      statusColor = AppTheme.primaryColor;
      statusText = l10n.statusApproved;
      statusIcon = Icons.check_circle_outline;
    } else if (request.isRejected) {
      statusColor = Colors.redAccent;
      statusText = l10n.statusRejected;
      statusIcon = Icons.cancel_outlined;
    } else {
      statusColor = Colors.amber[700]!;
      statusText = l10n.statusPending;
      statusIcon = Icons.hourglass_top_outlined;
    }

    final isMadrasa = request.institutionType.toLowerCase() == 'madrasa';
    final formattedDate =
        DateFormat.yMMMd().add_jm().format(request.createdAt);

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
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Name, type & status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isMadrasa ? AppTheme.primaryColor : Colors.blue)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isMadrasa ? Icons.mosque : Icons.school,
                    size: 24,
                    color: isMadrasa ? AppTheme.primaryColor : Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isMadrasa ? l10n.madrasa : l10n.school,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            const Divider(height: 1),
            const SizedBox(height: 12),

            // Details rows
            _buildInfoRow(
              Icons.person_outline,
              l10n.contactPerson,
              request.contactPerson,
              theme,
            ),
            const SizedBox(height: 6),
            _buildInfoRow(
              Icons.email_outlined,
              l10n.contactEmail,
              request.email,
              theme,
            ),
            const SizedBox(height: 6),
            _buildInfoRow(
              Icons.phone_outlined,
              l10n.phone,
              request.phone,
              theme,
            ),
            const SizedBox(height: 6),
            _buildInfoRow(
              Icons.location_on_outlined,
              l10n.address,
              request.address,
              theme,
            ),
            const SizedBox(height: 6),
            _buildInfoRow(
              Icons.access_time,
              l10n.submittedOn,
              formattedDate,
              theme,
            ),

            if (request.isRejected &&
                request.rejectionReason != null &&
                request.rejectionReason!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  '${l10n.rejectionReasonOptional}: ${request.rejectionReason}',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],

            // Actions for pending requests
            if (request.isPending) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(
                        l10n.reject,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => _handleReject(request),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(
                        l10n.approve,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => _handleApprove(request),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    ThemeData theme,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
