import 'package:platemate/l10n/app_localizations.dart';

/// Enum representing different activity levels for TDEE calculation
enum ActivityLevel {
  sedentary,
  light,
  moderate,
  active,
  veryActive;

  /// Get localized display name
  String label(AppLocalizations l10n) {
    switch (this) {
      case ActivityLevel.sedentary:
        return l10n.activitySedentaryLabel;
      case ActivityLevel.light:
        return l10n.activityLightLabel;
      case ActivityLevel.moderate:
        return l10n.activityModerateLabel;
      case ActivityLevel.active:
        return l10n.activityActiveLabel;
      case ActivityLevel.veryActive:
        return l10n.activityVeryActiveLabel;
    }
  }

  /// Get localized description
  String description(AppLocalizations l10n) {
    switch (this) {
      case ActivityLevel.sedentary:
        return l10n.activitySedentaryDesc;
      case ActivityLevel.light:
        return l10n.activityLightDesc;
      case ActivityLevel.moderate:
        return l10n.activityModerateDesc;
      case ActivityLevel.active:
        return l10n.activityActiveDesc;
      case ActivityLevel.veryActive:
        return l10n.activityVeryActiveDesc;
    }
  }

  /// Get TDEE multiplier for activity level
  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.light:
        return 1.375;
      case ActivityLevel.moderate:
        return 1.55;
      case ActivityLevel.active:
        return 1.725;
      case ActivityLevel.veryActive:
        return 1.9;
    }
  }

  /// Get value for Supabase storage
  String get toSupabase {
    return name;
  }

  /// Create ActivityLevel from Supabase value
  static ActivityLevel fromSupabase(String value) {
    return ActivityLevel.values.firstWhere(
      (level) => level.name == value,
      orElse: () => throw ArgumentError('Invalid activity level value: $value'),
    );
  }
}
