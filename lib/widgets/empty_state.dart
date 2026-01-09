import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';

/// Widget to display empty state with icon, title, subtitle, and optional action
///
/// Used when a list or section has no data to display.
/// Provides consistent empty state design across the app.
class EmptyState extends StatelessWidget {
  /// Icon to display
  final IconData icon;

  /// Main title text
  final String title;

  /// Subtitle/description text
  final String? subtitle;

  /// Optional action button text
  final String? actionText;

  /// Callback when action button is pressed
  final VoidCallback? onAction;

  /// Icon size
  final double iconSize;

  /// Icon color
  final Color? iconColor;

  /// Whether to show in compact mode
  final bool compact;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionText,
    this.onAction,
    this.iconSize = AppDimensions.iconXxl,
    this.iconColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: compact
            ? const EdgeInsets.all(AppDimensions.spacingMd)
            : const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: compact
                  ? const EdgeInsets.all(AppDimensions.spacingMd)
                  : const EdgeInsets.all(AppDimensions.spacingLg),
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.textHint).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: compact ? iconSize * 0.7 : iconSize,
                color: iconColor ?? AppColors.textHint,
              ),
            ),
            SizedBox(
              height: compact
                  ? AppDimensions.spacingMd
                  : AppDimensions.spacingLg,
            ),

            // Title
            Text(
              title,
              style: TextStyle(
                fontSize: compact
                    ? AppDimensions.fontBodyLg
                    : AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            // Subtitle
            if (subtitle != null) ...[
              SizedBox(
                height: compact
                    ? AppDimensions.spacingSm
                    : AppDimensions.spacingMd,
              ),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: compact
                      ? AppDimensions.fontBodySm
                      : AppDimensions.fontBodyMd,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // Action button
            if (actionText != null && onAction != null) ...[
              SizedBox(
                height: compact
                    ? AppDimensions.spacingMd
                    : AppDimensions.spacingLg,
              ),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: AppDimensions.iconSm),
                label: Text(
                  actionText!,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  elevation: 2,
                  padding: compact
                      ? const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingMd,
                          vertical: AppDimensions.spacingSm,
                        )
                      : const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingLg,
                          vertical: AppDimensions.spacingMd,
                        ),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusMd,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Specialized empty state for search results
class SearchEmptyState extends StatelessWidget {
  /// Search query that returned no results
  final String query;

  /// Optional action button text
  final String? actionText;

  /// Callback when action button is pressed
  final VoidCallback? onAction;

  const SearchEmptyState({
    super.key,
    required this.query,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.search_off,
      title: l10n.emptySearchTitle,
      subtitle: l10n.emptySearchSubtitle(query),
      actionText: actionText,
      onAction: onAction,
      iconColor: AppColors.textHint,
    );
  }
}

/// Specialized empty state for no internet connection
class NoConnectionEmptyState extends StatelessWidget {
  /// Optional retry callback
  final VoidCallback? onRetry;

  const NoConnectionEmptyState({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.wifi_off,
      title: l10n.emptyNoConnectionTitle,
      subtitle: l10n.errorNetwork,
      actionText: onRetry != null ? l10n.btnRetry : null,
      onAction: onRetry,
      iconColor: AppColors.error,
    );
  }
}

/// Specialized empty state for error conditions
class ErrorEmptyState extends StatelessWidget {
  /// Error message to display
  final String message;

  /// Optional retry callback
  final VoidCallback? onRetry;

  const ErrorEmptyState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.error_outline,
      title: l10n.emptyErrorTitle,
      subtitle: message,
      actionText: onRetry != null ? l10n.btnRetry : null,
      onAction: onRetry,
      iconColor: AppColors.error,
    );
  }
}

/// Specialized empty state for no data/meals
class NoMealsEmptyState extends StatelessWidget {
  /// Optional action callback to add meal
  final VoidCallback? onAddMeal;

  const NoMealsEmptyState({super.key, this.onAddMeal});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.restaurant_outlined,
      title: l10n.emptyNoMeals,
      subtitle: l10n.emptyNoMealsSubtitle,
      actionText: onAddMeal != null ? l10n.emptyAddMealAction : null,
      onAction: onAddMeal,
      iconColor: AppColors.primary,
    );
  }
}

/// Specialized empty state for no history
class NoHistoryEmptyState extends StatelessWidget {
  const NoHistoryEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.history,
      title: l10n.emptyNoHistory,
      subtitle: l10n.emptyHistorySubtitle,
      iconColor: AppColors.primary,
    );
  }
}
