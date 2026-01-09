import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';

/// Shows an error dialog with icon, title, message, and action buttons
/// 
/// Returns true if user pressed "Retry", false if "Close"
Future<bool> showErrorDialog({
  required BuildContext context,
  String? title,
  required String message,
  VoidCallback? onRetry,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingMd,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error icon
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: AppDimensions.iconXl,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Title
            Text(
              title ?? l10n.dialogError,
              style: const TextStyle(
                fontSize: AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          // Close button
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              l10n.btnClose,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          
          // Retry button (if callback provided)
          if (onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
                onRetry();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingLg,
                  vertical: AppDimensions.spacingMd,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDimensions.borderRadiusMd,
                ),
              ),
              child: Text(
                l10n.btnRetry,
                style: const TextStyle(
                  fontSize: AppDimensions.fontBodyMd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLg,
          0,
          AppDimensions.spacingLg,
          AppDimensions.spacingMd,
        ),
      );
    },
  );

  return result ?? false;
}

/// Shows a success dialog with icon, title, and message
/// 
/// Automatically dismisses after duration if autoDismiss is true
Future<void> showSuccessDialog({
  required BuildContext context,
  String? title,
  required String message,
  bool autoDismiss = false,
  Duration dismissDuration = const Duration(seconds: 2),
}) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      final l10n = AppLocalizations.of(context)!;
      // Auto dismiss after duration
      if (autoDismiss) {
        Future.delayed(dismissDuration, () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });
      }

      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingMd,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success icon
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: AppColors.success,
                size: AppDimensions.iconXl,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Title
            Text(
              title ?? l10n.dialogSuccess,
              style: const TextStyle(
                fontSize: AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: autoDismiss
            ? null
            : [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.textWhite,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingMd,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.borderRadiusMd,
                    ),
                  ),
                  child: Text(
                    l10n.btnOk,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
        actionsPadding: autoDismiss
            ? null
            : const EdgeInsets.fromLTRB(
                AppDimensions.spacingLg,
                0,
                AppDimensions.spacingLg,
                AppDimensions.spacingMd,
              ),
      );
    },
  );
}

/// Shows a confirmation dialog with custom title and message
/// 
/// Returns true if user confirms, false if cancelled
Future<bool> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmText,
  String? cancelText,
  bool isDangerous = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      final l10n = AppLocalizations.of(context)!;
      final confirmLabel = confirmText ?? l10n.btnYes;
      final cancelLabel = cancelText ?? l10n.btnNo;
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: AppDimensions.fontH6,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          // Cancel button
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              cancelLabel,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          
          // Confirm button
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDangerous ? AppColors.error : AppColors.primary,
              foregroundColor: AppColors.textWhite,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLg,
                vertical: AppDimensions.spacingMd,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.borderRadiusMd,
              ),
            ),
            child: Text(
              confirmLabel,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

/// Shows a warning dialog with icon, title, and message
Future<void> showWarningDialog({
  required BuildContext context,
  String? title,
  required String message,
}) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      final l10n = AppLocalizations.of(context)!;
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        contentPadding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingLg,
          AppDimensions.spacingMd,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Warning icon
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_outlined,
                color: AppColors.warning,
                size: AppDimensions.iconXl,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            
            // Title
            Text(
              title ?? l10n.dialogWarning,
              style: const TextStyle(
                fontSize: AppDimensions.fontH6,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLg,
                vertical: AppDimensions.spacingMd,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.borderRadiusMd,
              ),
            ),
            child: Text(
              l10n.btnOk,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLg,
          0,
          AppDimensions.spacingLg,
          AppDimensions.spacingMd,
        ),
      );
    },
  );
}
