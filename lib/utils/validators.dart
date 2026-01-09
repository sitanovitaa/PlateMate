/// Static class for form field validation
/// 
/// Provides validation methods for common input fields with Indonesian error messages
import 'package:platemate/l10n/app_localizations.dart';

class Validators {
  // Private constructor to prevent instantiation
  Validators._();

  /// Validate email format
  /// 
  /// Checks:
  /// - Not empty
  /// - Contains @ symbol
  /// - Basic email format
  /// 
  /// Parameters:
  /// - [value]: Email string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validateEmail(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validationEmailRequired;
    }
    
    // Basic email regex pattern
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return l10n.errorEmailInvalid;
    }
    
    return null;
  }

  /// Validate password
  /// 
  /// Requirements:
  /// - Not empty
  /// - Minimum 6 characters
  /// 
  /// Parameters:
  /// - [value]: Password string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validatePassword(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validationPasswordRequired;
    }
    
    if (value.length < 6) {
      return l10n.errorPasswordShort;
    }
    
    return null;
  }

  /// Validate name
  /// 
  /// Requirements:
  /// - Not empty
  /// - Not just whitespace
  /// 
  /// Parameters:
  /// - [value]: Name string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validateName(AppLocalizations l10n, String? value) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationNameRequired;
    }
    
    return null;
  }

  /// Validate number with optional min and max constraints
  /// 
  /// Requirements:
  /// - Not empty
  /// - Must be a valid number
  /// - Optional: within min-max range
  /// 
  /// Parameters:
  /// - [value]: Number string to validate
  /// - [min]: Optional minimum value
  /// - [max]: Optional maximum value
  /// 
  /// Returns: Error message or null if valid
  static String? validateNumber(
    AppLocalizations l10n,
    String? value, {
    double? min,
    double? max,
  }) {
    if (value == null || value.isEmpty) {
      return l10n.validationValueRequired;
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return l10n.validationValueInvalidNumber;
    }
    
    if (min != null && number < min) {
      return l10n.validationValueMin(min);
    }
    
    if (max != null && number > max) {
      return l10n.validationValueMax(max);
    }
    
    return null;
  }

  /// Validate age
  /// 
  /// Requirements:
  /// - Not empty
  /// - Must be a valid number
  /// - Between 1 and 120 years
  /// 
  /// Parameters:
  /// - [value]: Age string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validateAge(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validationAgeRequired;
    }
    
    final age = int.tryParse(value);
    if (age == null) {
      return l10n.validationAgeInvalid;
    }
    
    if (age < 1 || age > 120) {
      return l10n.validationAgeRange(1, 120);
    }
    
    return null;
  }

  /// Validate weight
  /// 
  /// Requirements:
  /// - Not empty
  /// - Must be a valid number
  /// - Between 20 and 300 kg
  /// 
  /// Parameters:
  /// - [value]: Weight string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validateWeight(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validationWeightRequired;
    }
    
    final weight = double.tryParse(value);
    if (weight == null) {
      return l10n.validationWeightInvalid;
    }
    
    if (weight < 20 || weight > 300) {
      return l10n.validationWeightRange(20, 300);
    }
    
    return null;
  }

  /// Validate height
  /// 
  /// Requirements:
  /// - Not empty
  /// - Must be a valid number
  /// - Between 50 and 250 cm
  /// 
  /// Parameters:
  /// - [value]: Height string to validate
  /// 
  /// Returns: Error message or null if valid
  static String? validateHeight(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) {
      return l10n.validationHeightRequired;
    }
    
    final height = double.tryParse(value);
    if (height == null) {
      return l10n.validationHeightInvalid;
    }
    
    if (height < 50 || height > 250) {
      return l10n.validationHeightRange(50, 250);
    }
    
    return null;
  }
}
