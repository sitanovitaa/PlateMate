import 'package:flutter/foundation.dart';

/// Application configuration constants
/// 
/// Contains version information, build numbers, environment settings,
/// and feature flags for the PlateMate application.
class AppConfig {
  // Private constructor to prevent instantiation
  AppConfig._();

  // ==================== Version Information ====================
  
  /// Application version string (semantic versioning)
  /// 
  /// Format: MAJOR.MINOR.PATCH
  /// - MAJOR: Breaking changes
  /// - MINOR: New features, backwards compatible
  /// - PATCH: Bug fixes, backwards compatible
  static const String appVersion = '1.0.0';
  
  /// Build number (incremented with each build)
  /// 
  /// Used by app stores for version tracking
  static const int buildNumber = 1;
  
  /// Full version string (version + build)
  static String get fullVersion => '$appVersion+$buildNumber';

  // ==================== Environment Configuration ====================
  
  /// Current environment mode
  static AppEnvironment get environment {
    // In release mode, always use production
    if (kReleaseMode) {
      return AppEnvironment.production;
    }
    
    // In debug/profile mode, check environment variable or use development
    // You can customize this based on your needs
    const String? env = String.fromEnvironment('ENV', defaultValue: 'dev');
    
    switch (env) {
      case 'prod':
      case 'production':
        return AppEnvironment.production;
      case 'staging':
      case 'stg':
        return AppEnvironment.staging;
      case 'dev':
      case 'development':
      default:
        return AppEnvironment.development;
    }
  }
  
  /// Check if running in development environment
  static bool get isDevelopment => environment == AppEnvironment.development;
  
  /// Check if running in staging environment
  static bool get isStaging => environment == AppEnvironment.staging;
  
  /// Check if running in production environment
  static bool get isProduction => environment == AppEnvironment.production;
  
  /// Check if running in debug mode
  static bool get isDebugMode => kDebugMode;
  
  /// Check if running in release mode
  static bool get isReleaseMode => kReleaseMode;
  
  /// Check if running in profile mode
  static bool get isProfileMode => kProfileMode;

  // ==================== Feature Flags ====================
  
  /// Enable/disable AI estimation feature
  static const bool enableAIEstimation = true;
  
  /// Enable/disable offline mode support
  static const bool enableOfflineMode = true;
  
  /// Enable/disable water tracking feature
  static const bool enableWaterTracking = true;
  
  /// Enable/disable detailed analytics
  static const bool enableAnalytics = true;  // Set to true when analytics is integrated

  /// Enable/disable crash reporting
  static const bool enableCrashReporting = false;  // Set to true when crash reporting is integrated

  /// Enable/disable performance monitoring
  static const bool enablePerformanceMonitoring = false;  // Set to true in production

  /// Enable/disable detailed logging
  static bool get enableDetailedLogging => isDebugMode || isDevelopment;

  /// Enable/disable API call logging
  static bool get enableAPILogging => isDebugMode || isDevelopment;

  /// Enable/disable experimental features
  static bool get enableExperimentalFeatures => isDevelopment;

  /// Enable/disable premium features (RevenueCat integration)
  /// Set to true when RevenueCat is properly configured
  static const bool enablePremiumFeatures = false;  // Temporary disabled for development

  // ==================== API Configuration ====================
  
  /// Supabase project URL (should be set via environment variables in production)
  static String get supabaseUrl {
    // In production, use environment variable
    // In development, use test/dev instance
    return const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://your-project.supabase.co',  // Replace with actual URL
    );
  }
  
  /// Supabase anon key (should be set via environment variables in production)
  static String get supabaseAnonKey {
    return const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'your-anon-key-here',  // Replace with actual key
    );
  }
  
  /// Gemini AI API key (should be set via environment variables in production)
  static String get geminiApiKey {
    return const String.fromEnvironment(
      'GEMINI_API_KEY',
      defaultValue: 'your-gemini-key-here',  // Replace with actual key
    );
  }

  /// Gemini model name (optional override)
  static String get geminiModel {
    return const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-2.5-flash',
    );
  }

  /// RevenueCat API key for Android
  static String get revenueCatAndroidApiKey {
    return const String.fromEnvironment(
      'REVENUECAT_ANDROID_API_KEY',
      defaultValue: 'your-revenuecat-android-key',
    );
  }

  /// RevenueCat API key for iOS
  static String get revenueCatIosApiKey {
    return const String.fromEnvironment(
      'REVENUECAT_IOS_API_KEY',
      defaultValue: 'your-revenuecat-ios-key',
    );
  }

  /// RevenueCat entitlement identifier for Premium
  static const String revenueCatEntitlementId = 'premium';

  // ==================== Premium Feature Limits ====================

  /// Free tier limits for premium features
  static const int freeAIEstimationLimit = 3;
  static const int freeFoodLoggingLimit = 10;
  static const int freeWaterTrackingLimit = 8; // glasses per day
  static const bool freeAdvancedAnalytics = false;
  static const bool freeDataExport = false;
  static const bool freeCustomMealPlans = false;
  static const bool freeAdFreeExperience = false;

  // ==================== Premium Features Configuration ====================

  /// Show premium upgrade prompts
  static const bool showPremiumUpgradePrompts = true;

  /// Premium subscription plans
  static const List<String> premiumPlans = ['monthly', 'yearly'];

  /// Premium features list
  static const List<String> premiumFeaturesList = [
    'Unlimited AI Food Estimation',
    'Advanced Nutrition Analytics',
    'Custom Meal Plans',
    'Data Export (PDF/CSV)',
    'Priority Support',
    'Ad-Free Experience',
    'Unlimited Food Logging',
    'Advanced Insights & Recommendations',
  ];

  // ==================== App Configuration ====================
  
  /// Default locale for the app
  static const String defaultLocale = 'id';  // Indonesian
  
  /// Supported locales
  static const List<String> supportedLocales = ['id', 'en'];
  
  /// App name
  static const String appName = 'PlateMate';
  
  /// App tagline
  static const String appTagline = 'Track Your Nutrition Journey';
  
  /// Maximum image upload size in bytes (5 MB)
  static const int maxImageUploadSize = 5 * 1024 * 1024;
  
  /// API timeout duration in seconds
  static const int apiTimeoutSeconds = 30;
  
  /// Cache duration for nutrition data (1 hour)
  static const Duration nutritionCacheDuration = Duration(hours: 1);
  
  /// Cache duration for user profile (30 minutes)
  static const Duration profileCacheDuration = Duration(minutes: 30);
  
  /// Maximum offline cache size in MB
  static const int maxOfflineCacheSizeMB = 50;

  // ==================== Development Tools ====================
  
  /// Show performance overlay in debug mode
  static bool get showPerformanceOverlay => false;
  
  /// Show debug banner
  static bool get showDebugBanner => isDebugMode;
  
  /// Log all navigation events
  static bool get logNavigation => isDebugMode;

  // ==================== Helper Methods ====================
  
  /// Get environment name as string
  static String getEnvironmentName() {
    switch (environment) {
      case AppEnvironment.development:
        return 'Development';
      case AppEnvironment.staging:
        return 'Staging';
      case AppEnvironment.production:
        return 'Production';
    }
  }
  
  /// Print app configuration (useful for debugging)
  static void printConfig() {
    if (!isDebugMode) return;
    
    debugPrint('=== PlateMate Configuration ===');
    debugPrint('Version: $fullVersion');
    debugPrint('Environment: ${getEnvironmentName()}');
    debugPrint('Build Mode: ${isReleaseMode ? "Release" : isProfileMode ? "Profile" : "Debug"}');
    debugPrint('AI Estimation: ${enableAIEstimation ? "Enabled" : "Disabled"}');
    debugPrint('Offline Mode: ${enableOfflineMode ? "Enabled" : "Disabled"}');
    debugPrint('Water Tracking: ${enableWaterTracking ? "Enabled" : "Disabled"}');
    debugPrint('Analytics: ${enableAnalytics ? "Enabled" : "Disabled"}');
    debugPrint('Detailed Logging: ${enableDetailedLogging ? "Enabled" : "Disabled"}');
    debugPrint('==============================');
  }
}

/// Application environment enum
enum AppEnvironment {
  /// Development environment (local development)
  development,
  
  /// Staging environment (testing before production)
  staging,
  
  /// Production environment (live app)
  production,
}
