import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A widget wrapper that provides a pop/bounce effect on tap
///
/// This widget scales up and then back to normal when tapped,
/// providing tactile feedback with haptic vibration.
///
/// Example usage:
/// ```dart
/// PopAnimation(
///   onTap: () {
///     print('Button tapped!');
///   },
///   child: Container(
///     padding: EdgeInsets.all(16),
///     decoration: BoxDecoration(
///       color: AppColors.primary,
///       borderRadius: BorderRadius.circular(12),
///     ),
///     child: Text('Tap me!'),
///   ),
/// )
/// ```
class PopAnimation extends StatefulWidget {
  /// The child widget to wrap with the animation
  final Widget child;

  /// Callback when the widget is tapped
  final VoidCallback? onTap;

  /// Duration of the pop animation
  final Duration duration;

  /// Maximum scale factor for the pop effect
  final double scale;

  /// Whether to enable haptic feedback
  final bool enableHaptic;

  /// Haptic feedback type
  final HapticFeedbackType hapticType;

  const PopAnimation({
    super.key,
    required this.child,
    this.onTap,
    this.duration = const Duration(milliseconds: 150),
    this.scale = 1.1,
    this.enableHaptic = true,
    this.hapticType = HapticFeedbackType.light,
  });

  @override
  State<PopAnimation> createState() => _PopAnimationState();
}

class _PopAnimationState extends State<PopAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: widget.scale)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: widget.scale, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(PopAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (widget.enableHaptic) {
      switch (widget.hapticType) {
        case HapticFeedbackType.light:
          await HapticFeedback.lightImpact();
          break;
        case HapticFeedbackType.medium:
          await HapticFeedback.mediumImpact();
          break;
        case HapticFeedbackType.heavy:
          await HapticFeedback.heavyImpact();
          break;
        case HapticFeedbackType.selection:
          await HapticFeedback.selectionClick();
          break;
      }
    }

    // Play animation
    _controller.forward(from: 0);

    // Call the onTap callback
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Types of haptic feedback available
enum HapticFeedbackType {
  light,
  medium,
  heavy,
  selection,
}
