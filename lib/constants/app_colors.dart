import 'package:flutter/material.dart';

/// Application color constants for PlateMate
/// Defines the complete color palette including primary, secondary, and semantic colors
class AppColors {
  // Prevent instantiation
  AppColors._();

  // Primary Colors - Mint Green (represents health)
  static const Color primary = Color(0xFF4ECDC4);
  static const Color primaryLight = Color(0xFF7FE5DD);
  static const Color primaryDark = Color(0xFF2BA59D);
  
  // Secondary/Accent Colors - Orange (represents energy)
  static const Color secondary = Color(0xFFFF6B35);
  static const Color secondaryLight = Color(0xFFFF8D5E);
  static const Color secondaryDark = Color(0xFFE55220);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundWarm = Color(0xFFFFF3E8);
  static const Color backgroundDeepGreen = Color(0xFF0F4B43);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF2C2C2C);

  // Text Colors
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textHint = Color(0xFFADB5BD);
  static const Color textDisabled = Color(0xFFCED4DA);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFFE0E0E0);

  // Semantic Colors
  static const Color success = Color(0xFF28A745);
  static const Color successLight = Color(0xFF5CB85C);
  static const Color warning = Color(0xFFFFC107);
  static const Color warningLight = Color(0xFFFFD54F);
  static const Color error = Color(0xFFDC3545);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color info = Color(0xFF17A2B8);
  static const Color infoLight = Color(0xFF4FC3F7);

  // BMI Category Colors
  /// Color for Underweight BMI category
  static const Color bmiUnderweight = Color(0xFF42A5F5); // Blue
  
  /// Color for Normal/Healthy BMI category
  static const Color bmiNormal = Color(0xFF66BB6A); // Green
  
  /// Color for Overweight BMI category
  static const Color bmiOverweight = Color(0xFFFFEE58); // Yellow
  
  /// Color for Obese BMI category
  static const Color bmiObese = Color(0xFFEF5350); // Red

  // Additional UI Colors
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF424242);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color transparent = Color(0x00000000);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient authBackgroundGradient = LinearGradient(
    colors: [backgroundDeepGreen, backgroundDeepGreen, primary],
    stops: [0.0, 0.75, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Get BMI category color based on BMI value
  static Color getBMIColor(double bmi) {
    if (bmi < 18.5) {
      return bmiUnderweight;
    } else if (bmi < 25) {
      return bmiNormal;
    } else if (bmi < 30) {
      return bmiOverweight;
    } else {
      return bmiObese;
    }
  }

  /// Get BMI category color with opacity
  static Color getBMIColorWithOpacity(double bmi, double opacity) {
    return getBMIColor(bmi).withOpacity(opacity);
  }
}
