import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../constants/app_config.dart';

/// Service wrapper for RevenueCat purchases.
class RevenueCatService {
  RevenueCatService._();

  static final RevenueCatService instance = RevenueCatService._();

  bool _configured = false;
  bool _listenerAttached = false;

  bool get isConfigured => _configured;

  Future<void> initialize({String? appUserId}) async {
    if (_configured || kIsWeb) return;

    final apiKey = _getApiKey();
    if (apiKey.isEmpty || apiKey.startsWith('your-')) {
      return;
    }

    if (AppConfig.isDevelopment || AppConfig.isDebugMode) {
      await Purchases.setLogLevel(LogLevel.debug);
    }

    final configuration = PurchasesConfiguration(apiKey);
    if (appUserId != null && appUserId.isNotEmpty) {
      configuration.appUserID = appUserId;
    }

    await Purchases.configure(configuration);
    _configured = true;
  }

  Future<CustomerInfo?> getCustomerInfo() async {
    if (kIsWeb) return null;
    await initialize();
    if (!_configured) return null;
    return Purchases.getCustomerInfo();
  }

  bool hasPremium(CustomerInfo info) {
    return info.entitlements.active[AppConfig.revenueCatEntitlementId] != null;
  }

  Future<CustomerInfo?> logIn(String userId) async {
    if (kIsWeb) return null;
    await initialize(appUserId: userId);
    if (!_configured) return null;
    final result = await Purchases.logIn(userId);
    return result.customerInfo;
  }

  Future<void> logOut() async {
    if (kIsWeb || !_configured) return;
    await Purchases.logOut();
  }

  void addCustomerInfoListener(void Function(CustomerInfo info) listener) {
    if (kIsWeb || _listenerAttached) return;
    Purchases.addCustomerInfoUpdateListener(listener);
    _listenerAttached = true;
  }

  Future<CustomerInfo> purchasePlan(PremiumPlan plan) async {
    await initialize();
    if (!_configured) {
      throw Exception('RevenueCat is not configured.');
    }

    final offerings = await Purchases.getOfferings();
    final offering = offerings.current;
    if (offering == null) {
      throw Exception('No offerings available.');
    }

    final package = _pickPackage(offering, plan);
    if (package == null) {
      throw Exception('Package not found.');
    }

    final result = await Purchases.purchasePackage(package);
    return result.customerInfo;
  }

  Future<CustomerInfo> restorePurchases() async {
    await initialize();
    if (!_configured) {
      throw Exception('RevenueCat is not configured.');
    }
    return Purchases.restorePurchases();
  }

  String _getApiKey() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AppConfig.revenueCatAndroidApiKey;
      case TargetPlatform.iOS:
        return AppConfig.revenueCatIosApiKey;
      default:
        return '';
    }
  }

  Package? _pickPackage(Offering offering, PremiumPlan plan) {
    switch (plan) {
      case PremiumPlan.monthly:
        return offering.monthly;
      case PremiumPlan.yearly:
        return offering.annual;
    }
  }
}

enum PremiumPlan {
  monthly,
  yearly,
}
