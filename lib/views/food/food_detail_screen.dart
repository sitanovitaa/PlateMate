import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/food_model.dart';
import '../../models/food_log_model.dart';
import '../../models/enums/meal_type_enum.dart';
import '../../providers/auth_provider.dart';
import '../../providers/food_log_provider.dart';

/// Food detail screen with complete nutrition information
/// 
/// Displays detailed food information with serving size selector,
/// nutrition breakdown, and meal type selection for logging
class FoodDetailScreen extends ConsumerStatefulWidget {
  final Food food;

  const FoodDetailScreen({
    super.key,
    required this.food,
  });

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  late double _servingSize;
  MealType? _selectedMealType;
  bool _isLoading = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    // Initialize serving size to 1.0
    _servingSize = 1.0;
  }

  /// Handle adding food to log
  Future<void> _handleAddToLog() async {
    if (_selectedMealType == null) {
      _showSnackBar(_l10n.selectMealType, isError: true);
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar(_l10n.loginRequired, isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Scale food by serving size
      final scaledFood = widget.food.scaleByServing(_servingSize);

      // Create food log
      final foodLog = FoodLog(
        id: const Uuid().v4(),
        userId: user.id,
        foodName: scaledFood.name,
        calories: scaledFood.calories,
        protein: scaledFood.protein,
        carbs: scaledFood.carbs,
        fat: scaledFood.fat,
        servingSize: '${_servingSize.toStringAsFixed(1)} x ${widget.food.servingSize}',
        mealType: _selectedMealType!,
        loggedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      // Add to log
      final controller = ref.read(foodLogControllerProvider.notifier);
      final success = await controller.addFoodLog(foodLog, l10n: _l10n);

      if (!mounted) return;

      if (success) {
        _showSnackBar(_l10n.addFoodLogSuccess);
        context.pop();
      } else {
        final error = ref.read(foodLogControllerProvider).error;
        _showSnackBar(error ?? _l10n.addFoodLogFailed, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Show snackbar message
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaledFood = widget.food.scaleByServing(_servingSize);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero Header with Image
          _buildHeroHeader(context),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Food Info Section
                _buildFoodInfo(),

                const SizedBox(height: AppDimensions.spacingLg),

                // Serving Size Selector
                _buildServingSizeSelector(),

                const SizedBox(height: AppDimensions.spacingLg),

                // Nutrition Info Cards
                _buildNutritionCards(scaledFood),

                const SizedBox(height: AppDimensions.spacingLg),

                // Meal Type Selector
                _buildMealTypeSelector(),

                const SizedBox(height: AppDimensions.spacingLg),

                // Add Button
                _buildAddButton(),

                const SizedBox(height: AppDimensions.spacingXl),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build hero header with image and gradient overlay
  Widget _buildHeroHeader(BuildContext context) {
    final imageUrl = widget.food.imageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final cacheWidth = (screenWidth * pixelRatio).round();
    final cacheHeight = (280 * pixelRatio).round();

    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: Container(
        margin: const EdgeInsets.all(AppDimensions.spacingSm),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
          onPressed: () => context.pop(),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Hero Image or Placeholder
            Hero(
              tag: 'food_${widget.food.id}',
              child: hasImage
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      width: screenWidth,
                      height: 280,
                      fit: BoxFit.cover,
                      memCacheWidth: cacheWidth,
                      memCacheHeight: cacheHeight,
                      placeholder: (context, url) => _buildImagePlaceholder(),
                      errorWidget: (context, url, error) =>
                          _buildImagePlaceholder(),
                    )
                  : _buildImagePlaceholder(),
            ),

            // Gradient Overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build image placeholder
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.primaryLight.withOpacity(0.3),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 80,
          color: AppColors.primary,
        ),
      ),
    );
  }

  /// Build food info section
  Widget _buildFoodInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Food Name
          Text(
            widget.food.name,
            style: const TextStyle(
              fontSize: AppDimensions.fontH4,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),

          // Serving Size Badge
          Wrap(
            spacing: AppDimensions.spacingSm,
            children: [
              Chip(
                avatar: const Icon(
                  Icons.straighten,
                  size: AppDimensions.iconSm,
                ),
                label: Text(
                  widget.food.servingSize,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodySm,
                  ),
                ),
                backgroundColor: AppColors.primaryLight.withOpacity(0.2),
                side: BorderSide.none,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build serving size selector
  Widget _buildServingSizeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l10n.foodDetailServingLabel,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyLg,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),

          // Serving Size Controls
          Row(
            children: [
              // Decrease Button
              _buildServingButton(
                icon: Icons.remove,
                onPressed: _servingSize > 0.5
                    ? () {
                        setState(() {
                          _servingSize = (_servingSize - 0.5).clamp(0.5, 5.0);
                        });
                      }
                    : null,
              ),

              // Serving Size Display
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.1),
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Text(
                          _servingSize.toStringAsFixed(1),
                          key: ValueKey<double>(_servingSize),
                          style: const TextStyle(
                            fontSize: AppDimensions.fontH3,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.foodDetailServingUnit,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodySm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Increase Button
              _buildServingButton(
                icon: Icons.add,
                onPressed: _servingSize < 5.0
                    ? () {
                        setState(() {
                          _servingSize = (_servingSize + 0.5).clamp(0.5, 5.0);
                        });
                      }
                    : null,
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spacingMd),

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primaryLight.withOpacity(0.3),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withOpacity(0.2),
              valueIndicatorColor: AppColors.primary,
              valueIndicatorTextStyle: const TextStyle(
                color: AppColors.textWhite,
                fontSize: AppDimensions.fontBodySm,
              ),
            ),
            child: Slider(
              value: _servingSize,
              min: 0.5,
              max: 5.0,
              divisions: 9,
              label: _servingSize.toStringAsFixed(1),
              onChanged: (value) {
                setState(() {
                  _servingSize = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build serving size adjustment button
  Widget _buildServingButton({
    required IconData icon,
    VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: onPressed != null
            ? AppColors.primary
            : AppColors.textDisabled,
        shape: BoxShape.circle,
        boxShadow: onPressed != null
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.textWhite),
        onPressed: onPressed,
      ),
    );
  }

  /// Build nutrition info cards
  Widget _buildNutritionCards(Food scaledFood) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l10n.foodDetailNutritionInfo,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyLg,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: AppDimensions.spacingMd,
            crossAxisSpacing: AppDimensions.spacingMd,
            childAspectRatio: 0.9,
            children: [
              _buildNutritionCard(
                title: _l10n.labelCalories,
                value: scaledFood.calories.toStringAsFixed(0),
                unit: _l10n.unitCal,
                icon: Icons.local_fire_department,
                color: AppColors.secondary,
              ),
              _buildNutritionCard(
                title: _l10n.labelProtein,
                value: scaledFood.protein.toStringAsFixed(1),
                unit: _l10n.unitGram,
                icon: Icons.egg,
                color: AppColors.error,
              ),
              _buildNutritionCard(
                title: _l10n.labelCarbs,
                value: scaledFood.carbs.toStringAsFixed(1),
                unit: _l10n.unitGram,
                icon: Icons.grain,
                color: AppColors.warning,
              ),
              _buildNutritionCard(
                title: _l10n.labelFat,
                value: scaledFood.fat.toStringAsFixed(1),
                unit: _l10n.unitGram,
                icon: Icons.water_drop,
                color: AppColors.info,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build single nutrition card
  Widget _buildNutritionCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppDimensions.borderRadiusLg,
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: AppDimensions.iconLg,
            color: color,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            title,
            style: TextStyle(
              fontSize: AppDimensions.fontBodySm,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: RichText(
              key: ValueKey<String>('$value$unit'),
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontSize: AppDimensions.fontH5,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodySm,
                      color: color.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build meal type selector
  Widget _buildMealTypeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _l10n.addToMeal,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyLg,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Wrap(
            spacing: AppDimensions.spacingMd,
            runSpacing: AppDimensions.spacingMd,
            children: MealType.values.map((mealType) {
              final isSelected = _selectedMealType == mealType;
              return _buildMealTypeChip(
                mealType: mealType,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    _selectedMealType = mealType;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Build meal type chip
  Widget _buildMealTypeChip({
    required MealType mealType,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusLg,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primaryLight.withOpacity(0.1),
          borderRadius: AppDimensions.borderRadiusLg,
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primaryLight.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mealType.icon,
              size: AppDimensions.iconMd,
              color: isSelected ? AppColors.textWhite : AppColors.primary,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Text(
              mealType.label(_l10n),
              style: TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.textWhite : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build add button
  Widget _buildAddButton() {
    final isEnabled = _selectedMealType != null && !_isLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingLg),
      child: SizedBox(
        height: AppDimensions.buttonHeightLg,
        child: ElevatedButton(
          onPressed: isEnabled ? _handleAddToLog : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.textDisabled,
            foregroundColor: AppColors.textWhite,
            elevation: isEnabled ? 4 : 0,
            shadowColor: AppColors.primary.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: AppDimensions.borderRadiusLg,
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: AppDimensions.iconMd,
                  width: AppDimensions.iconMd,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.textWhite,
                    ),
                  ),
                )
              : Text(
                  _l10n.addToLog,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyLg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}
