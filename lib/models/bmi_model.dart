import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';

/// Model representing BMI calculation result with category
enum BMICategory {
  underweight,
  normal,
  overweight,
  obese,
}

class BMIResult {
  /// BMI value
  final double value;

  /// BMI category
  final BMICategory category;

  /// Color associated with the BMI category
  final Color color;

  /// Creates a new BMIResult instance
  const BMIResult({
    required this.value,
    required this.category,
    required this.color,
  });

  /// Calculate BMI from weight (kg) and height (cm)
  /// 
  /// BMI Formula: weight (kg) / (height (m) * height (m))
  static BMIResult calculate(double weight, double height) {
    // Convert height from cm to meters
    final heightInMeters = height / 100;
    
    // Calculate BMI
    final bmi = weight / (heightInMeters * heightInMeters);
    
    // Determine category and color
    BMICategory category;
    Color color;
    
    if (bmi < 18.5) {
      category = BMICategory.underweight;
      color = Colors.blue;
    } else if (bmi >= 18.5 && bmi < 25) {
      category = BMICategory.normal;
      color = Colors.green;
    } else if (bmi >= 25 && bmi < 30) {
      category = BMICategory.overweight;
      color = Colors.orange;
    } else {
      category = BMICategory.obese;
      color = Colors.red;
    }
    
    return BMIResult(
      value: bmi,
      category: category,
      color: color,
    );
  }

  /// Get localized BMI category label
  String label(AppLocalizations l10n) {
    switch (category) {
      case BMICategory.underweight:
        return l10n.bmiCategoryUnderweight;
      case BMICategory.normal:
        return l10n.bmiCategoryNormal;
      case BMICategory.overweight:
        return l10n.bmiCategoryOverweight;
      case BMICategory.obese:
        return l10n.bmiCategoryObese;
    }
  }

  /// Get localized BMI category description
  String description(AppLocalizations l10n) {
    switch (category) {
      case BMICategory.underweight:
        return l10n.bmiUnderweightDesc;
      case BMICategory.normal:
        return l10n.bmiNormalDesc;
      case BMICategory.overweight:
        return l10n.bmiOverweightDesc;
      case BMICategory.obese:
        return l10n.bmiObeseDesc;
    }
  }

  /// Creates a copy of BMIResult with updated fields
  BMIResult copyWith({
    double? value,
    BMICategory? category,
    Color? color,
  }) {
    return BMIResult(
      value: value ?? this.value,
      category: category ?? this.category,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BMIResult &&
        other.value == value &&
        other.category == category &&
        other.color == color;
  }

  @override
  int get hashCode {
    return Object.hash(value, category, color);
  }
}
