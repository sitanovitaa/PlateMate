import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';

/// Widget that displays error state with retry functionality
/// 
/// Shows an error icon, error message, and a retry button.
/// Used for handling recoverable errors where user can retry the action.
class RetryWidget extends StatelessWidget {
  /// Error message to display
  final String message;
  
  /// Callback when retry button is pressed
  final VoidCallback onRetry;
  
  /// Optional custom error icon
  final IconData? icon;
  
  /// Optional title (defaults to "Terjadi Kesalahan")
  final String? title;
  
  /// Whether to show in compact mode (smaller padding and icons)
  final bool compact;
  
  /// Custom button text (defaults to "Coba Lagi")
  final String? retryText;
  
  /// Whether the retry button should be loading
  final bool isLoading;

  const RetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon,
    this.title,
    this.compact = false,
    this.retryText,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: compact
            ? const EdgeInsets.all(AppDimensions.spacingMd)
            : const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error icon
            Container(
              padding: compact
                  ? const EdgeInsets.all(AppDimensions.spacingMd)
                  : const EdgeInsets.all(AppDimensions.spacingLg),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? Icons.error_outline,
                size: compact 
                    ? AppDimensions.iconXl 
                    : AppDimensions.iconXxl,
                color: AppColors.error,
              ),
            ),
            SizedBox(
              height: compact 
                  ? AppDimensions.spacingMd 
                  : AppDimensions.spacingLg,
            ),
            
            // Title
            Text(
              title ?? l10n.errorTitleGeneral,
              style: TextStyle(
                fontSize: compact 
                    ? AppDimensions.fontBodyLg 
                    : AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: compact 
                  ? AppDimensions.spacingSm 
                  : AppDimensions.spacingMd,
            ),
            
            // Error message
            Text(
              message,
              style: TextStyle(
                fontSize: compact 
                    ? AppDimensions.fontBodySm 
                    : AppDimensions.fontBodyMd,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(
              height: compact 
                  ? AppDimensions.spacingMd 
                  : AppDimensions.spacingLg,
            ),
            
            // Retry button
            ElevatedButton.icon(
              onPressed: isLoading ? null : onRetry,
              icon: isLoading
                  ? const SizedBox(
                      width: AppDimensions.iconSm,
                      height: AppDimensions.iconSm,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.textWhite,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.refresh,
                      size: AppDimensions.iconSm,
                    ),
              label: Text(
                retryText ?? l10n.btnRetry,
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
        ),
      ),
    );
  }
}

/// Compact inline retry widget for use in lists or cards
class InlineRetryWidget extends StatelessWidget {
  /// Error message to display
  final String message;
  
  /// Callback when retry button is pressed
  final VoidCallback onRetry;
  
  /// Whether the retry button should be loading
  final bool isLoading;

  const InlineRetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.05),
        borderRadius: AppDimensions.borderRadiusMd,
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Error icon
          Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: AppDimensions.iconMd,
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          
          // Error message
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          
          // Retry button
          TextButton.icon(
            onPressed: isLoading ? null : onRetry,
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    size: AppDimensions.iconSm,
                  ),
            label: Text(
              l10n.btnRetry,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingSm,
                vertical: AppDimensions.spacingSm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Network error retry widget with specific network icon
class NetworkRetryWidget extends StatelessWidget {
  /// Callback when retry button is pressed
  final VoidCallback onRetry;
  
  /// Whether the retry button should be loading
  final bool isLoading;
  
  /// Whether to show in compact mode
  final bool compact;

  const NetworkRetryWidget({
    super.key,
    required this.onRetry,
    this.isLoading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RetryWidget(
      message: l10n.errorNetwork,
      onRetry: onRetry,
      icon: Icons.wifi_off,
      title: l10n.noConnectionTitle,
      compact: compact,
      isLoading: isLoading,
    );
  }
}

/// Server error retry widget
class ServerRetryWidget extends StatelessWidget {
  /// Callback when retry button is pressed
  final VoidCallback onRetry;
  
  /// Whether the retry button should be loading
  final bool isLoading;
  
  /// Whether to show in compact mode
  final bool compact;

  const ServerRetryWidget({
    super.key,
    required this.onRetry,
    this.isLoading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RetryWidget(
      message: l10n.errorServer,
      onRetry: onRetry,
      icon: Icons.cloud_off,
      title: l10n.serverErrorTitle,
      compact: compact,
      isLoading: isLoading,
    );
  }
}
