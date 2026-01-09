import '../models/enums/activity_level_enum.dart';

/// Static class for calculating Total Daily Energy Expenditure (TDEE)
/// 
/// TDEE represents the total number of calories burned per day including
/// all physical activities and exercise.
class TDEECalculator {
  // Private constructor to prevent instantiation
  TDEECalculator._();

  /// Calculate TDEE by multiplying BMR with activity level multiplier
  /// 
  /// Multipliers:
  /// - Sedentary (little or no exercise): 1.2
  /// - Light (exercise 1-3 times/week): 1.375
  /// - Moderate (exercise 3-5 times/week): 1.55
  /// - Active (exercise 6-7 times/week): 1.725
  /// - Very Active (hard exercise every day): 1.9
  /// 
  /// Parameters:
  /// - [bmr]: Basal Metabolic Rate in calories per day
  /// - [activityLevel]: User's activity level
  /// 
  /// Returns: TDEE value in calories per day
  static double calculate({
    required double bmr,
    required ActivityLevel activityLevel,
  }) {
    // Use the multiplier from ActivityLevel enum
    return bmr * activityLevel.multiplier;
  }
}
