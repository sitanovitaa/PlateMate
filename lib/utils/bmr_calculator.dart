import '../models/enums/gender_enum.dart';

/// Static class for calculating Basal Metabolic Rate (BMR)
/// 
/// Uses the Mifflin-St Jeor Equation which is considered one of the most
/// accurate BMR calculation methods.
class BMRCalculator {
  // Private constructor to prevent instantiation
  BMRCalculator._();

  /// Calculate BMR using the Mifflin-St Jeor Equation
  /// 
  /// Formula:
  /// - Male: BMR = (10 × weight in kg) + (6.25 × height in cm) − (5 × age in years) + 5
  /// - Female: BMR = (10 × weight in kg) + (6.25 × height in cm) − (5 × age in years) − 161
  /// 
  /// Parameters:
  /// - [weight]: Body weight in kilograms
  /// - [height]: Height in centimeters
  /// - [age]: Age in years
  /// - [gender]: Gender (male or female)
  /// 
  /// Returns: BMR value in calories per day
  static double calculate({
    required double weight,
    required double height,
    required int age,
    required Gender gender,
  }) {
    // Base calculation: (10 × weight) + (6.25 × height) − (5 × age)
    final baseCalculation = (10 * weight) + (6.25 * height) - (5 * age);
    
    // Add gender-specific adjustment
    final bmr = gender == Gender.male
        ? baseCalculation + 5      // Male adjustment: +5
        : baseCalculation - 161;   // Female adjustment: -161
    
    return bmr;
  }
}
