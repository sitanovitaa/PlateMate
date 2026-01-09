import 'package:flutter/material.dart';

/// A widget that provides a pulsing/breathing animation
///
/// This widget continuously scales its child up and down,
/// perfect for drawing attention or indicating active state.
///
/// Example usage:
/// ```dart
/// PulseAnimation(
///   child: Icon(
///     Icons.notifications,
///     color: AppColors.error,
///     size: 32,
///   ),
/// )
/// ```
class PulseAnimation extends StatefulWidget {
  /// The child widget to animate
  final Widget child;

  /// Duration of one complete pulse cycle
  final Duration duration;

  /// Minimum scale factor
  final double minScale;

  /// Maximum scale factor
  final double maxScale;

  /// Animation curve
  final Curve curve;

  /// Whether the animation should loop continuously
  final bool loop;

  const PulseAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.minScale = 1.0,
    this.maxScale = 1.2,
    this.curve = Curves.easeInOut,
    this.loop = true,
  });

  @override
  State<PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<PulseAnimation>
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

    _scaleAnimation = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    // Start animation
    if (widget.loop) {
      _controller.repeat(reverse: true);
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(PulseAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update duration if changed
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    // Update scale if changed
    if (oldWidget.minScale != widget.minScale ||
        oldWidget.maxScale != widget.maxScale) {
      _scaleAnimation = Tween<double>(
        begin: widget.minScale,
        end: widget.maxScale,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      ));
    }

    // Update loop behavior if changed
    if (oldWidget.loop != widget.loop) {
      if (widget.loop) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A widget that provides a pulsing glow effect
///
/// This widget adds a glowing shadow that pulses around the child,
/// creating an attention-grabbing effect.
///
/// Example usage:
/// ```dart
/// PulseGlow(
///   color: AppColors.primary,
///   child: Container(
///     padding: EdgeInsets.all(16),
///     decoration: BoxDecoration(
///       color: AppColors.primary,
///       shape: BoxShape.circle,
///     ),
///     child: Icon(Icons.add, color: Colors.white),
///   ),
/// )
/// ```
class PulseGlow extends StatefulWidget {
  /// The child widget to wrap with the glow effect
  final Widget child;

  /// Duration of one complete pulse cycle
  final Duration duration;

  /// Color of the glow
  final Color color;

  /// Minimum blur radius
  final double minBlur;

  /// Maximum blur radius
  final double maxBlur;

  /// Animation curve
  final Curve curve;

  const PulseGlow({
    super.key,
    required this.child,
    required this.color,
    this.duration = const Duration(milliseconds: 1000),
    this.minBlur = 0.0,
    this.maxBlur = 20.0,
    this.curve = Curves.easeInOut,
  });

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _blurAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _blurAnimation = Tween<double>(
      begin: widget.minBlur,
      end: widget.maxBlur,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PulseGlow oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    if (oldWidget.minBlur != widget.minBlur ||
        oldWidget.maxBlur != widget.maxBlur) {
      _blurAnimation = Tween<double>(
        begin: widget.minBlur,
        end: widget.maxBlur,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blurAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.5),
                blurRadius: _blurAnimation.value,
                spreadRadius: _blurAnimation.value / 4,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
