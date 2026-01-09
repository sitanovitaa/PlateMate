import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:platemate/constants/app_colors.dart';

/// A reusable animated donut/ring chart widget that animates from 0 to the consumed value
///
/// This widget displays a circular progress indicator with customizable colors
/// and a center widget slot for displaying text or other content.
///
/// Example usage:
/// ```dart
/// AnimatedRingChart(
///   consumed: 1500,
///   target: 2000,
///   consumedColor: AppColors.primary,
///   remainingColor: AppColors.divider,
///   center: Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [
///       Text('1500', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
///       Text('/ 2000 cal', style: TextStyle(fontSize: 12)),
///     ],
///   ),
/// )
/// ```
class AnimatedRingChart extends StatefulWidget {
  /// The consumed value to display
  final double consumed;

  /// The target/total value
  final double target;

  /// Duration of the animation
  final Duration duration;

  /// Color for the consumed portion
  final Color consumedColor;

  /// Color for the remaining portion
  final Color remainingColor;

  /// Widget to display in the center of the ring
  final Widget? center;

  /// Stroke width of the ring
  final double strokeWidth;

  /// Size of the chart
  final double size;

  const AnimatedRingChart({
    super.key,
    required this.consumed,
    required this.target,
    this.duration = const Duration(seconds: 1),
    this.consumedColor = AppColors.primary,
    this.remainingColor = AppColors.divider,
    this.center,
    this.strokeWidth = 12.0,
    this.size = 120.0,
  });

  @override
  State<AnimatedRingChart> createState() => _AnimatedRingChartState();
}

class _AnimatedRingChartState extends State<AnimatedRingChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousConsumed = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: widget.consumed,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedRingChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Animate to new value if consumed or target changed
    if (oldWidget.consumed != widget.consumed ||
        oldWidget.target != widget.target) {
      _previousConsumed = oldWidget.consumed;

      _animation = Tween<double>(
        begin: _previousConsumed,
        end: widget.consumed,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));

      _controller
        ..reset()
        ..forward();
    }

    // Update duration if changed
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final double percentage = widget.target > 0
              ? (_animation.value / widget.target).clamp(0.0, 1.0)
              : 0.0;

          return CustomPaint(
            painter: _RingChartPainter(
              percentage: percentage,
              consumedColor: widget.consumedColor,
              remainingColor: widget.remainingColor,
              strokeWidth: widget.strokeWidth,
            ),
            child: Center(child: widget.center),
          );
        },
      ),
    );
  }
}

/// Custom painter for drawing the ring chart
class _RingChartPainter extends CustomPainter {
  final double percentage;
  final Color consumedColor;
  final Color remainingColor;
  final double strokeWidth;

  _RingChartPainter({
    required this.percentage,
    required this.consumedColor,
    required this.remainingColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    const startAngle = -math.pi / 2; // Start from top

    // Draw remaining/background arc
    final remainingPaint = Paint()
      ..color = remainingColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, remainingPaint);

    // Draw consumed arc
    if (percentage > 0) {
      final consumedPaint = Paint()
        ..color = consumedColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * percentage;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        consumedPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingChartPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.consumedColor != consumedColor ||
        oldDelegate.remainingColor != remainingColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
