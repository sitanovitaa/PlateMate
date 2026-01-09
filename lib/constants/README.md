# PlateMate Constants

This directory contains all the theme and constant values for the PlateMate application.

## Files Overview

### 1. **app_colors.dart**
Contains all color definitions used throughout the app.

**Features:**
- Primary color: Mint Green (#4ECDC4) - symbolizes health
- Secondary color: Orange (#FF6B35) - symbolizes energy
- BMI category colors (Underweight: Blue, Normal: Green, Overweight: Yellow, Obese: Red)
- Background, text, and semantic colors
- Helper methods: `getBMIColor(double bmi)`, `getBMIColorWithOpacity(double bmi, double opacity)`

**Usage:**
```dart
import 'package:platemate/constants/app_colors.dart';

Container(
  color: AppColors.primary,
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.textWhite),
  ),
)

// BMI color helper
Color bmiColor = AppColors.getBMIColor(23.5); // Returns bmiNormal (green)
```

### 2. **app_dimensions.dart**
Defines all spacing, sizing, and dimension values.

**Features:**
- Spacing values (xs: 4, sm: 8, md: 16, lg: 24, xl: 32, xxl: 48)
- Border radius values with pre-built BorderRadius objects
- Icon sizes (xs: 16, sm: 20, md: 24, lg: 32, xl: 48, xxl: 64)
- Font sizes (caption, body, headings)
- Screen padding EdgeInsets
- Button and input heights
- Card, avatar, and other component dimensions

**Usage:**
```dart
import 'package:platemate/constants/app_dimensions.dart';

Padding(
  padding: AppDimensions.screenPadding,
  child: Container(
    decoration: BoxDecoration(
      borderRadius: AppDimensions.borderRadiusLg,
    ),
    child: Icon(
      Icons.home,
      size: AppDimensions.iconMd,
    ),
  ),
)
```

### 3. **app_strings.dart**
Centralized location for all text strings in the app (in Bahasa Indonesia).

**Features:**
- App name and tagline
- Meal types (Sarapan, Makan Siang, Makan Malam, Snack)
- Health goals (Turunkan Berat, Pertahankan, Naikkan Berat)
- Common button texts, labels, and messages
- Error and success messages
- Navigation and UI labels

**Usage:**
```dart
import 'package:platemate/constants/app_strings.dart';

AppBar(
  title: Text(AppStrings.appName),
)

ElevatedButton(
  onPressed: () {},
  child: Text(AppStrings.btnContinue),
)

Text(AppStrings.mealBreakfast) // "Sarapan"
```

### 4. **app_theme.dart**
Complete Material Design theme configuration.

**Features:**
- Light theme with mint green AppBar
- Complete typography system
- Button themes (Elevated, Outlined, Text)
- Input decoration theme
- Card, Chip, Icon themes
- Bottom navigation, Dialog, SnackBar themes
- Material 3 enabled

**Usage:**
```dart
import 'package:platemate/constants/app_theme.dart';

MaterialApp(
  theme: AppTheme.lightTheme,
  home: MyHomePage(),
)
```

### 5. **constants.dart** (Barrel File)
Exports all constants from a single import.

**Usage:**
```dart
// Instead of importing each file separately:
import 'package:platemate/constants/app_colors.dart';
import 'package:platemate/constants/app_dimensions.dart';
import 'package:platemate/constants/app_strings.dart';
import 'package:platemate/constants/app_theme.dart';

// Just import the barrel file:
import 'package:platemate/constants/constants.dart';

// Now you can use all constants:
AppColors.primary
AppDimensions.spacingMd
AppStrings.appName
AppTheme.lightTheme
```

## Color Scheme

### Primary Colors
- **Primary (Mint Green)**: `#4ECDC4` - Main brand color, represents health
- **Secondary (Orange)**: `#FF6B35` - Accent color, represents energy

### BMI Colors
- **Underweight**: Blue `#42A5F5`
- **Normal**: Green `#66BB6A`
- **Overweight**: Yellow `#FFEE58`
- **Obese**: Red `#EF5350`

## Best Practices

1. **Always use constants** instead of hardcoded values
2. **Import via barrel file** for cleaner imports
3. **Use semantic colors** (success, warning, error) for consistent UI
4. **Leverage dimension constants** for consistent spacing
5. **Use AppStrings** for all text to make internationalization easier later

## Example Widget

```dart
import 'package:flutter/material.dart';
import 'package:platemate/constants/constants.dart';

class ExampleCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusLg,
      ),
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: AppDimensions.spacingMd),
            Text(
              AppStrings.appTagline,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppDimensions.spacingLg),
            ElevatedButton(
              onPressed: () {},
              child: Text(AppStrings.btnContinue),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Notes

- All classes use private constructors to prevent instantiation
- All values are static const for optimal performance
- Theme follows Material Design 3 guidelines
- Colors are accessibility-friendly
- Dimensions follow 8px grid system for consistency
