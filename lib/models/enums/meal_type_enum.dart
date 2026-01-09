import 'package:flutter/material.dart';
import 'package:platemate/l10n/app_localizations.dart';

/// Enum representing different meal types throughout the day
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  /// Get localized display name
  String label(AppLocalizations l10n) {
    switch (this) {
      case MealType.breakfast:
        return l10n.mealBreakfast;
      case MealType.lunch:
        return l10n.mealLunch;
      case MealType.dinner:
        return l10n.mealDinner;
      case MealType.snack:
        return l10n.mealSnack;
    }
  }

  /// Get icon for meal type
  IconData get icon {
    switch (this) {
      case MealType.breakfast:
        return Icons.wb_sunny;
      case MealType.lunch:
        return Icons.wb_sunny_outlined;
      case MealType.dinner:
        return Icons.nightlight_round;
      case MealType.snack:
        return Icons.fastfood;
    }
  }

  /// Get value for Supabase storage
  String get toSupabase {
    return name;
  }

  /// Create MealType from Supabase value
  static MealType fromSupabase(String value) {
    return MealType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => throw ArgumentError('Invalid meal type value: $value'),
    );
  }
}
