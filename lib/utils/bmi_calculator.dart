import '../models/bmi_model.dart';

/// Static class for calculating Body Mass Index (BMI)
/// 
/// BMI is a measure of body fat based on height and weight.
class BMICalculator {
  // Private constructor to prevent instantiation
  BMICalculator._();

  /// Calculate BMI and return result with category and color
  /// 
  /// Formula: BMI = weight (kg) / (height in m)^2
  /// 
  /// Categories:
  /// - < 18.5: Kurus (Underweight) - Blue
  /// - 18.5-24.9: Normal - Green
  /// - 25-29.9: Gemuk (Overweight) - Orange
  /// - >= 30: Obesitas (Obese) - Red
  /// 
  /// Parameters:
  /// - [weight]: Body weight in kilograms
  /// - [height]: Height in centimeters
  /// 
  /// Returns: BMIResult object containing value, category, and color
  static BMIResult calculate({
    required double weight,
    required double height,
  }) {
    return BMIResult.calculate(weight, height);
  }
}
