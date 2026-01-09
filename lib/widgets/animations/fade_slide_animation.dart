import 'package:flutter/material.dart';

/// A widget that provides fade and slide-in animation
///
/// This widget is perfect for creating staggered list animations
/// or animating widgets into view from different directions.
///
/// Example usage:
/// ```dart
/// FadeSlideAnimation(
///   delay: Duration(milliseconds: 100),
///   direction: SlideDirection.up,
///   child: ListTile(
///     title: Text('Animated Item'),
///   ),
/// )
/// ```
class FadeSlideAnimation extends StatefulWidget {
  /// The child widget to animate
  final Widget child;

  /// Delay before starting the animation
  final Duration delay;

  /// Duration of the animation
  final Duration duration;

  /// Direction to slide from
  final SlideDirection direction;

  /// Distance to slide (in pixels)
  final double slideDistance;

  /// Animation curve
  final Curve curve;

  const FadeSlideAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.direction = SlideDirection.up,
    this.slideDistance = 50.0,
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<FadeSlideAnimation> createState() => _FadeSlideAnimationState();
}

class _FadeSlideAnimationState extends State<FadeSlideAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    _slideAnimation = _createSlideAnimation();

    // Start animation after delay
    _startAnimationWithDelay();
  }

  Animation<Offset> _createSlideAnimation() {
    Offset begin;
    switch (widget.direction) {
      case SlideDirection.up:
        begin = Offset(0, widget.slideDistance / 100);
        break;
      case SlideDirection.down:
        begin = Offset(0, -widget.slideDistance / 100);
        break;
      case SlideDirection.left:
        begin = Offset(widget.slideDistance / 100, 0);
        break;
      case SlideDirection.right:
        begin = Offset(-widget.slideDistance / 100, 0);
        break;
    }

    return Tween<Offset>(
      begin: begin,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));
  }

  Future<void> _startAnimationWithDelay() async {
    if (widget.delay > Duration.zero) {
      await Future.delayed(widget.delay);
    }
    if (mounted && !_hasStarted) {
      _hasStarted = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(FadeSlideAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update duration if changed
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    // Update slide animation if direction or distance changed
    if (oldWidget.direction != widget.direction ||
        oldWidget.slideDistance != widget.slideDistance) {
      _slideAnimation = _createSlideAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

/// Directions for slide animation
enum SlideDirection {
  /// Slide from bottom to top
  up,

  /// Slide from top to bottom
  down,

  /// Slide from right to left
  left,

  /// Slide from left to right
  right,
}

/// Builder widget for creating staggered list animations
///
/// Example usage:
/// ```dart
/// StaggeredListAnimation(
///   children: [
///     Card(child: Text('Item 1')),
///     Card(child: Text('Item 2')),
///     Card(child: Text('Item 3')),
///   ],
///   staggerDelay: Duration(milliseconds: 100),
/// )
/// ```
class StaggeredListAnimation extends StatelessWidget {
  /// List of children to animate
  final List<Widget> children;

  /// Delay between each item animation
  final Duration staggerDelay;

  /// Base duration for each animation
  final Duration duration;

  /// Direction to slide from
  final SlideDirection direction;

  /// Distance to slide
  final double slideDistance;

  const StaggeredListAnimation({
    super.key,
    required this.children,
    this.staggerDelay = const Duration(milliseconds: 100),
    this.duration = const Duration(milliseconds: 500),
    this.direction = SlideDirection.up,
    this.slideDistance = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        children.length,
        (index) => FadeSlideAnimation(
          delay: staggerDelay * index,
          duration: duration,
          direction: direction,
          slideDistance: slideDistance,
          child: children[index],
        ),
      ),
    );
  }
}
