import 'dart:math' as math;

/// Model representing daily nutrition statistics and targets
class NutritionStats {
  /// Total calories consumed today
  final double totalCalories;

  /// Total protein consumed today (grams)
  final double totalProtein;

  /// Total carbs consumed today (grams)
  final double totalCarbs;

  /// Total fat consumed today (grams)
  final double totalFat;

  /// Target daily calories
  final int targetCalories;

  /// Target daily protein (grams)
  final double targetProtein;

  /// Target daily carbs (grams)
  final double targetCarbs;

  /// Target daily fat (grams)
  final double targetFat;

  /// Creates a new NutritionStats instance
  const NutritionStats({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFat,
  });

  /// Get remaining calories to reach target
  double get remainingCalories => math.max(0, targetCalories - totalCalories);

  /// Get remaining protein to reach target
  double get remainingProtein => math.max(0, targetProtein - totalProtein);

  /// Get remaining carbs to reach target
  double get remainingCarbs => math.max(0, targetCarbs - totalCarbs);

  /// Get remaining fat to reach target
  double get remainingFat => math.max(0, targetFat - totalFat);

  /// Get percentage of calories consumed (0.0 to 1.0)
  double get caloriesPercentage {
    if (targetCalories == 0) return 0.0;
    return math.min(1.0, totalCalories / targetCalories);
  }

  /// Get percentage of protein consumed (0.0 to 1.0)
  double get proteinPercentage {
    if (targetProtein == 0) return 0.0;
    return math.min(1.0, totalProtein / targetProtein);
  }

  /// Get percentage of carbs consumed (0.0 to 1.0)
  double get carbsPercentage {
    if (targetCarbs == 0) return 0.0;
    return math.min(1.0, totalCarbs / targetCarbs);
  }

  /// Get percentage of fat consumed (0.0 to 1.0)
  double get fatPercentage {
    if (targetFat == 0) return 0.0;
    return math.min(1.0, totalFat / targetFat);
  }

  /// Check if calories are over target
  bool get isOverCalories => totalCalories > targetCalories;

  /// Check if protein is over target
  bool get isOverProtein => totalProtein > targetProtein;

  /// Check if carbs are over target
  bool get isOverCarbs => totalCarbs > targetCarbs;

  /// Check if fat is over target
  bool get isOverFat => totalFat > targetFat;

  /// Creates a copy of NutritionStats with updated fields
  NutritionStats copyWith({
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFat,
    int? targetCalories,
    double? targetProtein,
    double? targetCarbs,
    double? targetFat,
  }) {
    return NutritionStats(
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFat: totalFat ?? this.totalFat,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProtein: targetProtein ?? this.targetProtein,
      targetCarbs: targetCarbs ?? this.targetCarbs,
      targetFat: targetFat ?? this.targetFat,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is NutritionStats &&
        other.totalCalories == totalCalories &&
        other.totalProtein == totalProtein &&
        other.totalCarbs == totalCarbs &&
        other.totalFat == totalFat &&
        other.targetCalories == targetCalories &&
        other.targetProtein == targetProtein &&
        other.targetCarbs == targetCarbs &&
        other.targetFat == targetFat;
  }

  @override
  int get hashCode {
    return Object.hash(
      totalCalories,
      totalProtein,
      totalCarbs,
      totalFat,
      targetCalories,
      targetProtein,
      targetCarbs,
      targetFat,
    );
  }
}
