import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';
import '../models/models.dart';
import 'cached_food_image.dart';

/// Card widget to display a food item in a list
/// 
/// Shows food image (or placeholder), name, calories, and serving size.
/// Supports tap interaction, swipe-to-delete, and Hero animations.
class FoodListItem extends StatelessWidget {
  /// Food data to display
  final Food food;
  
  /// Callback when item is tapped
  final VoidCallback? onTap;
  
  /// Callback when item is deleted (swipe or button)
  final VoidCallback? onDelete;
  
  /// Whether to show delete button/swipe
  final bool showDeleteButton;
  
  /// Optional hero tag for image animation
  final String? heroTag;

  const FoodListItem({
    super.key,
    required this.food,
    this.onTap,
    this.onDelete,
    this.showDeleteButton = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Widget card = Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusLg,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.borderRadiusLg,
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Row(
            children: [
              // Food image with Hero animation support
              _buildFoodImage(),
              const SizedBox(width: AppDimensions.spacingMd),
              
              // Food details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Food name
                    Text(
                      food.name,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    
                    // Calories
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          size: AppDimensions.iconXs,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: AppDimensions.spacingXs),
                        Text(
                          '${food.calories.toStringAsFixed(0)} ${l10n.unitCal}',
                          style: const TextStyle(
                            fontSize: AppDimensions.fontBodySm,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    
                    // Serving size
                    Text(
                      food.servingSize,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodySm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Delete button (if enabled)
              if (showDeleteButton && onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.error,
                  iconSize: AppDimensions.iconMd,
                  onPressed: onDelete,
                  tooltip: l10n.btnDelete,
                ),
            ],
          ),
        ),
      ),
    );

    // Wrap with Dismissible for swipe-to-delete
    if (showDeleteButton && onDelete != null) {
      return Dismissible(
        key: Key(food.id),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          onDelete?.call();
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.error,
            borderRadius: AppDimensions.borderRadiusLg,
          ),
          child: const Icon(
            Icons.delete,
            color: AppColors.textWhite,
            size: AppDimensions.iconLg,
          ),
        ),
        child: card,
      );
    }

    return card;
  }

  Widget _buildFoodImage() {
    final imageWidget = food.imageUrl != null && food.imageUrl!.isNotEmpty
        ? CachedFoodImage(
            imageUrl: food.imageUrl!,
            width: 80,
            height: 80,
            borderRadius: AppDimensions.borderRadiusMd,
            fit: BoxFit.cover,
          )
        : _buildPlaceholder();

    // Wrap with Hero if tag is provided
    if (heroTag != null) {
      return Hero(
        tag: heroTag!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: AppDimensions.borderRadiusMd,
      ),
      child: const Icon(
        Icons.restaurant,
        size: AppDimensions.iconLg,
        color: AppColors.textHint,
      ),
    );
  }
}
