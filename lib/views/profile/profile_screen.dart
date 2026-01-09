import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/bmi_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../router/route_names.dart';
import '../../utils/bmr_calculator.dart';
import '../../utils/tdee_calculator.dart';
import '../../utils/calorie_target_calculator.dart';

/// Profile Screen
/// 
/// Displays user profile information including:
/// - User info (avatar, name, email)
/// - BMI card with visual progress bar
/// - Body stats (weight, height) with edit functionality
/// - Daily targets (BMR, TDEE, Target Calories)
/// - Activity level and goal information
/// - Logout functionality
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;
  /// Load user profile from provider
  Future<void> _loadProfile() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.invalidate(userProfileProvider(user.id));
    }
  }

  /// Show dialog to update weight
  Future<void> _showUpdateWeightDialog(UserProfile profile) async {
    final controller = TextEditingController(text: profile.weight.toStringAsFixed(1));
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.profileUpdateWeightTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
            ],
            decoration: InputDecoration(
              labelText: _l10n.labelWeight,
              suffixText: _l10n.unitKg,
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _l10n.errorFieldRequired;
              }
              final weight = double.tryParse(value);
              if (weight == null) {
                return _l10n.errorInvalidInput;
              }
              if (weight < 20 || weight > 300) {
                return _l10n.profileWeightRangeError(20, 300);
              }
              return null;
            },
            autofocus: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_l10n.btnCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final newWeight = double.parse(controller.text);
                Navigator.pop(context);
                await _updateWeight(profile, newWeight);
              }
            },
            child: Text(_l10n.btnSave),
          ),
        ],
      ),
    );
  }

  /// Show dialog to update height
  Future<void> _showUpdateHeightDialog(UserProfile profile) async {
    final controller = TextEditingController(text: profile.height.toStringAsFixed(1));
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.profileUpdateHeightTitle),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
            ],
            decoration: InputDecoration(
              labelText: _l10n.labelHeight,
              suffixText: _l10n.unitCm,
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _l10n.errorFieldRequired;
              }
              final height = double.tryParse(value);
              if (height == null) {
                return _l10n.errorInvalidInput;
              }
              if (height < 50 || height > 250) {
                return _l10n.profileHeightRangeError(50, 250);
              }
              return null;
            },
            autofocus: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_l10n.btnCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final newHeight = double.parse(controller.text);
                Navigator.pop(context);
                await _updateHeight(profile, newHeight);
              }
            },
            child: Text(_l10n.btnSave),
          ),
        ],
      ),
    );
  }

  /// Update weight and recalculate all metrics
  Future<void> _updateWeight(UserProfile profile, double newWeight) async {
    // Recalculate BMR
    final newBmr = BMRCalculator.calculate(
      weight: newWeight,
      height: profile.height,
      age: profile.age,
      gender: profile.gender,
    );

    // Recalculate TDEE
    final newTdee = TDEECalculator.calculate(
      bmr: newBmr,
      activityLevel: profile.activityLevel,
    );

    // Recalculate target calories
    final newTargetCalories = CalorieTargetCalculator.calculate(
      tdee: newTdee,
      goal: profile.goal,
    );

    // Update profile
    final updatedProfile = profile.copyWith(
      weight: newWeight,
      bmr: newBmr,
      tdee: newTdee,
      targetCalories: newTargetCalories.round(),
      updatedAt: DateTime.now(),
    );

    // Save to database
    final success = await ref
        .read(userProfileControllerProvider.notifier)
        .updateProfile(updatedProfile, l10n: _l10n);

    if (mounted) {
      if (success) {
        ref.invalidate(userProfileProvider(profile.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_l10n.successUpdated),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        final error = ref.read(userProfileControllerProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? _l10n.errorGeneral),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Update height and recalculate all metrics
  Future<void> _updateHeight(UserProfile profile, double newHeight) async {
    // Recalculate BMR
    final newBmr = BMRCalculator.calculate(
      weight: profile.weight,
      height: newHeight,
      age: profile.age,
      gender: profile.gender,
    );

    // Recalculate TDEE
    final newTdee = TDEECalculator.calculate(
      bmr: newBmr,
      activityLevel: profile.activityLevel,
    );

    // Recalculate target calories
    final newTargetCalories = CalorieTargetCalculator.calculate(
      tdee: newTdee,
      goal: profile.goal,
    );

    // Update profile
    final updatedProfile = profile.copyWith(
      height: newHeight,
      bmr: newBmr,
      tdee: newTdee,
      targetCalories: newTargetCalories.round(),
      updatedAt: DateTime.now(),
    );

    // Save to database
    final success = await ref
        .read(userProfileControllerProvider.notifier)
        .updateProfile(updatedProfile, l10n: _l10n);

    if (mounted) {
      if (success) {
        ref.invalidate(userProfileProvider(profile.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_l10n.successUpdated),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        final error = ref.read(userProfileControllerProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? _l10n.errorGeneral),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Show logout confirmation dialog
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

  /// Logout user
  Future<void> _logout() async {
    final success = await ref
        .read(authControllerProvider.notifier)
        .signOut(l10n: _l10n);

    if (mounted) {
      if (success) {
        // Navigate to login screen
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
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: AppDimensions.screenPaddingH,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_off,
                  size: AppDimensions.iconXxl,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                Text(
                  _l10n.profileLoginAgain,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                ElevatedButton.icon(
                  onPressed: () => context.go(RouteNames.login),
                  icon: const Icon(Icons.login),
                  label: Text(_l10n.btnLogin),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final profileAsync = ref.watch(userProfileProvider(user.id));

    return profileAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Padding(
            padding: AppDimensions.screenPaddingH,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: AppDimensions.iconXxl,
                  color: AppColors.error,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                ElevatedButton.icon(
                  onPressed: _loadProfile,
                  icon: const Icon(Icons.refresh),
                  label: Text(_l10n.btnRetry),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (profile) {
        if (profile == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: AppDimensions.screenPaddingH,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.person_off,
                      size: AppDimensions.iconXxl,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Text(
                      _l10n.profileNotFound,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    ElevatedButton.icon(
                      onPressed: _loadProfile,
                      icon: const Icon(Icons.refresh),
                      label: Text(_l10n.btnRetry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Calculate BMI
        final bmiResult = BMIResult.calculate(profile.weight, profile.height);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Header with user info
              SliverAppBar(
                expandedHeight: 200.0,
                pinned: true,
                actionsIconTheme:
                    const IconThemeData(color: AppColors.textWhite),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings),
                    tooltip: _l10n.profileSettingsTooltip,
                    onPressed: () => context.pushNamed('settings'),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Avatar
                          Container(
                            width: AppDimensions.avatarXl,
                            height: AppDimensions.avatarXl,
                            decoration: BoxDecoration(
                              color: AppColors.textWhite.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: AppDimensions.iconXl,
                              color: AppColors.textWhite,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),
                          // Name and Premium Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                profile.name,
                                style:
                                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          color: AppColors.textWhite,
                                          fontWeight: FontWeight.bold,
                                        ),
                              ),
                              const SizedBox(width: 8),
                              // Premium Badge
                              Consumer(
                                builder: (context, ref, child) {
                                  final isPremiumEnabled = ref.watch(mockIsPremiumProvider);
                                  if (!isPremiumEnabled) return const SizedBox.shrink();

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.textWhite.withValues(alpha: 0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.verified,
                                          size: 14,
                                          color: AppColors.textWhite,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'PREMIUM',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textWhite,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.spacingXs),
                          // Email
                          Text(
                            user.email ?? '',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textWhite.withOpacity(0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Content
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: AppDimensions.screenPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // BMI Card
                        _buildBMICard(context, bmiResult),
                        const SizedBox(height: AppDimensions.spacingMd),

                        // Body Stats Section
                        _buildBodyStatsCard(context, profile),
                        const SizedBox(height: AppDimensions.spacingMd),

                        // Daily Target Section
                        _buildDailyTargetCard(context, profile),
                        const SizedBox(height: AppDimensions.spacingMd),

                        // Activity & Goal Info Section
                        _buildActivityGoalCard(context, profile),
                        const SizedBox(height: AppDimensions.spacingLg),

                        // Logout Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _showLogoutDialog,
                            icon: const Icon(Icons.logout),
                            label: Text(_l10n.btnLogout),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimensions.spacingMd,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXl),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build BMI Card with visual progress bar
  Widget _buildBMICard(BuildContext context, BMIResult bmiResult) {
    return Card(
      elevation: AppDimensions.cardElevation,
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  Icons.monitor_weight,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  _l10n.profileBmiTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // BMI Value
            Center(
              child: Column(
                children: [
                  Text(
                    bmiResult.value.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: bmiResult.color,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingMd,
                      vertical: AppDimensions.spacingXs,
                    ),
                    decoration: BoxDecoration(
                      color: bmiResult.color.withOpacity(0.1),
                      borderRadius: AppDimensions.borderRadiusLg,
                    ),
                    child: Text(
                      bmiResult.label(_l10n),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: bmiResult.color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Visual Progress Bar
            _buildBMIProgressBar(bmiResult),
            const SizedBox(height: AppDimensions.spacingSm),

            // BMI Range Labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '18.5',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  '25',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  '30',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build BMI Progress Bar
  Widget _buildBMIProgressBar(BMIResult bmiResult) {
    // Calculate position (18.5 to 30 range)
    double position = 0.5;
    if (bmiResult.value < 18.5) {
      position = 0.0;
    } else if (bmiResult.value > 30) {
      position = 1.0;
    } else {
      position = (bmiResult.value - 18.5) / (30 - 18.5);
    }

    return Column(
      children: [
        Stack(
          children: [
            // Background track
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: AppDimensions.borderRadiusCircular,
                gradient: const LinearGradient(
                  colors: [
                    AppColors.bmiUnderweight,
                    AppColors.bmiNormal,
                    AppColors.bmiOverweight,
                    AppColors.bmiObese,
                  ],
                  stops: [0.0, 0.33, 0.67, 1.0],
                ),
              ),
            ),
            // Position indicator
            Positioned(
              left: MediaQuery.of(context).size.width * position * 0.85,
              top: -4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: bmiResult.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.textWhite,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: bmiResult.color.withOpacity(0.3),
                      blurRadius: 4,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build Body Stats Card
  Widget _buildBodyStatsCard(BuildContext context, UserProfile profile) {
    return Card(
      elevation: AppDimensions.cardElevation,
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              _l10n.profileBodyDataTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // Weight
            _buildStatRow(
              context,
              icon: Icons.monitor_weight_outlined,
              label: _l10n.labelWeight,
              value:
                  '${profile.weight.toStringAsFixed(1)} ${_l10n.unitKg}',
              onEdit: () => _showUpdateWeightDialog(profile),
            ),
            const Divider(height: AppDimensions.spacingLg),

            // Height
            _buildStatRow(
              context,
              icon: Icons.height,
              label: _l10n.labelHeight,
              value:
                  '${profile.height.toStringAsFixed(1)} ${_l10n.unitCm}',
              onEdit: () => _showUpdateHeightDialog(profile),
            ),
          ],
        ),
      ),
    );
  }

  /// Build a stat row with edit button
  Widget _buildStatRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onEdit,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
          color: Theme.of(context).primaryColor,
        ),
      ],
    );
  }

  /// Build Daily Target Card
  Widget _buildDailyTargetCard(BuildContext context, UserProfile profile) {
    return Card(
      elevation: AppDimensions.cardElevation,
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  _l10n.profileDailyTargetTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // Target Calories (Main value)
            _buildInfoRow(
              context,
              label: _l10n.profileDailyCaloriesLabel,
              value: '${profile.targetCalories} ${_l10n.unitCal}',
              highlighted: true,
            ),
            const Divider(height: AppDimensions.spacingLg),

            // BMR
            _buildInfoRow(
              context,
              label: _l10n.profileBmrLabel,
              value: '${profile.bmr.toStringAsFixed(0)} ${_l10n.unitCal}',
            ),
            const SizedBox(height: AppDimensions.spacingSm),

            // TDEE
            _buildInfoRow(
              context,
              label: _l10n.profileTdeeLabel,
              value: '${profile.tdee.toStringAsFixed(0)} ${_l10n.unitCal}',
            ),
            const SizedBox(height: AppDimensions.spacingSm),

            // Goal
            _buildInfoRow(
              context,
              label: _l10n.labelGoal,
              value: profile.goal.label(_l10n),
            ),
          ],
        ),
      ),
    );
  }

  /// Build info row
  Widget _buildInfoRow(
    BuildContext context, {
    required String label,
    required String value,
    bool highlighted = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: highlighted ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: highlighted ? FontWeight.w600 : FontWeight.normal,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: highlighted ? Theme.of(context).primaryColor : AppColors.textPrimary,
              ),
        ),
      ],
    );
  }

  /// Build Activity & Goal Card
  Widget _buildActivityGoalCard(BuildContext context, UserProfile profile) {
    return Card(
      elevation: AppDimensions.cardElevation,
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Icon(
                  Icons.fitness_center,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  _l10n.profileActivityGoalTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // Activity Level
            _buildInfoRow(
              context,
              label: _l10n.profileActivityLevelLabel,
              value: profile.activityLevel.label(_l10n),
            ),
            const SizedBox(height: AppDimensions.spacingSm),

            // Goal
            _buildInfoRow(
              context,
              label: _l10n.profileFitnessGoalLabel,
              value: profile.goal.label(_l10n),
            ),
            const SizedBox(height: AppDimensions.spacingSm),

            // Info text
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: AppDimensions.borderRadiusLg,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: AppDimensions.iconSm,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: Text(
                      _l10n.profileActivityGoalHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.info,
                          ),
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
