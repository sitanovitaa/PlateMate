import 'dart:async';
import 'package:flutter/foundation.dart';

/// Performance optimization utilities for debouncing, throttling, and rebuild management
/// 
/// Provides utilities to reduce unnecessary operations and widget rebuilds
/// for improved app performance and responsiveness.

/// Debounces a function call, delaying execution until after a specified duration
/// has passed since the last invocation.
/// 
/// Useful for search inputs, text field changes, and other high-frequency events
/// where you only want to process the final value after user stops typing.
/// 
/// Example:
/// ```dart
/// final searchDebouncer = Debouncer(duration: Duration(milliseconds: 500));
/// 
/// void onSearchChanged(String query) {
///   searchDebouncer.call(() {
///     performSearch(query);
///   });
/// }
/// ```
class Debouncer {
  /// Duration to wait before executing the action
  final Duration duration;
  
  Timer? _timer;

  Debouncer({
    this.duration = const Duration(milliseconds: 500),
  });

  /// Calls the action after the debounce duration
  /// 
  /// If called again before duration expires, resets the timer.
  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  /// Cancels any pending debounced action
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Disposes the debouncer and cancels any pending action
  void dispose() {
    cancel();
  }
}

/// Throttles a function call, ensuring it's executed at most once per specified duration.
/// 
/// Unlike debounce, throttle executes immediately on first call, then ignores
/// subsequent calls until the duration has passed.
/// 
/// Useful for scroll events, resize handlers, and other continuous events
/// where you want regular updates but not on every single event.
/// 
/// Example:
/// ```dart
/// final scrollThrottler = Throttler(duration: Duration(milliseconds: 200));
/// 
/// void onScroll() {
///   scrollThrottler.call(() {
///     updateScrollPosition();
///   });
/// }
/// ```
class Throttler {
  /// Duration to wait between executions
  final Duration duration;
  
  Timer? _timer;
  DateTime? _lastExecutionTime;

  Throttler({
    this.duration = const Duration(milliseconds: 200),
  });

  /// Calls the action if enough time has passed since last execution
  void call(VoidCallback action) {
    final now = DateTime.now();
    
    // Execute immediately on first call
    if (_lastExecutionTime == null) {
      _execute(action, now);
      return;
    }
    
    // Check if enough time has passed
    final timeSinceLastExecution = now.difference(_lastExecutionTime!);
    if (timeSinceLastExecution >= duration) {
      _execute(action, now);
    } else {
      // Schedule execution after remaining duration
      _timer?.cancel();
      final remainingDuration = duration - timeSinceLastExecution;
      _timer = Timer(remainingDuration, () {
        _execute(action, DateTime.now());
      });
    }
  }

  void _execute(VoidCallback action, DateTime executionTime) {
    _lastExecutionTime = executionTime;
    action();
  }

  /// Cancels any pending throttled action
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Disposes the throttler and cancels any pending action
  void dispose() {
    cancel();
  }
}

/// Utility class for optimizing widget rebuilds
class RebuildOptimizer {
  /// Checks if two values are deeply equal to prevent unnecessary rebuilds
  /// 
  /// Uses Flutter's built-in deep equality checking.
  static bool shouldRebuild<T>(T oldValue, T newValue) {
    // Use listEquals for lists, mapEquals for maps, setEquals for sets
    if (oldValue is List && newValue is List) {
      return !listEquals(oldValue, newValue);
    }
    
    if (oldValue is Map && newValue is Map) {
      return !mapEquals(oldValue, newValue);
    }
    
    if (oldValue is Set && newValue is Set) {
      return !setEquals(oldValue, newValue);
    }
    
    // For other types, use standard equality
    return oldValue != newValue;
  }

  /// Creates a key for widgets based on data to optimize rebuilds
  /// 
  /// Useful for ListView.builder and other collection widgets.
  static String generateKey(dynamic data) {
    if (data is Map && data.containsKey('id')) {
      return data['id'].toString();
    }
    
    return data.hashCode.toString();
  }
}

/// Extension on Duration for common performance-related durations
extension PerformanceDuration on Duration {
  /// Standard debounce duration for search inputs (500ms)
  static const Duration searchDebounce = Duration(milliseconds: 500);
  
  /// Short debounce for quick inputs (300ms)
  static const Duration shortDebounce = Duration(milliseconds: 300);
  
  /// Standard throttle for scroll events (200ms)
  static const Duration scrollThrottle = Duration(milliseconds: 200);
  
  /// Animation frame duration (16ms for 60fps)
  static const Duration animationFrame = Duration(milliseconds: 16);
}
