import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/features/auth/domain/entities/app_user.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/account_deletion_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/providers/auth_provider.dart';
import 'package:madrasa_soffa/features/auth/presentation/screens/change_password_screen.dart';
import 'package:madrasa_soffa/features/auth/presentation/widgets/account_action_dialogs.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  final bool showAppBar;

  const ProfileScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.appUser;

    final Widget content = SafeArea(
      child: authProvider.isProfileLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? _buildErrorState(context, authProvider, l10n)
              : _buildProfileContent(context, authProvider, user, l10n),
    );

    if (!showAppBar) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileNav),
        actions: [
          _buildLanguageSelector(context),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: l10n.logout,
            onPressed: () => _handleLogout(context, authProvider),
          ),
        ],
      ),
      body: content,
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    AuthProvider authProvider,
    AppLocalizations l10n,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.profileFetchFailed,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final currentUid = authProvider.currentUser?.uid;
                if (currentUid != null) {
                  authProvider.fetchProfile(currentUid);
                }
              },
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _handleLogout(context, authProvider),
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: Text(
                l10n.logout,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    AuthProvider authProvider,
    AppUser user,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header card with avatar, name, and status badges
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                    child: Text(
                      user.name.isNotEmpty
                          ? user.name.characters.first.toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name.isNotEmpty ? user.name : l10n.notAssigned,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildChip(
                        label: _getLocalizedRole(user.role, l10n),
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.15),
                        textColor: AppTheme.primaryColor,
                        icon: Icons.shield_outlined,
                      ),
                      _buildChip(
                        label: user.isActive ? l10n.active : l10n.inactive,
                        backgroundColor: user.isActive
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.red.withValues(alpha: 0.15),
                        textColor:
                            user.isActive ? Colors.green : Colors.redAccent,
                        icon: user.isActive
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Account Details Section
          Text(
            l10n.accountDetails,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildInfoTile(
                  context,
                  icon: Icons.person_outline,
                  title: l10n.name,
                  value: user.name.isNotEmpty ? user.name : l10n.notAssigned,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.email_outlined,
                  title: l10n.email,
                  value: user.email,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.badge_outlined,
                  title: l10n.role,
                  value: _getLocalizedRole(user.role, l10n),
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.toggle_on_outlined,
                  title: l10n.status,
                  value: user.isActive ? l10n.active : l10n.inactive,
                  valueColor:
                      user.isActive ? Colors.green : Colors.redAccent,
                ),
                if (user.role == 'teacher') ...[
                  const Divider(height: 1),
                  _buildInfoTile(
                    context,
                    icon: Icons.assignment_ind_outlined,
                    title: l10n.teacherId,
                    value: (user.teacherId != null &&
                            user.teacherId!.trim().isNotEmpty)
                        ? user.teacherId!
                        : l10n.notAssigned,
                  ),
                ],
                if (user.role == 'student') ...[
                  const Divider(height: 1),
                  _buildInfoTile(
                    context,
                    icon: Icons.school_outlined,
                    title: l10n.studentId,
                    value: (user.studentId != null &&
                            user.studentId!.trim().isNotEmpty)
                        ? user.studentId!
                        : l10n.notAssigned,
                  ),
                  if (user.classId != null &&
                      user.classId!.trim().isNotEmpty) ...[
                    const Divider(height: 1),
                    _buildInfoTile(
                      context,
                      icon: Icons.class_outlined,
                      title: l10n.classId,
                      value: user.classId!,
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Security Section
          Text(
            l10n.security,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline,
                      color: AppTheme.primaryColor),
                  title: Text(
                    l10n.changePassword,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                // Super Admin accounts are platform accounts and are not
                // deleted through the institution request flow.
                if (_canRequestDeletion(user)) ...[
                  const Divider(height: 1),
                  Consumer<AccountDeletionProvider>(
                    builder: (context, deletionProvider, _) => ListTile(
                      key: const Key('deleteMyAccountTile'),
                      leading: const Icon(Icons.person_remove_outlined,
                          color: Colors.redAccent),
                      title: Text(
                        l10n.deleteMyAccount,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.redAccent,
                        ),
                      ),
                      subtitle: Text(l10n.deleteMyAccountSubtitle),
                      trailing: deletionProvider.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: deletionProvider.isSubmitting
                          ? null
                          : () => _handleDeleteAccount(
                                context,
                                authProvider,
                                deletionProvider,
                              ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Preferences & Actions Section
          Text(
            l10n.language,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Consumer<LocaleProvider>(
              builder: (context, localeProvider, _) {
                final currentCode = localeProvider.locale.languageCode;
                return Column(
                  children: [
                    RadioListTile<String>(
                      title: const Text('English'),
                      value: 'en',
                      groupValue: currentCode,
                      onChanged: (val) {
                        if (val != null) {
                          localeProvider.setLocale(Locale(val));
                        }
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('اردو'),
                      value: 'ur',
                      groupValue: currentCode,
                      onChanged: (val) {
                        if (val != null) {
                          localeProvider.setLocale(Locale(val));
                        }
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Text('العربية'),
                      value: 'ar',
                      groupValue: currentCode,
                      onChanged: (val) {
                        if (val != null) {
                          localeProvider.setLocale(Locale(val));
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Logout Button
          OutlinedButton.icon(
            onPressed: () => _handleLogout(context, authProvider),
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            label: Text(
              l10n.logout,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Colors.redAccent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required Color backgroundColor,
    required Color textColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: valueColor ?? (isDark ? Colors.white : Colors.black87),
        ),
      ),
    );
  }

  String _getLocalizedRole(String role, AppLocalizations l10n) {
    switch (role.toLowerCase()) {
      case 'superadmin':
        return l10n.superAdmin;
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

  Widget _buildLanguageSelector(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    return PopupMenuButton<Locale>(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 16),
            const SizedBox(width: 4),
            Text(
              localeProvider.locale.languageCode.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const Icon(Icons.arrow_drop_down, size: 16),
          ],
        ),
      ),
      onSelected: (Locale locale) {
        localeProvider.setLocale(locale);
      },
      itemBuilder: (BuildContext context) => const <PopupMenuEntry<Locale>>[
        PopupMenuItem<Locale>(
          value: Locale('en'),
          child: Text('English'),
        ),
        PopupMenuItem<Locale>(
          value: Locale('ur'),
          child: Text('اردو'),
        ),
        PopupMenuItem<Locale>(
          value: Locale('ar'),
          child: Text('العربية'),
        ),
      ],
    );
  }

  bool _canRequestDeletion(AppUser user) {
    const roles = {'admin', 'teacher', 'student'};
    return roles.contains(user.role.toLowerCase());
  }

  Future<void> _handleDeleteAccount(
    BuildContext context,
    AuthProvider authProvider,
    AccountDeletionProvider deletionProvider,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showRequestAccountDeletionDialog(context);
    if (!confirmed || !context.mounted) return;

    final success = await deletionProvider.requestOwnDeletion();
    if (!context.mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accountActionErrorMessage(l10n, deletionProvider.error),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.deletionRequestedTitle),
        content: Text(l10n.deletionRequestedMessage),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    await _handleLogout(context, authProvider);
  }

  Future<void> _handleLogout(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    await authProvider.logout();
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}

