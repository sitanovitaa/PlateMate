import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../services/revenuecat_service.dart';
import '../constants/app_config.dart';
import '../constants/app_colors.dart';

/// Premium state management class
class PremiumState {
  final bool isLoading;
  final bool isPremium;
  final CustomerInfo? customerInfo;
  final String? error;
  final String? successMessage;
  final Map<String, dynamic>? offerings;

  PremiumState({
    this.isLoading = false,
    this.isPremium = false,
    this.customerInfo,
    this.error,
    this.successMessage,
    this.offerings,
  });

  PremiumState copyWith({
    bool? isLoading,
    bool? isPremium,
    CustomerInfo? customerInfo,
    String? error,
    String? successMessage,
    Map<String, dynamic>? offerings,
  }) {
    return PremiumState(
      isLoading: isLoading ?? this.isLoading,
      isPremium: isPremium ?? this.isPremium,
      customerInfo: customerInfo ?? this.customerInfo,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
      offerings: offerings ?? this.offerings,
    );
  }
}

/// Premium controller for managing subscription state and operations
class PremiumController extends StateNotifier<PremiumState> {
  PremiumController() : super(PremiumState()) {
    // Listener will be added when initialize() is called
  }

  void _initializeListener() {
    if (!AppConfig.enablePremiumFeatures) return;

    // Listen to customer info updates
    RevenueCatService.instance.addCustomerInfoListener((customerInfo) {
      final isPremium = RevenueCatService.instance.hasPremium(customerInfo);
      state = state.copyWith(
        isPremium: isPremium,
        customerInfo: customerInfo,
        error: null,
      );
    });
  }

  /// Initialize premium state and load offerings
  Future<void> initialize() async {
    if (!AppConfig.enablePremiumFeatures) return;

    // Set up listener first
    _initializeListener();

    state = state.copyWith(isLoading: true, error: null);

    try {
      final customerInfo = await RevenueCatService.instance.getCustomerInfo();
      final offerings = await _getOfferings();

      if (customerInfo != null) {
        final isPremium = RevenueCatService.instance.hasPremium(customerInfo);
        state = state.copyWith(
          isLoading: false,
          isPremium: isPremium,
          customerInfo: customerInfo,
          offerings: offerings,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Gagal memuat informasi premium',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Terjadi kesalahan: ${e.toString()}',
      );
    }
  }

  /// Purchase premium subscription
  Future<void> purchasePremium(PremiumPlan plan) async {
    if (!AppConfig.enablePremiumFeatures) {
      state = state.copyWith(error: 'Fitur premium tidak diaktifkan');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final customerInfo = await RevenueCatService.instance.purchasePlan(plan);
      final isPremium = RevenueCatService.instance.hasPremium(customerInfo);

      state = state.copyWith(
        isLoading: false,
        isPremium: isPremium,
        customerInfo: customerInfo,
        successMessage: 'Berlangganan Premium berhasil!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Pembelian gagal: ${e.toString()}',
      );
    }
  }

  /// Restore previous purchases
  Future<void> restorePurchases() async {
    if (!AppConfig.enablePremiumFeatures) {
      state = state.copyWith(error: 'Fitur premium tidak diaktifkan');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final customerInfo = await RevenueCatService.instance.restorePurchases();
      final isPremium = RevenueCatService.instance.hasPremium(customerInfo);

      state = state.copyWith(
        isLoading: false,
        isPremium: isPremium,
        customerInfo: customerInfo,
        successMessage: isPremium
          ? 'Berlangganan Premium berhasil dipulihkan!'
          : 'Tidak ada berlangganan aktif yang ditemukan',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Pemulihan gagal: ${e.toString()}',
      );
    }
  }

  /// Get available offerings from RevenueCat
  Future<Map<String, dynamic>?> _getOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      if (offerings.current == null) return null;

      return {
        'current': offerings.current?.identifier,
        'monthly': offerings.current?.monthly?.identifier,
        'yearly': offerings.current?.annual?.identifier,
        'monthlyPrice': offerings.current?.monthly?.storeProduct.priceString,
        'yearlyPrice': offerings.current?.annual?.storeProduct.priceString,
        'monthlyProductIdentifier': offerings.current?.monthly?.storeProduct.identifier,
        'yearlyProductIdentifier': offerings.current?.annual?.storeProduct.identifier,
      };
    } catch (e) {
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear success message
  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }

  /// Clear all messages
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }

  /// Refresh premium status
  Future<void> refresh() async {
    await initialize();
  }
}

// ==================== Providers ====================

/// Premium controller provider
final premiumControllerProvider = StateNotifierProvider<PremiumController, PremiumState>((ref) {
  final controller = PremiumController();

  // Initialize the controller asynchronously
  Future.microtask(() {
    controller.initialize();
  });

  return controller;
});

/// Premium status provider (boolean)
final isPremiumProvider = Provider<bool>((ref) {
  if (!AppConfig.enablePremiumFeatures) return false;
  return ref.watch(premiumControllerProvider).isPremium;
});

/// Customer info provider
final customerInfoProvider = Provider<CustomerInfo?>((ref) {
  if (!AppConfig.enablePremiumFeatures) return null;
  return ref.watch(premiumControllerProvider).customerInfo;
});

/// Offerings provider
final offeringsProvider = Provider<Map<String, dynamic>?>((ref) {
  if (!AppConfig.enablePremiumFeatures) return null;
  return ref.watch(premiumControllerProvider).offerings;
});

/// Premium loading state provider
final premiumLoadingProvider = Provider<bool>((ref) {
  return ref.watch(premiumControllerProvider).isLoading;
});

/// Premium error provider
final premiumErrorProvider = Provider<String?>((ref) {
  return ref.watch(premiumControllerProvider).error;
});

/// Premium success message provider
final premiumSuccessProvider = Provider<String?>((ref) {
  return ref.watch(premiumControllerProvider).successMessage;
});

// ==================== Mock Premium Status (For Development) ====================

/// Mock premium status provider for development
/// This provider stores the mock premium status when RevenueCat is disabled
class MockPremiumState {
  final bool isPremium;
  final DateTime? activatedAt;
  final PremiumPlan? plan;
  final String? expiryDate;

  const MockPremiumState({
    this.isPremium = false,
    this.activatedAt,
    this.plan,
    this.expiryDate,
  });

  MockPremiumState copyWith({
    bool? isPremium,
    DateTime? activatedAt,
    PremiumPlan? plan,
    String? expiryDate,
  }) {
    return MockPremiumState(
      isPremium: isPremium ?? this.isPremium,
      activatedAt: activatedAt ?? this.activatedAt,
      plan: plan ?? this.plan,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}

/// Mock premium controller for development
class MockPremiumController extends StateNotifier<MockPremiumState> {
  MockPremiumController() : super(const MockPremiumState());

  /// Activate premium subscription (mock)
  void activatePremium(PremiumPlan plan) {
    final now = DateTime.now();
    String expiryDate;

    // Calculate expiry date based on plan
    if (plan == PremiumPlan.monthly) {
      expiryDate = now.add(const Duration(days: 30)).toIso8601String();
    } else {
      expiryDate = now.add(const Duration(days: 365)).toIso8601String();
    }

    state = state.copyWith(
      isPremium: true,
      activatedAt: now,
      plan: plan,
      expiryDate: expiryDate,
    );
  }

  /// Deactivate premium subscription (mock)
  void deactivatePremium() {
    state = const MockPremiumState();
  }

  /// Check if subscription is active
  bool isActive() {
    return state.isPremium;
  }

  /// Get plan label
  String getPlanLabel(AppLocalizations l10n) {
    if (!state.isPremium || state.plan == null) return 'Gratis';
    return state.plan == PremiumPlan.monthly
        ? l10n.premiumPlanMonthly
        : l10n.premiumPlanYearly;
  }
}

/// Mock premium controller provider
final mockPremiumControllerProvider =
    StateNotifierProvider<MockPremiumController, MockPremiumState>((ref) {
  return MockPremiumController();
});

/// Mock premium status provider
final mockIsPremiumProvider = Provider<bool>((ref) {
  return ref.watch(mockPremiumControllerProvider).isPremium;
});

/// Mock premium plan provider
final mockPremiumPlanProvider = Provider<PremiumPlan?>((ref) {
  return ref.watch(mockPremiumControllerProvider).plan;
});

/// Mock premium activated date provider
final mockPremiumActivatedAtProvider = Provider<DateTime?>((ref) {
  return ref.watch(mockPremiumControllerProvider).activatedAt;
});

// ==================== Premium Feature Gates Helper ====================

/// Helper provider to check if premium features are enabled (real or mock)
/// This provider combines real RevenueCat status with mock status
final isPremiumEnabledProvider = Provider<bool>((ref) {
  // If premium features are disabled, return false
  if (!AppConfig.enablePremiumFeatures) return false;

  // Check mock premium status
  final isMockPremium = ref.watch(mockIsPremiumProvider);
  if (isMockPremium) return true;

  // Check real premium status (when RevenueCat is enabled)
  // Note: This requires CustomerInfo which should be passed separately
  // For now, return false (real premium not active without RevenueCat)
  return false;
});

/// Premium feature gating helper for views
/// Use this provider to easily check premium status in widgets
class PremiumFeatureGate extends ConsumerWidget {
  final Widget child;
  final Widget? fallback;
  final VoidCallback? onUpgradeRequired;
  final String? featureName;

  const PremiumFeatureGate({
    super.key,
    required this.child,
    this.fallback,
    this.onUpgradeRequired,
    this.featureName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumEnabledProvider);

    if (isPremium) {
      return child;
    }

    // Show upgrade prompt or fallback
    if (fallback != null) {
      return fallback!;
    }

    // Default: show upgrade prompt
    return _buildUpgradePrompt(context);
  }

  Widget _buildUpgradePrompt(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.lock,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Fitur Premium',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              featureName != null
                  ? '$featureName hanya tersedia untuk pengguna Premium.'
                  : 'Fitur ini hanya tersedia untuk pengguna Premium.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to premium screen
                // Note: This would need context, so we use onUpgradeRequired callback
                onUpgradeRequired?.call();
              },
              icon: const Icon(Icons.workspace_premium),
              label: const Text('Upgrade ke Premium'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}