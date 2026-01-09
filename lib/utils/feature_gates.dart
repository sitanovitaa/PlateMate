import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/revenuecat_service.dart';
import '../constants/app_config.dart';
import '../providers/premium_provider.dart';

/// Utility class for managing feature gates and premium access
class FeatureGates {
  /// Check if premium features are enabled globally
  static bool get premiumFeaturesEnabled => AppConfig.enablePremiumFeatures;

  /// Check if user has premium access (real or mock)
  static bool isPremiumFeatureEnabled(
    CustomerInfo? customerInfo,
    WidgetRef? ref,
  ) {
    // If premium features are disabled, allow all
    if (!premiumFeaturesEnabled) return true;

    // If mock premium is enabled (for development), check mock status
    if (ref != null) {
      final isMockPremium = ref.read(mockIsPremiumProvider);
      if (isMockPremium) return true;
    }

    // Otherwise, check real premium status
    if (customerInfo == null) return false;
    return RevenueCatService.instance.hasPremium(customerInfo);
  }

  /// Check if user can use AI estimation
  static bool canUseAIEstimation(
    CustomerInfo? customerInfo,
    int dailyUsage, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true; // Allow all if premium disabled
    if (isPremiumFeatureEnabled(customerInfo, ref)) return true;
    return dailyUsage < AppConfig.freeAIEstimationLimit;
  }

  /// Check if user can add more food items
  static bool canAddFoodItem(
    CustomerInfo? customerInfo,
    int dailyCount, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    if (isPremiumFeatureEnabled(customerInfo, ref)) return true;
    return dailyCount < AppConfig.freeFoodLoggingLimit;
  }

  /// Check if user can track more water intake
  static bool canAddWaterIntake(
    CustomerInfo? customerInfo,
    int dailyGlasses, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    if (isPremiumFeatureEnabled(customerInfo, ref)) return true;
    return dailyGlasses < AppConfig.freeWaterTrackingLimit;
  }

  /// Check if user can access advanced analytics
  static bool canAccessAdvancedAnalytics(
    CustomerInfo? customerInfo, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    return isPremiumFeatureEnabled(customerInfo, ref);
  }

  /// Check if user can export data
  static bool canExportData(
    CustomerInfo? customerInfo, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    return isPremiumFeatureEnabled(customerInfo, ref);
  }

  /// Check if user can create custom meal plans
  static bool canCreateCustomMealPlans(
    CustomerInfo? customerInfo, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    return isPremiumFeatureEnabled(customerInfo, ref);
  }

  /// Check if user has ad-free experience
  static bool hasAdFreeExperience(
    CustomerInfo? customerInfo, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return true;
    return isPremiumFeatureEnabled(customerInfo, ref);
  }

  /// Get remaining AI estimation count for free users
  static int getRemainingAIEstimations(
    CustomerInfo? customerInfo,
    int dailyUsage, {
    WidgetRef? ref,
  }) {
    if (isPremiumFeatureEnabled(customerInfo, ref)) return -1; // Unlimited
    return (AppConfig.freeAIEstimationLimit - dailyUsage).clamp(0, AppConfig.freeAIEstimationLimit);
  }

  /// Get remaining food logging count for free users
  static int getRemainingFoodLogs(
    CustomerInfo? customerInfo,
    int dailyCount, {
    WidgetRef? ref,
  }) {
    if (isPremiumFeatureEnabled(customerInfo, ref)) return -1; // Unlimited
    return (AppConfig.freeFoodLoggingLimit - dailyCount).clamp(0, AppConfig.freeFoodLoggingLimit);
  }

  /// Get remaining water tracking count for free users
  static int getRemainingWaterIntake(
    CustomerInfo? customerInfo,
    int dailyGlasses, {
    WidgetRef? ref,
  }) {
    if (isPremiumFeatureEnabled(customerInfo, ref)) return -1; // Unlimited
    return (AppConfig.freeWaterTrackingLimit - dailyGlasses).clamp(0, AppConfig.freeWaterTrackingLimit);
  }

  /// Get feature limit message for display
  static String getFeatureLimitMessage(String feature) {
    switch (feature) {
      case 'ai_estimation':
        return 'Anda telah mencapai batas gratis ${AppConfig.freeAIEstimationLimit} estimasi AI per hari. Upgrade ke Premium untuk penggunaan tidak terbatas.';
      case 'food_logging':
        return 'Anda telah mencapai batas gratis ${AppConfig.freeFoodLoggingLimit} item makanan per hari. Upgrade ke Premium untuk logging tidak terbatas.';
      case 'water_tracking':
        return 'Anda telah mencapai batas gratis ${AppConfig.freeWaterTrackingLimit} gelas air per hari. Upgrade ke Premium untuk tracking tidak terbatas.';
      case 'advanced_analytics':
        return 'Analitik lanjutan hanya tersedia untuk pengguna Premium.';
      case 'data_export':
        return 'Export data hanya tersedia untuk pengguna Premium.';
      case 'custom_meal_plans':
        return 'Meal plan kustom hanya tersedia untuk pengguna Premium.';
      case 'ad_free':
        return 'Nikmati pengalaman tanpa iklan dengan berlangganan Premium.';
      default:
        return 'Fitur ini hanya tersedia untuk pengguna Premium.';
    }
  }

  /// Get feature upgrade message
  static String getFeatureUpgradeMessage(String feature) {
    switch (feature) {
      case 'ai_estimation':
        return 'Upgrade ke Premium untuk estimasi AI tidak terbatas';
      case 'food_logging':
        return 'Upgrade ke Premium untuk logging makanan tidak terbatas';
      case 'water_tracking':
        return 'Upgrade ke Premium untuk tracking air tidak terbatas';
      case 'advanced_analytics':
        return 'Upgrade ke Premium untuk akses analitik lanjutan';
      case 'data_export':
        return 'Upgrade ke Premium untuk export data';
      case 'custom_meal_plans':
        return 'Upgrade ke Premium untuk meal plan kustom';
      case 'ad_free':
        return 'Upgrade ke Premium untuk pengalaman tanpa iklan';
      default:
        return 'Upgrade ke Premium untuk mengakses fitur ini';
    }
  }

  /// Check if should show premium upgrade prompt
  static bool shouldShowUpgradePrompt(
    CustomerInfo? customerInfo,
    String feature, {
    WidgetRef? ref,
  }) {
    if (!premiumFeaturesEnabled) return false;
    if (!AppConfig.showPremiumUpgradePrompts) return false;
    return !isPremiumFeatureEnabled(customerInfo, ref);
  }

  /// Get usage progress for free tier features
  static double getUsageProgress(String feature, int currentUsage) {
    int limit;
    switch (feature) {
      case 'ai_estimation':
        limit = AppConfig.freeAIEstimationLimit;
        break;
      case 'food_logging':
        limit = AppConfig.freeFoodLoggingLimit;
        break;
      case 'water_tracking':
        limit = AppConfig.freeWaterTrackingLimit;
        break;
      default:
        return 0.0;
    }
    return (currentUsage / limit).clamp(0.0, 1.0);
  }

  /// Check if user is approaching limit (80% or more)
  static bool isApproachingLimit(String feature, int currentUsage) {
    return getUsageProgress(feature, currentUsage) >= 0.8;
  }

  /// Get all premium features list
  static List<String> get premiumFeatures => AppConfig.premiumFeaturesList;

  /// Check if a specific feature is in premium features list
  static bool isPremiumFeature(String feature) {
    return AppConfig.premiumFeaturesList.contains(feature);
  }
}

/// Exception thrown when premium feature is required
class PremiumRequiredException implements Exception {
  final String feature;
  final String message;

  PremiumRequiredException(this.feature, [String? message]) 
    : message = message ?? FeatureGates.getFeatureLimitMessage(feature);

  @override
  String toString() => 'PremiumRequiredException: $message';
}

/// Exception thrown when feature limit is reached
class FeatureLimitException implements Exception {
  final String feature;
  final int currentUsage;
  final int limit;
  final String message;

  FeatureLimitException(this.feature, this.currentUsage, this.limit, [String? message])
    : message = message ?? FeatureGates.getFeatureLimitMessage(feature);

  @override
  String toString() => 'FeatureLimitException: $message (Used: $currentUsage/$limit)';
}