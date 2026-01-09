import 'package:flutter/material.dart';

/// Application dimension and spacing constants for PlateMate
/// Provides consistent sizing and spacing throughout the app
class AppDimensions {
  // Prevent instantiation
  AppDimensions._();

  // Spacing Values
  /// Extra small spacing: 4.0
  static const double spacingXs = 4.0;
  
  /// Small spacing: 8.0
  static const double spacingSm = 8.0;
  
  /// Medium spacing: 16.0
  static const double spacingMd = 16.0;
  
  /// Large spacing: 24.0
  static const double spacingLg = 24.0;
  
  /// Extra large spacing: 32.0
  static const double spacingXl = 32.0;
  
  /// Extra extra large spacing: 48.0
  static const double spacingXxl = 48.0;

  // Border Radius Values
  /// Small border radius: 4.0
  static const double radiusSm = 4.0;
  
  /// Medium border radius: 8.0
  static const double radiusMd = 8.0;
  
  /// Large border radius: 12.0
  static const double radiusLg = 12.0;
  
  /// Extra large border radius: 16.0
  static const double radiusXl = 16.0;
  
  /// Circular border radius: 100.0
  static const double radiusCircular = 100.0;

  // Border Radius Objects
  static const BorderRadius borderRadiusSm = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius borderRadiusMd = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius borderRadiusLg = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius borderRadiusXl = BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius borderRadiusCircular = BorderRadius.all(Radius.circular(radiusCircular));

  // Icon Sizes
  /// Extra small icon size: 16.0
  static const double iconXs = 16.0;
  
  /// Small icon size: 20.0
  static const double iconSm = 20.0;
  
  /// Medium icon size: 24.0
  static const double iconMd = 24.0;
  
  /// Large icon size: 32.0
  static const double iconLg = 32.0;
  
  /// Extra large icon size: 48.0
  static const double iconXl = 48.0;
  
  /// Extra extra large icon size: 64.0
  static const double iconXxl = 64.0;

  // Font Sizes
  /// Caption font size: 12.0
  static const double fontCaption = 12.0;
  
  /// Body small font size: 14.0
  static const double fontBodySm = 14.0;
  
  /// Body medium font size: 16.0
  static const double fontBodyMd = 16.0;
  
  /// Body large font size: 18.0
  static const double fontBodyLg = 18.0;
  
  /// Heading 6 font size: 20.0
  static const double fontH6 = 20.0;
  
  /// Heading 5 font size: 24.0
  static const double fontH5 = 24.0;
  
  /// Heading 4 font size: 28.0
  static const double fontH4 = 28.0;
  
  /// Heading 3 font size: 32.0
  static const double fontH3 = 32.0;
  
  /// Heading 2 font size: 36.0
  static const double fontH2 = 36.0;
  
  /// Heading 1 font size: 40.0
  static const double fontH1 = 40.0;

  // Screen Padding
  /// Horizontal screen padding: 16.0
  static const double screenPaddingHorizontal = 16.0;
  
  /// Vertical screen padding: 16.0
  static const double screenPaddingVertical = 16.0;
  
  /// Screen padding EdgeInsets
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenPaddingHorizontal,
    vertical: screenPaddingVertical,
  );
  
  /// Horizontal only screen padding
  static const EdgeInsets screenPaddingH = EdgeInsets.symmetric(
    horizontal: screenPaddingHorizontal,
  );
  
  /// Vertical only screen padding
  static const EdgeInsets screenPaddingV = EdgeInsets.symmetric(
    vertical: screenPaddingVertical,
  );

  // Button Heights
  /// Small button height: 36.0
  static const double buttonHeightSm = 36.0;
  
  /// Medium button height: 48.0
  static const double buttonHeightMd = 48.0;
  
  /// Large button height: 56.0
  static const double buttonHeightLg = 56.0;

  // Input Field Heights
  /// Standard input field height: 48.0
  static const double inputHeight = 48.0;
  
  /// Large input field height: 56.0
  static const double inputHeightLg = 56.0;

  // Card Dimensions
  /// Standard card elevation: 2.0
  static const double cardElevation = 2.0;
  
  /// Hover card elevation: 4.0
  static const double cardElevationHover = 4.0;
  
  /// Card padding: 16.0
  static const double cardPadding = 16.0;
  
  /// Card padding EdgeInsets
  static const EdgeInsets cardPaddingInsets = EdgeInsets.all(cardPadding);

  // Avatar Sizes
  /// Small avatar size: 32.0
  static const double avatarSm = 32.0;
  
  /// Medium avatar size: 48.0
  static const double avatarMd = 48.0;
  
  /// Large avatar size: 64.0
  static const double avatarLg = 64.0;
  
  /// Extra large avatar size: 96.0
  static const double avatarXl = 96.0;

  // Divider Thickness
  /// Standard divider thickness: 1.0
  static const double dividerThickness = 1.0;
  
  /// Thick divider: 2.0
  static const double dividerThick = 2.0;

  // AppBar Height
  /// Standard AppBar height: 56.0
  static const double appBarHeight = 56.0;

  // Bottom Navigation Height
  /// Bottom navigation bar height: 60.0
  static const double bottomNavHeight = 60.0;
}
