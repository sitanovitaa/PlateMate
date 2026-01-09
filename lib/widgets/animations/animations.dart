/// Animation widgets and micro-interactions for PlateMate
///
/// This library provides reusable animation components for creating
/// smooth and engaging user experiences throughout the app.
///
/// Available animations:
/// - [AnimatedRingChart]: Animated donut/ring chart for displaying progress
/// - [AnimatedProgressBar]: Linear progress bar with smooth transitions
/// - [PopAnimation]: Pop/bounce effect on tap with haptic feedback
/// - [FadeSlideAnimation]: Fade and slide-in animation for list items
/// - [ShimmerBox], [ShimmerCircle], [ShimmerFoodCard]: Loading skeletons
/// - [PulseAnimation]: Pulsing effect for highlighting elements
/// - [CountUpAnimation]: Animated number counter for metrics
///
/// Example usage:
/// ```dart
/// import 'package:platemate/widgets/animations/animations.dart';
///
/// // Use any animation widget
/// AnimatedRingChart(
///   consumed: 1500,
///   target: 2000,
/// );
/// ```
library;

// Core animation widgets
export 'animated_ring_chart.dart';
export 'animated_progress_bar.dart';
export 'pop_animation.dart';
export 'fade_slide_animation.dart';
export 'shimmer_loading.dart';
export 'pulse_animation.dart';
export 'count_up_animation.dart';
