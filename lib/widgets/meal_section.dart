import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';
import '../models/models.dart';
import 'food_list_item.dart';
import 'empty_state.dart';

/// Section widget for grouping food logs by meal type
/// 
/// Displays a header with meal type icon and name, followed by a list
/// of food items. Supports collapsible/expandable functionality and
/// empty state when no foods are logged for this meal.
class MealSection extends StatefulWidget {
  /// Type of meal (breakfast, lunch, dinner, snack)
  final MealType mealType;
  
  /// List of food logs for this meal
  final List<FoodLog> foodLogs;
  
  /// Callback when a food item is tapped
  final void Function(FoodLog)? onFoodTap;
  
  /// Callback when a food item is deleted
  final void Function(FoodLog)? onFoodDelete;
  
  /// Whether the section is initially expanded
  final bool initiallyExpanded;
  
  /// Whether to show add button in header
  final bool showAddButton;
  
  /// Callback when add button is tapped
  final VoidCallback? onAddFood;

  const MealSection({
    super.key,
    required this.mealType,
    required this.foodLogs,
    this.onFoodTap,
    this.onFoodDelete,
    this.initiallyExpanded = true,
    this.showAddButton = false,
    this.onAddFood,
  });

  @override
  State<MealSection> createState() => _MealSectionState();
}

class _MealSectionState extends State<MealSection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalCalories = widget.foodLogs.fold<double>(
      0.0,
      (sum, log) => sum + log.calories,
    );

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.spacingSm,
      ),
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusLg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: Row(
                children: [
                  // Meal type icon
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.spacingSm),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: AppDimensions.borderRadiusMd,
                    ),
                    child: Icon(
                      widget.mealType.icon,
                      color: AppColors.primary,
                      size: AppDimensions.iconMd,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  
                  // Meal type name and calorie count
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.mealType.label(l10n),
                          style: const TextStyle(
                            fontSize: AppDimensions.fontBodyLg,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (widget.foodLogs.isNotEmpty) ...[
                          const SizedBox(height: AppDimensions.spacingXs),
                          Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                size: AppDimensions.iconXs,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: AppDimensions.spacingXs),
                              Text(
                                '${totalCalories.toStringAsFixed(0)} ${l10n.unitCal}',
                                style: const TextStyle(
                                  fontSize: AppDimensions.fontBodySm,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.spacingXs),
                              Text(
                                l10n.mealItemCount(widget.foodLogs.length),
                                style: const TextStyle(
                                  fontSize: AppDimensions.fontBodySm,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  // Add button
                  if (widget.showAddButton && widget.onAddFood != null)
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.primary,
                      iconSize: AppDimensions.iconMd,
                      onPressed: widget.onAddFood,
                      tooltip: l10n.addFoodTitle,
                    ),
                  
                  // Expand/collapse indicator
                  Icon(
                    _isExpanded 
                        ? Icons.keyboard_arrow_up 
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                    size: AppDimensions.iconMd,
                  ),
                ],
              ),
            ),
          ),
          
          // Divider
          if (_isExpanded && widget.foodLogs.isNotEmpty)
            const Divider(height: 1),
          
          // Food list or empty state
          if (_isExpanded)
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: widget.foodLogs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppDimensions.spacingLg),
                      child: EmptyState(
                        icon: Icons.restaurant_outlined,
                        title: l10n.emptyNoMeals,
                        subtitle: l10n.emptyNoMealsSubtitle,
                        actionText: widget.onAddFood != null
                            ? l10n.emptyAddMealAction
                            : null,
                        onAction: widget.onAddFood,
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppDimensions.spacingMd),
                      itemCount: widget.foodLogs.length,
                      separatorBuilder: (context, index) => 
                          const SizedBox(height: AppDimensions.spacingSm),
                      itemBuilder: (context, index) {
                        final foodLog = widget.foodLogs[index];
                        
                        // Convert FoodLog to Food for display
                        final food = Food(
                          id: foodLog.id,
                          name: foodLog.foodName,
                          calories: foodLog.calories,
                          protein: foodLog.protein,
                          carbs: foodLog.carbs,
                          fat: foodLog.fat,
                          servingSize: foodLog.servingSize,
                        );
                        
                        return FoodListItem(
                          food: food,
                          onTap: widget.onFoodTap != null 
                              ? () => widget.onFoodTap!(foodLog)
                              : null,
                          onDelete: widget.onFoodDelete != null
                              ? () => widget.onFoodDelete!(foodLog)
                              : null,
                          showDeleteButton: widget.onFoodDelete != null,
                          heroTag: 'food_${foodLog.id}',
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}
