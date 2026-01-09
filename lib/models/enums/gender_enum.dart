import 'package:platemate/l10n/app_localizations.dart';

/// Enum representing gender options for user profile
enum Gender {
  male,
  female;

  /// Get localized display name
  String label(AppLocalizations l10n) {
    switch (this) {
      case Gender.male:
        return l10n.genderMale;
      case Gender.female:
        return l10n.genderFemale;
    }
  }

  /// Get value for Supabase storage
  String get toSupabase {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
    }
  }

  /// Create Gender from Supabase value
  static Gender fromSupabase(String value) {
    switch (value.toLowerCase()) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      default:
        throw ArgumentError('Invalid gender value: $value');
    }
  }
}
