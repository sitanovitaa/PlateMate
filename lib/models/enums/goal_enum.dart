import 'package:platemate/l10n/app_localizations.dart';

/// Enum representing user's fitness goals
enum Goal {
  lose,
  maintain,
  gain;

  /// Get localized display name
  String label(AppLocalizations l10n) {
    switch (this) {
      case Goal.lose:
        return l10n.goalLoseWeight;
      case Goal.maintain:
        return l10n.goalMaintainWeight;
      case Goal.gain:
        return l10n.goalGainWeight;
    }
  }

  /// Get calorie adjustment for goal (-500, 0, +500)
  int get calorieAdjustment {
    switch (this) {
      case Goal.lose:
        return -500;
      case Goal.maintain:
        return 0;
      case Goal.gain:
        return 500;
    }
  }

  /// Get value for Supabase storage
  String get toSupabase {
    return name;
  }

  /// Create Goal from Supabase value
  static Goal fromSupabase(String value) {
    return Goal.values.firstWhere(
      (goal) => goal.name == value,
      orElse: () => throw ArgumentError('Invalid goal value: $value'),
    );
  }
}
