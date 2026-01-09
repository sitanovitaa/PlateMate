import 'package:flutter/material.dart';
import 'package:platemate/constants/app_colors.dart';

/// An animated number counter that smoothly counts from begin to end
///
/// This widget is perfect for displaying changing numeric values like
/// calories, protein, or any other metrics that need to animate.
///
/// Example usage:
/// ```dart
/// CountUpAnimation(
///   begin: 0,
///   end: 1500,
///   duration: Duration(seconds: 1),
///   style: TextStyle(
///     fontSize: 32,
///     fontWeight: FontWeight.bold,
///     color: AppColors.primary,
///   ),
///   suffix: ' cal',
/// )
/// ```
class CountUpAnimation extends StatelessWidget {
  /// Starting value
  final double begin;

  /// Ending value
  final double end;

  /// Duration of the counting animation
  final Duration duration;

  /// Text style for the number
  final TextStyle? style;

  /// Optional prefix (e.g., '$')
  final String? prefix;

  /// Optional suffix (e.g., ' cal', 'g', '%')
  final String? suffix;

  /// Number of decimal places to display
  final int decimalPlaces;

  /// Animation curve
  final Curve curve;

  /// Custom number formatter
  final String Function(double)? formatter;

  const CountUpAnimation({
    super.key,
    required this.begin,
    required this.end,
    this.duration = const Duration(milliseconds: 800),
    this.style,
    this.prefix,
    this.suffix,
    this.decimalPlaces = 0,
    this.curve = Curves.easeOutCubic,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle = style ??
        const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        );

    return TweenAnimationBuilder<double>(
      duration: duration,
      curve: curve,
      tween: Tween<double>(begin: begin, end: end),
      builder: (context, value, child) {
        final String formattedValue = formatter != null
            ? formatter!(value)
            : value.toStringAsFixed(decimalPlaces);

        return Text(
          '${prefix ?? ''}$formattedValue${suffix ?? ''}',
          style: defaultStyle,
        );
      },
    );
  }
}

/// A widget that displays multiple animated counters in a row
///
/// Perfect for showing multiple metrics side by side.
///
/// Example usage:
/// ```dart
/// CounterRow(
///   counters: [
///     CounterData(
///       value: 1500,
///       label: 'Calories',
///       suffix: ' cal',
///     ),
///     CounterData(
///       value: 75,
///       label: 'Protein',
///       suffix: 'g',
///     ),
///     CounterData(
///       value: 200,
///       label: 'Carbs',
///       suffix: 'g',
///     ),
///   ],
/// )
/// ```
class CounterRow extends StatelessWidget {
  /// List of counter data to display
  final List<CounterData> counters;

  /// Duration for all counters
  final Duration duration;

  /// Spacing between counters
  final double spacing;

  const CounterRow({
    super.key,
    required this.counters,
    this.duration = const Duration(milliseconds: 800),
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: counters.map((counter) {
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CountUpAnimation(
                begin: 0,
                end: counter.value,
                duration: duration,
                style: counter.valueStyle ??
                    const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                suffix: counter.suffix,
                prefix: counter.prefix,
                decimalPlaces: counter.decimalPlaces,
              ),
              if (counter.label != null) ...[
                const SizedBox(height: 4),
                Text(
                  counter.label!,
                  style: counter.labelStyle ??
                      const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Data class for counter information
class CounterData {
  /// The numeric value to display
  final double value;

  /// Optional label below the number
  final String? label;

  /// Optional prefix for the value
  final String? prefix;

  /// Optional suffix for the value
  final String? suffix;

  /// Number of decimal places
  final int decimalPlaces;

  /// Style for the value text
  final TextStyle? valueStyle;

  /// Style for the label text
  final TextStyle? labelStyle;

  const CounterData({
    required this.value,
    this.label,
    this.prefix,
    this.suffix,
    this.decimalPlaces = 0,
    this.valueStyle,
    this.labelStyle,
  });
}

/// An animated percentage indicator with count-up animation
///
/// Example usage:
/// ```dart
/// AnimatedPercentage(
///   percentage: 75.5,
///   size: 120,
///   strokeWidth: 12,
///   color: AppColors.success,
/// )
/// ```
class AnimatedPercentage extends StatelessWidget {
  /// Percentage value (0-100)
  final double percentage;

  /// Size of the circular indicator
  final double size;

  /// Stroke width of the circle
  final double strokeWidth;

  /// Color of the progress indicator
  final Color color;

  /// Background color
  final Color backgroundColor;

  /// Duration of the animation
  final Duration duration;

  /// Number of decimal places for percentage display
  final int decimalPlaces;

  const AnimatedPercentage({
    super.key,
    required this.percentage,
    this.size = 100,
    this.strokeWidth = 10,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.divider,
    this.duration = const Duration(milliseconds: 800),
    this.decimalPlaces = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circular progress indicator
          TweenAnimationBuilder<double>(
            duration: duration,
            curve: Curves.easeOutCubic,
            tween: Tween<double>(begin: 0, end: percentage / 100),
            builder: (context, value, child) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: strokeWidth,
                backgroundColor: backgroundColor,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
          // Animated percentage text
          CountUpAnimation(
            begin: 0,
            end: percentage,
            duration: duration,
            suffix: '%',
            decimalPlaces: decimalPlaces,
            style: TextStyle(
              fontSize: size * 0.25,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
