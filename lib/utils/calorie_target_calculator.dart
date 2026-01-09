import '../models/enums/goal_enum.dart';

/// Static class for calculating daily calorie targets based on fitness goals
class CalorieTargetCalculator {
  // Private constructor to prevent instantiation
  CalorieTargetCalculator._();

  /// Calculate daily calorie target based on TDEE and fitness goal
  /// 
  /// Adjustments:
  /// - Lose weight: TDEE - 500 calories (deficit for weight loss)
  /// - Maintain weight: TDEE (maintenance calories)
  /// - Gain weight: TDEE + 500 calories (surplus for weight gain)
  /// 
  /// Parameters:
  /// - [tdee]: Total Daily Energy Expenditure in calories
  /// - [goal]: Fitness goal (lose, maintain, or gain)
  /// 
  /// Returns: Target daily calories
  static double calculate({
    required double tdee,
    required Goal goal,
  }) {
    // Use the calorie adjustment from Goal enum
    return tdee + goal.calorieAdjustment;
  }

  /// Calculate macronutrient targets based on target calories
  /// 
  /// Standard ratio:
  /// - Protein: 30% of total calories (4 cal/gram)
  /// - Carbohydrates: 40% of total calories (4 cal/gram)
  /// - Fats: 30% of total calories (9 cal/gram)
  /// 
  /// Parameters:
  /// - [targetCalories]: Daily calorie target
  /// 
  /// Returns: Map with protein, carbs, and fat in grams
  static Map<String, double> calculateMacros({
    required double targetCalories,
  }) {
    // Calculate calories for each macro
    final proteinCalories = targetCalories * 0.30;  // 30%
    final carbsCalories = targetCalories * 0.40;    // 40%
    final fatCalories = targetCalories * 0.30;      // 30%
    
    // Convert calories to grams
    // Protein: 4 calories per gram
    // Carbs: 4 calories per gram
    // Fat: 9 calories per gram
    final proteinGrams = proteinCalories / 4;
    final carbsGrams = carbsCalories / 4;
    final fatGrams = fatCalories / 9;
    
    return {
      'protein': proteinGrams,
      'carbs': carbsGrams,
      'fat': fatGrams,
    };
  }
}
