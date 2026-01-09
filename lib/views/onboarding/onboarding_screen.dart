import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/enums/activity_level_enum.dart';
import '../../models/enums/gender_enum.dart';
import '../../models/enums/goal_enum.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../router/route_names.dart';
import '../../utils/bmi_calculator.dart';
import '../../utils/bmr_calculator.dart';
import '../../utils/calorie_target_calculator.dart';
import '../../utils/tdee_calculator.dart';

/// Comprehensive onboarding flow for PlateMate
/// 
/// 8-step process to collect user data and calculate health metrics:
/// 1. Name input
/// 2. Gender selection
/// 3. Age input
/// 4. Weight input
/// 5. Height input
/// 6. Activity level selection
/// 7. Goal selection
/// 8. Summary and calculation results
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  // Form values
  String _name = '';
  Gender? _gender;
  int? _age;
  double? _weight;
  double? _height;
  ActivityLevel? _activityLevel;
  Goal? _goal;

  // Text controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  /// Check if current step is valid
  bool _isStepValid() {
    switch (_currentStep) {
      case 0: // Name
        return _name.isNotEmpty;
      case 1: // Gender
        return _gender != null;
      case 2: // Age
        return _age != null && _age! >= 1 && _age! <= 120;
      case 3: // Weight
        return _weight != null && _weight! >= 20 && _weight! <= 300;
      case 4: // Height
        return _height != null && _height! >= 50 && _height! <= 250;
      case 5: // Activity Level
        return _activityLevel != null;
      case 6: // Goal
        return _goal != null;
      case 7: // Summary
        return true;
      default:
        return false;
    }
  }

  /// Go to next step
  void _nextStep() {
    if (_isStepValid() && _currentStep < 7) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Go to previous step
  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Save profile and navigate to home
  Future<void> _finishOnboarding() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showError(_l10n.onboardingErrorUserNotFound);
      return;
    }

    final hasAllData = _name.isNotEmpty &&
        _gender != null &&
        _age != null &&
        _weight != null &&
        _height != null &&
        _activityLevel != null &&
        _goal != null;

    if (!hasAllData) {
      _showError(_l10n.onboardingErrorIncompleteData);
      return;
    }

    final weight = _weight!;
    final height = _height!;
    final age = _age!;
    final gender = _gender!;
    final activityLevel = _activityLevel!;
    final goal = _goal!;

    // Calculate health metrics
    final bmr = BMRCalculator.calculate(
      weight: weight,
      height: height,
      age: age,
      gender: gender,
    );

    final tdee = TDEECalculator.calculate(
      bmr: bmr,
      activityLevel: activityLevel,
    );

    final targetCalories = CalorieTargetCalculator.calculate(
      tdee: tdee,
      goal: goal,
    );

    // Create user profile
    final profile = UserProfile(
      id: user.id,
      name: _name,
      gender: gender,
      age: age,
      weight: weight,
      height: height,
      activityLevel: activityLevel,
      goal: goal,
      bmr: bmr,
      tdee: tdee,
      targetCalories: targetCalories.round(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() {
      _isLoading = true;
    });

    // Save to database
    final controller = ref.read(userProfileControllerProvider.notifier);
    final success = await controller.createProfile(profile, l10n: _l10n);

    setState(() {
      _isLoading = false;
    });

    if (success) {
      if (mounted) {
        context.go(RouteNames.home);
      }
    } else {
      final error = ref.read(userProfileControllerProvider).error;
      _showError(error ?? _l10n.onboardingErrorSaveProfileFailed);
    }
  }

  /// Show error dialog
  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.dialogError),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_l10n.btnOk),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(),
            
            // Page view
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                children: [
                  _buildNameStep(),
                  _buildGenderStep(),
                  _buildAgeStep(),
                  _buildWeightStep(),
                  _buildHeightStep(),
                  _buildActivityLevelStep(),
                  _buildGoalStep(),
                  _buildSummaryStep(),
                ],
              ),
            ),

            // Navigation buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  /// Build progress indicator
  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _l10n.onboardingStepLabel(_currentStep + 1, 8),
                style: const TextStyle(
                  fontSize: AppDimensions.fontBodyMd,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            children: List.generate(8, (index) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < 7 ? AppDimensions.spacingXs : 0,
                  ),
                  decoration: BoxDecoration(
                    color: index <= _currentStep
                        ? AppColors.primary
                        : AppColors.divider,
                    borderRadius: AppDimensions.borderRadiusSm,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Build navigation buttons
  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: [
          // Back button
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousStep,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, AppDimensions.buttonHeightMd),
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: Text(_l10n.btnBack),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: AppDimensions.spacingMd),
          
          // Next/Finish button
          Expanded(
            flex: _currentStep == 0 ? 1 : 1,
            child: ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : (_currentStep == 7
                      ? _finishOnboarding
                      : (_isStepValid() ? _nextStep : null)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, AppDimensions.buttonHeightMd),
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.divider,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      _currentStep == 7
                          ? _l10n.onboardingStartNow
                          : _l10n.btnContinue,
                      style: const TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Step 1: Name input
  Widget _buildNameStep() {
    return _buildStepContainer(
      title: _l10n.onboardingNameTitle,
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: _l10n.onboardingNameHint,
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
            onChanged: (value) {
              setState(() {
                _name = value.trim();
              });
            },
          ),
        ],
      ),
    );
  }

  /// Step 2: Gender selection
  Widget _buildGenderStep() {
    return _buildStepContainer(
      title: _l10n.onboardingGenderTitle,
      child: Column(
        children: [
          _buildGenderCard(Gender.male, Icons.male, _l10n.genderMale),
          const SizedBox(height: AppDimensions.spacingMd),
          _buildGenderCard(Gender.female, Icons.female, _l10n.genderFemale),
        ],
      ),
    );
  }

  Widget _buildGenderCard(Gender gender, IconData icon, String label) {
    final isSelected = _gender == gender;
    return InkWell(
      onTap: () {
        setState(() {
          _gender = gender;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.2) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppDimensions.iconXl,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Text(
              label,
              style: TextStyle(
                fontSize: AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Step 3: Age input
  Widget _buildAgeStep() {
    return _buildStepContainer(
      title: _l10n.onboardingAgeTitle,
      child: Column(
        children: [
          TextField(
            controller: _ageController,
            decoration: InputDecoration(
              hintText: _l10n.onboardingAgeHint,
              suffixText: _l10n.unitYears,
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              setState(() {
                _age = int.tryParse(value);
              });
            },
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.onboardingAgeNote(1, 120),
            style: const TextStyle(
              fontSize: AppDimensions.fontCaption,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Step 4: Weight input
  Widget _buildWeightStep() {
    return _buildStepContainer(
      title: _l10n.onboardingWeightTitle,
      child: Column(
        children: [
          TextField(
            controller: _weightController,
            decoration: InputDecoration(
              hintText: _l10n.onboardingWeightHint,
              suffixText: _l10n.unitKg,
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
            ],
            onChanged: (value) {
              setState(() {
                _weight = double.tryParse(value);
              });
            },
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.onboardingWeightNote(20, 300),
            style: const TextStyle(
              fontSize: AppDimensions.fontCaption,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Step 5: Height input
  Widget _buildHeightStep() {
    return _buildStepContainer(
      title: _l10n.onboardingHeightTitle,
      child: Column(
        children: [
          TextField(
            controller: _heightController,
            decoration: InputDecoration(
              hintText: _l10n.onboardingHeightHint,
              suffixText: _l10n.unitCm,
              border: OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
            ],
            onChanged: (value) {
              setState(() {
                _height = double.tryParse(value);
              });
            },
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.onboardingHeightNote(50, 250),
            style: const TextStyle(
              fontSize: AppDimensions.fontCaption,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Step 6: Activity level selection
  Widget _buildActivityLevelStep() {
    return _buildStepContainer(
      title: _l10n.onboardingActivityTitle,
      child: Column(
        children: ActivityLevel.values.map((level) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
            child: _buildActivityLevelCard(level),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivityLevelCard(ActivityLevel level) {
    final isSelected = _activityLevel == level;
    final label = level.label(_l10n);
    final description = level.description(_l10n);

    return InkWell(
      onTap: () {
        setState(() {
          _activityLevel = level;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.2) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: AppDimensions.borderRadiusMd,
        ),
        child: Row(
          children: [
            Icon(
              Icons.fitness_center,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: AppDimensions.fontCaption,
                      color: AppColors.textSecondary,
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

  /// Step 7: Goal selection
  Widget _buildGoalStep() {
    return _buildStepContainer(
      title: _l10n.onboardingGoalTitle,
      child: Column(
        children: Goal.values.map((goal) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: _buildGoalCard(goal),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final isSelected = _goal == goal;
    
    IconData icon;
    String description;
    switch (goal) {
      case Goal.lose:
        icon = Icons.trending_down;
        description = _l10n.goalLoseDesc;
        break;
      case Goal.maintain:
        icon = Icons.trending_flat;
        description = _l10n.goalMaintainDesc;
        break;
      case Goal.gain:
        icon = Icons.trending_up;
        description = _l10n.goalGainDesc;
        break;
    }

    return InkWell(
      onTap: () {
        setState(() {
          _goal = goal;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight.withValues(alpha: 0.2) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppDimensions.iconLg,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.label(_l10n),
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodyLg,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodySm,
                      color: AppColors.textSecondary,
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

  /// Step 8: Summary and results
  Widget _buildSummaryStep() {
    final hasAllData = _name.isNotEmpty &&
        _gender != null &&
        _age != null &&
        _weight != null &&
        _height != null &&
        _activityLevel != null &&
        _goal != null;

    if (!hasAllData) {
      return _buildStepContainer(
        title: _l10n.onboardingSummaryTitle,
        child: _buildSummaryPlaceholder(),
      );
    }

    final weight = _weight!;
    final height = _height!;
    final age = _age!;
    final gender = _gender!;
    final activityLevel = _activityLevel!;
    final goal = _goal!;

    // Calculate metrics
    final bmr = BMRCalculator.calculate(
      weight: weight,
      height: height,
      age: age,
      gender: gender,
    );

    final tdee = TDEECalculator.calculate(
      bmr: bmr,
      activityLevel: activityLevel,
    );

    final targetCalories = CalorieTargetCalculator.calculate(
      tdee: tdee,
      goal: goal,
    );

    final bmiResult = BMICalculator.calculate(
      weight: weight,
      height: height,
    );

    return _buildStepContainer(
      title: _l10n.onboardingSummaryTitle,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // User info card
            _buildSummaryCard(
              icon: Icons.person,
              title: _l10n.onboardingSummaryProfileTitle,
              items: [
                _l10n.onboardingSummaryName(_name),
                _l10n.onboardingSummaryGender(gender.label(_l10n)),
                _l10n.onboardingSummaryAge(age),
                _l10n.onboardingSummaryWeight(
                  double.parse(weight.toStringAsFixed(1)),
                ),
                _l10n.onboardingSummaryHeight(
                  double.parse(height.toStringAsFixed(1)),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // BMI card
            _buildSummaryCard(
              icon: Icons.monitor_weight,
              title: _l10n.onboardingSummaryBmiTitle,
              items: [
                _l10n.onboardingSummaryBmiValue(
                  double.parse(bmiResult.value.toStringAsFixed(1)),
                ),
                _l10n.onboardingSummaryBmiCategory(
                  bmiResult.label(_l10n),
                ),
              ],
              color: bmiResult.color,
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // Metabolism card
            _buildSummaryCard(
              icon: Icons.local_fire_department,
              title: _l10n.onboardingSummaryMetabolismTitle,
              items: [
                _l10n.onboardingSummaryBmr(bmr.round()),
                _l10n.onboardingSummaryTdee(tdee.round()),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),

            // Goal card
            _buildSummaryCard(
              icon: Icons.flag,
              title: _l10n.onboardingSummaryGoalTitle,
              items: [
                _l10n.onboardingSummaryGoal(goal.label(_l10n)),
                _l10n.onboardingSummaryCalories(targetCalories.round()),
              ],
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryPlaceholder() {
    return Column(
      children: [
        const Icon(
          Icons.info_outline,
          size: AppDimensions.iconXl,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Text(
          _l10n.onboardingSummaryPlaceholder,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required List<String> items,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDimensions.borderRadiusLg,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color ?? AppColors.primary,
                size: AppDimensions.iconMd,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppDimensions.fontBodyLg,
                  fontWeight: FontWeight.w600,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(top: AppDimensions.spacingXs),
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyMd,
                    color: AppColors.textSecondary,
                  ),
                ),
              )),
        ],
      ),
    );
  }

  /// Build step container wrapper
  Widget _buildStepContainer({
    required String title,
    required Widget child,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.spacingLg),
          Text(
            title,
            style: const TextStyle(
              fontSize: AppDimensions.fontH4,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          child,
        ],
      ),
    );
  }
}
