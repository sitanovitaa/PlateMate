import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/premium_provider.dart';
import '../../router/route_names.dart';

/// Settings screen for user preferences and app options.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const String _prefNotifications = 'settings_notifications';
  static const String _prefWaterReminder = 'settings_water_reminder';
  static const String _prefHaptic = 'settings_haptic';

  bool _isLoading = true;
  bool _notificationsEnabled = true;
  bool _waterReminderEnabled = true;
  bool _hapticEnabled = true;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = prefs.getBool(_prefNotifications) ?? true;
      _waterReminderEnabled = prefs.getBool(_prefWaterReminder) ?? true;
      _hapticEnabled = prefs.getBool(_prefHaptic) ?? true;
      _isLoading = false;
    });
  }

  Future<void> _updatePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _showLanguagePicker(Locale currentLocale) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: AppDimensions.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(_l10n.settingsLanguageIndonesian),
                trailing: currentLocale.languageCode == 'id'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('id'));
                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(_l10n.settingsLanguageEnglish),
                trailing: currentLocale.languageCode == 'en'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await ref
                      .read(localeProvider.notifier)
                      .setLocale(const Locale('en'));
                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: AppDimensions.spacingSm),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showResetPasswordDialog() async {
    final user = ref.read(currentUserProvider);
    final email = user?.email ?? '';
    final controller = TextEditingController(text: email);
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.settingsResetPasswordDialogTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: _l10n.labelEmail,
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return _l10n.errorFieldRequired;
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.btnCancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(context, true);
              }
            },
            child: Text(_l10n.settingsResetPasswordSend),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final authController = ref.read(authControllerProvider.notifier);
    final success = await authController.resetPassword(
      controller.text.trim(),
      l10n: _l10n,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _l10n.settingsResetPasswordEmailSent,
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final error = ref.read(authControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? _l10n.errorGeneral),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _showLogoutDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.dialogConfirmation),
        content: Text(_l10n.confirmLogout),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.btnNo),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(_l10n.btnYes),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _logout();
    }
  }

  Future<void> _logout() async {
    final success = await ref
        .read(authControllerProvider.notifier)
        .signOut(l10n: _l10n);
    if (!mounted) return;

    if (success) {
      context.go(RouteNames.login);
    } else {
      final error = ref.read(authControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? _l10n.errorGeneral),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_l10n.settingsTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: AppDimensions.screenPadding,
              children: [
                _buildSectionTitle(_l10n.settingsPreferencesSection),
                _buildCard([
                  SwitchListTile.adaptive(
                    value: _notificationsEnabled,
                    onChanged: (value) async {
                      setState(() => _notificationsEnabled = value);
                      await _updatePreference(_prefNotifications, value);
                    },
                    title: Text(_l10n.settingsNotifications),
                    subtitle: Text(
                      _l10n.settingsNotificationsSubtitle,
                    ),
                    activeColor: AppColors.primary,
                    contentPadding: AppDimensions.cardPaddingInsets,
                  ),
                  SwitchListTile.adaptive(
                    value: _waterReminderEnabled,
                    onChanged: (value) async {
                      setState(() => _waterReminderEnabled = value);
                      await _updatePreference(_prefWaterReminder, value);
                    },
                    title: Text(_l10n.settingsWaterReminderTitle),
                    subtitle: Text(
                      _l10n.settingsWaterReminderSubtitle,
                    ),
                    activeColor: AppColors.primary,
                    contentPadding: AppDimensions.cardPaddingInsets,
                  ),
                  SwitchListTile.adaptive(
                    value: _hapticEnabled,
                    onChanged: (value) async {
                      setState(() => _hapticEnabled = value);
                      await _updatePreference(_prefHaptic, value);
                    },
                    title: Text(_l10n.settingsHapticsTitle),
                    subtitle: Text(
                      _l10n.settingsHapticsSubtitle,
                    ),
                    activeColor: AppColors.primary,
                    contentPadding: AppDimensions.cardPaddingInsets,
                  ),
                ]),
                const SizedBox(height: AppDimensions.spacingLg),
                _buildSectionTitle(_l10n.settingsAccountSection),
                _buildCard([
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(_l10n.settingsProfileTitle),
                    subtitle: Text(_l10n.settingsProfileSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pop(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: Text(_l10n.settingsResetPasswordTitle),
                    subtitle: Text(
                      _l10n.settingsResetPasswordSubtitle,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showResetPasswordDialog,
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: Text(_l10n.btnLogout),
                    subtitle: Text(_l10n.settingsSignOutSubtitle),
                    onTap: _showLogoutDialog,
                  ),
                ]),
                const SizedBox(height: AppDimensions.spacingLg),

                // Premium Section
                _buildPremiumUpgradeCard(),

                const SizedBox(height: AppDimensions.spacingLg),
                _buildSectionTitle(_l10n.settingsAboutSection),
                _buildCard([
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(_l10n.settingsLanguage),
                    subtitle: Text(
                      locale.languageCode == 'en'
                          ? _l10n.settingsLanguageEnglish
                          : _l10n.settingsLanguageIndonesian,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showLanguagePicker(locale),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(_l10n.settingsTerms),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(
                      'document',
                      pathParameters: const {'type': 'terms'},
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(_l10n.settingsPrivacyPolicyTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(
                      'document',
                      pathParameters: const {'type': 'privacy'},
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: Text(_l10n.settingsHelp),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushNamed(
                      'document',
                      pathParameters: const {'type': 'help'},
                    ),
                  ),
                ]),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.spacingSm,
        bottom: AppDimensions.spacingSm,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: AppDimensions.fontBodyLg,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusLg,
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                color: AppColors.divider,
              ),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _buildPremiumUpgradeCard() {
    final isPremiumEnabled = ref.watch(mockIsPremiumProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPremiumEnabled
                        ? AppColors.success.withValues(alpha: 0.15)
                        : AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPremiumEnabled ? Icons.verified : Icons.workspace_premium,
                    color: isPremiumEnabled ? AppColors.success : AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPremiumEnabled
                            ? _l10n.settingsPremiumActiveTitle
                            : _l10n.settingsPremiumUpgradeTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPremiumEnabled
                            ? _l10n.settingsPremiumActiveSubtitle
                            : _l10n.settingsPremiumUpgradeSubtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Premium user info
            if (isPremiumEnabled) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _l10n.settingsPremiumActiveInfo,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Free user - benefits
            if (!isPremiumEnabled) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              // Premium benefits list
              _buildPremiumBenefitsList(),

              const SizedBox(height: 20),

              // CTA button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.pushNamed('premium');
                  },
                  icon: const Icon(Icons.rocket_launch, size: 18),
                  label: Text(_l10n.settingsPremiumTrialCta),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBenefitsList() {
    final benefits = [
      {
        'icon': Icons.camera_alt,
        'title': _l10n.settingsPremiumBenefitAiTitle,
        'description': _l10n.settingsPremiumBenefitAiDesc,
      },
      {
        'icon': Icons.insights,
        'title': _l10n.settingsPremiumBenefitAnalyticsTitle,
        'description': _l10n.settingsPremiumBenefitAnalyticsDesc,
      },
      {
        'icon': Icons.restaurant_menu,
        'title': _l10n.settingsPremiumBenefitMealPlanTitle,
        'description': _l10n.settingsPremiumBenefitMealPlanDesc,
      },
      {
        'icon': Icons.download,
        'title': _l10n.settingsPremiumBenefitExportTitle,
        'description': _l10n.settingsPremiumBenefitExportDesc,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: benefits.map((benefit) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  benefit['icon'] as IconData,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      benefit['title'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      benefit['description'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
