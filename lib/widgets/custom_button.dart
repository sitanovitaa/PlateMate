import 'package:flutter/material.dart';
import '../constants/constants.dart';

/// Primary filled button with app's primary color
/// 
/// Full-width button with loading and disabled states.
/// Used for main actions in forms and screens.
class PrimaryButton extends StatelessWidget {
  /// Button label text
  final String text;
  
  /// Callback when button is pressed
  final VoidCallback? onPressed;
  
  /// Whether button is in loading state
  final bool isLoading;
  
  /// Whether button is disabled
  final bool isDisabled;
  
  /// Optional leading icon
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isDisabled && !isLoading && onPressed != null;

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeightMd,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          disabledBackgroundColor: AppColors.textDisabled,
          disabledForegroundColor: AppColors.textWhite,
          elevation: isEnabled ? 2 : 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: AppDimensions.iconSm,
                width: AppDimensions.iconSm,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: AppDimensions.iconSm),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
      ),
    );
  }
}

/// Secondary filled button with app's secondary color (orange)
/// 
/// Full-width button with loading and disabled states.
/// Used for alternative actions that need emphasis.
class SecondaryButton extends StatelessWidget {
  /// Button label text
  final String text;
  
  /// Callback when button is pressed
  final VoidCallback? onPressed;
  
  /// Whether button is in loading state
  final bool isLoading;
  
  /// Whether button is disabled
  final bool isDisabled;
  
  /// Optional leading icon
  final IconData? icon;

  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isDisabled && !isLoading && onPressed != null;

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeightMd,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.textWhite,
          disabledBackgroundColor: AppColors.textDisabled,
          disabledForegroundColor: AppColors.textWhite,
          elevation: isEnabled ? 2 : 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: AppDimensions.iconSm,
                width: AppDimensions.iconSm,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: AppDimensions.iconSm),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
      ),
    );
  }
}

/// Outline button with border only, transparent background
/// 
/// Full-width button with loading and disabled states.
/// Used for secondary actions or cancel operations.
class OutlineButton extends StatelessWidget {
  /// Button label text
  final String text;
  
  /// Callback when button is pressed
  final VoidCallback? onPressed;
  
  /// Whether button is in loading state
  final bool isLoading;
  
  /// Whether button is disabled
  final bool isDisabled;
  
  /// Optional leading icon
  final IconData? icon;

  const OutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isDisabled && !isLoading && onPressed != null;

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeightMd,
      child: OutlinedButton(
        onPressed: isEnabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          disabledForegroundColor: AppColors.textDisabled,
          side: BorderSide(
            color: isEnabled ? AppColors.primary : AppColors.textDisabled,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMd,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: AppDimensions.iconSm,
                width: AppDimensions.iconSm,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: AppDimensions.iconSm),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Text(
                    text,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
      ),
    );
  }
}

/// Text-only button without background or border
/// 
/// Used for tertiary actions like "Skip" or "Learn more".
class TextOnlyButton extends StatelessWidget {
  /// Button label text
  final String text;
  
  /// Callback when button is pressed
  final VoidCallback? onPressed;
  
  /// Whether button is in loading state
  final bool isLoading;
  
  /// Whether button is disabled
  final bool isDisabled;
  
  /// Optional leading icon
  final IconData? icon;

  const TextOnlyButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isDisabled && !isLoading && onPressed != null;

    return TextButton(
      onPressed: isEnabled ? onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.textDisabled,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingSm,
        ),
      ),
      child: isLoading
          ? const SizedBox(
              height: AppDimensions.iconSm,
              width: AppDimensions.iconSm,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            )
          : icon != null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: AppDimensions.iconSm),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Text(
                  text,
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
    );
  }
}
