import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:madrasa_soffa/core/localization/locale_provider.dart';
import 'package:madrasa_soffa/core/theme/app_theme.dart';
import 'package:madrasa_soffa/features/institutions/domain/entities/institution_request.dart';
import 'package:madrasa_soffa/features/institutions/presentation/providers/institution_provider.dart';
import 'package:madrasa_soffa/l10n/app_localizations.dart';

class RegisterInstitutionScreen extends StatefulWidget {
  const RegisterInstitutionScreen({super.key});

  @override
  State<RegisterInstitutionScreen> createState() =>
      _RegisterInstitutionScreenState();
}

class _RegisterInstitutionScreenState extends State<RegisterInstitutionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _institutionType = 'madrasa'; // 'madrasa' | 'school'

  @override
  void dispose() {
    _nameController.dispose();
    _contactPersonController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<InstitutionProvider>();

    final request = InstitutionRequest(
      id: '',
      name: _nameController.text.trim(),
      contactPerson: _contactPersonController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      institutionType: _institutionType,
      createdAt: DateTime.now(),
    );

    final success = await provider.submitRequest(request);

    if (!mounted) return;

    if (success) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              size: 56,
              color: AppTheme.primaryColor,
            ),
            title: Text(
              l10n.requestSubmittedSuccessTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              l10n.registrationSubmittedWaitApproval,
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: Text(l10n.ok),
              ),
            ],
          );
        },
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      final errorMsg = provider.requestError ?? l10n.requestSubmissionFailed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget _buildLanguageSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.language, color: Colors.white, size: 22),
      tooltip: l10n.language,
      color: Theme.of(context).primaryColor,
      onSelected: (String newValue) {
        localeProvider.setLocale(Locale(newValue));
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Text(
            l10n.english,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        PopupMenuItem(
          value: 'ur',
          child: Text(
            l10n.urdu,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        PopupMenuItem(
          value: 'ar',
          child: Text(
            l10n.arabic,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback? onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    final primaryColor = AppTheme.primaryColor;
    final borderColor = isSelected
        ? primaryColor
        : (isDark ? Colors.white24 : Colors.grey[300]!);
    final bgColor = isSelected
        ? primaryColor.withValues(alpha: 0.12)
        : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey[50]!);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? primaryColor
                    : (isDark ? Colors.grey[400] : Colors.grey[600]),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13.5,
                    color: isSelected
                        ? primaryColor
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String labelText,
    required IconData prefixIcon,
    bool isMultiline = false,
  }) {
    return InputDecoration(
      labelText: labelText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      alignLabelWithHint: isMultiline,
      prefixIcon: isMultiline
          ? Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Icon(prefixIcon, size: 20),
            )
          : Icon(prefixIcon, size: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white24
              : Colors.grey[300]!,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppTheme.primaryColor,
          width: 2,
        ),
      ),
      counterText: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSubmitting =
        context.watch<InstitutionProvider>().isSubmittingRequest;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.registerInstitutionTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        actions: [
          _buildLanguageSelector(context),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 18.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 20.0,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Compact Header Icon & Title
                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.school_outlined,
                              size: 30,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.registerYourInstitution,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.registerInstitutionDescription,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? Colors.grey[300]
                                : Colors.grey[700],
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Institution Type selection (Responsive & Overflow-free)
                        Text(
                          l10n.institutionType,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.grey[300] : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTypeButton(
                                label: l10n.madrasa,
                                icon: Icons.mosque,
                                isSelected: _institutionType == 'madrasa',
                                onTap: isSubmitting
                                    ? null
                                    : () => setState(
                                        () => _institutionType = 'madrasa'),
                                theme: theme,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTypeButton(
                                label: l10n.school,
                                icon: Icons.school,
                                isSelected: _institutionType == 'school',
                                onTap: isSubmitting
                                    ? null
                                    : () => setState(
                                        () => _institutionType = 'school'),
                                theme: theme,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Institution Name
                        TextFormField(
                          controller: _nameController,
                          maxLength: 200,
                          decoration: _fieldDecoration(
                            labelText: l10n.institutionName,
                            prefixIcon: Icons.domain,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.institutionNameRequired;
                            }
                            if (value.trim().length > 200) {
                              return l10n.institutionNameRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Contact Person
                        TextFormField(
                          controller: _contactPersonController,
                          maxLength: 100,
                          decoration: _fieldDecoration(
                            labelText: l10n.contactPerson,
                            prefixIcon: Icons.person_outline,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.contactPersonRequired;
                            }
                            if (value.trim().length > 100) {
                              return l10n.contactPersonRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Contact Email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          maxLength: 120,
                          decoration: _fieldDecoration(
                            labelText: l10n.contactEmail,
                            prefixIcon: Icons.email_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.contactEmailRequired;
                            }
                            if (!value.contains('@') || !value.contains('.')) {
                              return l10n.invalidEmail;
                            }
                            if (value.trim().length > 120) {
                              return l10n.invalidEmail;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Phone
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 50,
                          decoration: _fieldDecoration(
                            labelText: l10n.phone,
                            prefixIcon: Icons.phone_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.phoneRequired;
                            }
                            if (value.trim().length > 50) {
                              return l10n.phoneRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Physical Address
                        TextFormField(
                          controller: _addressController,
                          maxLines: 2,
                          maxLength: 300,
                          decoration: _fieldDecoration(
                            labelText: l10n.address,
                            prefixIcon: Icons.location_on_outlined,
                            isMultiline: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.addressRequired;
                            }
                            if (value.trim().length > 300) {
                              return l10n.addressRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Submit Button
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: isSubmitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: isSubmitting
                                ? const SizedBox.shrink()
                                : const Icon(Icons.check_circle_outline, size: 18),
                            label: isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    l10n.submitRegistrationRequest,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
