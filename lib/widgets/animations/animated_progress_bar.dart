import 'package:flutter/material.dart';
import 'package:platemate/constants/app_colors.dart';
import 'package:platemate/constants/app_dimensions.dart';

/// A reusable animated linear progress bar with smooth transitions
///
/// This widget displays a horizontal progress bar that animates smoothly
/// when the value changes. Supports customizable colors, height, and optional labels.
///
/// Example usage:
/// ```dart
/// AnimatedProgressBar(
///   value: 0.65,
///   color: AppColors.primary,
///   height: 8,
///   label: '65g / 100g',
/// )
/// ```
class AnimatedProgressBar extends StatelessWidget {
  /// Progress value between 0.0 and 1.0
  final double value;

  /// Color of the progress indicator
  final Color color;

  /// Background color of the progress bar
  final Color backgroundColor;

  /// Height of the progress bar
  final double height;

  /// Duration of the animation
  final Duration duration;

  /// Optional label to display next to the progress bar
  final String? label;

  /// Text style for the label
  final TextStyle? labelStyle;

  /// Border radius of the progress bar
  final double borderRadius;

  /// Whether to show a gradient effect
  final bool useGradient;

  /// Gradient colors (if useGradient is true)
  final List<Color>? gradientColors;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.divider,
    this.height = 8.0,
    this.duration = const Duration(milliseconds: 500),
    this.label,
    this.labelStyle,
    this.borderRadius = AppDimensions.radiusSm,
    this.useGradient = false,
    this.gradientColors,
  }) : assert(value >= 0.0 && value <= 1.0, 'Value must be between 0.0 and 1.0');

  @override
  Widget build(BuildContext context) {
    final clampedValue = value.clamp(0.0, 1.0);

    final progressBar = TweenAnimationBuilder<double>(
      duration: duration,
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0.0, end: clampedValue),
      builder: (context, animatedValue, child) {
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Stack(
            children: [
              // Animated progress indicator
              FractionallySizedBox(
                widthFactor: animatedValue,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: useGradient && gradientColors != null
                        ? LinearGradient(
                            colors: gradientColors!,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: useGradient ? null : color,
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    // If there's a label, show it next to the progress bar
    if (label != null) {
      return Row(
        children: [
          Expanded(child: progressBar),
          SizedBox(width: AppDimensions.spacingSm),
          Text(
            label!,
            style: labelStyle ??
                TextStyle(
                  fontSize: AppDimensions.fontCaption,
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      );
    }

    return progressBar;
  }
}

/// A vertical variant of the animated progress bar
///
/// Example usage:
/// ```dart
/// AnimatedProgressBarVertical(
///   value: 0.75,
///   color: AppColors.success,
///   width: 12,
///   height: 200,
/// )
/// ```
class AnimatedProgressBarVertical extends StatelessWidget {
  /// Progress value between 0.0 and 1.0
  final double value;

  /// Color of the progress indicator
  final Color color;

  /// Background color of the progress bar
  final Color backgroundColor;

  /// Width of the progress bar
  final double width;

  /// Height of the progress bar
  final double height;

  /// Duration of the animation
  final Duration duration;

  /// Border radius of the progress bar
  final double borderRadius;

  const AnimatedProgressBarVertical({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.divider,
    this.width = 8.0,
    this.height = 200.0,
    this.duration = const Duration(milliseconds: 500),
    this.borderRadius = AppDimensions.radiusSm,
  }) : assert(value >= 0.0 && value <= 1.0, 'Value must be between 0.0 and 1.0');

  @override
  Widget build(BuildContext context) {
    final clampedValue = value.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      duration: duration,
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0.0, end: clampedValue),
      builder: (context, animatedValue, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: animatedValue,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
