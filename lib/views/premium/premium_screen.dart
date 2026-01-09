import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../providers/premium_provider.dart';
import '../../services/revenuecat_service.dart';
import '../../router/route_names.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  PremiumPlan _selectedPlan = PremiumPlan.yearly;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    // Watch mock premium status
    final isMockPremium = ref.watch(mockIsPremiumProvider);
    final mockPremiumState = ref.watch(mockPremiumControllerProvider);

    // Listen to premium state changes (for real RevenueCat integration)
    if (!isMockPremium) {
      ref.listen(premiumControllerProvider, (previous, next) {
        final error = next.error;
        if (error != null && error != previous?.error) {
          _showSnackBar(error, isError: true);
          ref.read(premiumControllerProvider.notifier).clearError();
        }

        final successMessage = next.successMessage;
        if (successMessage != null && successMessage != previous?.successMessage) {
          _showSnackBar(successMessage);
          ref.read(premiumControllerProvider.notifier).clearSuccessMessage();
        }
      });
    }

    final premiumState = ref.watch(premiumControllerProvider);
    final isPremium = isMockPremium || premiumState.isPremium;
    final isLoading = premiumState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(_l10n.premiumTitle),
            const SizedBox(width: 8),
            if (isPremium)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified,
                      size: 12,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Aktif',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      body: ListView(
        padding: AppDimensions.screenPadding,
        children: [
          _buildHero(isPremium, isMockPremium, mockPremiumState),
          const SizedBox(height: AppDimensions.spacingLg),
          _buildSectionHeader(_l10n.premiumSectionBenefits),
          const SizedBox(height: AppDimensions.spacingSm),
          ..._buildBenefits(isPremium),
          const SizedBox(height: AppDimensions.spacingLg),
          _buildSectionHeader(_l10n.premiumSectionPricing),
          const SizedBox(height: AppDimensions.spacingSm),
          if (!isPremium) _buildPricingCard(isPremium, isLoading),
          if (isPremium) _buildActiveSubscriptionCard(),
          const SizedBox(height: AppDimensions.spacingLg),
          Text(
            _l10n.premiumCancelAnytime,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodySm,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          _buildSectionHeader(_l10n.premiumSectionFaq),
          const SizedBox(height: AppDimensions.spacingSm),
          _buildFaq(),
          const SizedBox(height: AppDimensions.spacingXl),
        ],
      ),
    );
  }

  Widget _buildHero(bool isPremium, bool isMockPremium, MockPremiumState mockPremiumState) {
    // Use mock data if mock is active, otherwise use real premium status
    final activatedAt = isMockPremium ? mockPremiumState.activatedAt : null;
    final expiryDate = isMockPremium ? mockPremiumState.expiryDate : null;
    final plan = isMockPremium ? mockPremiumState.plan : null;

    // Format expiry date
    String formattedExpiry = '';
    if (expiryDate != null) {
      try {
        final expiry = DateTime.parse(expiryDate!);
        formattedExpiry = DateFormat('dd MMM yyyy', 'id_ID').format(expiry);
      } catch (e) {
        formattedExpiry = expiryDate!;
      }
    }

    return Container(
      padding: AppDimensions.cardPaddingInsets,
      decoration: BoxDecoration(
        borderRadius: AppDimensions.borderRadiusLg,
        gradient: LinearGradient(
          colors: isPremium
              ? [AppColors.success, AppColors.secondary]
              : [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPremium ? Icons.verified : Icons.star,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPremium ? _l10n.premiumTitle : _l10n.premiumHeroTitle,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontH6,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textWhite,
                      ),
                    ),
                    if (isPremium && activatedAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Aktif sejak ${DateFormat('dd MMM yyyy', 'id_ID').format(activatedAt!)}',
                        style: const TextStyle(
                          fontSize: AppDimensions.fontCaption,
                          color: Color.fromRGBO(255, 255, 255, 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          if (isPremium) ...[
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withValues(alpha: 0.2),
                borderRadius: AppDimensions.borderRadiusMd,
                border: Border.all(color: AppColors.textWhite.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        color: AppColors.textWhite,
                        size: AppDimensions.iconSm,
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Text(
                        plan == PremiumPlan.monthly ? 'Paket Bulanan' : 'Paket Tahunan',
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Row(
                    children: [
                      Icon(
                        Icons.event,
                        color: AppColors.textWhite,
                        size: AppDimensions.iconSm,
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Text(
                        'Berlaku sampai $formattedExpiry',
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodySm,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
          ],
          if (!isPremium)
            Text(
              _l10n.premiumHeroSubtitle,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                color: AppColors.textWhite,
              ),
            ),
          const SizedBox(height: AppDimensions.spacingSm),
          if (!isPremium)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingSm,
              ),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withValues(alpha: 0.25),
                borderRadius: AppDimensions.borderRadiusMd,
              ),
              child: Text(
                'Mulai 14 Hari Gratis',
                style: const TextStyle(
                  fontSize: AppDimensions.fontCaption,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite,
                ),
              ),
            ),
          if (isPremium)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingSm,
              ),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withValues(alpha: 0.25),
                borderRadius: AppDimensions.borderRadiusMd,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.textWhite,
                    size: AppDimensions.iconSm,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Text(
                    'Langganan Aktif',
                    style: const TextStyle(
                      fontSize: AppDimensions.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textWhite,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: AppDimensions.fontBodyLg,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  List<Widget> _buildBenefits(bool isPremium) {
    final benefits = [
      _PremiumBenefit(
        icon: Icons.insights,
        title: _l10n.premiumBenefitAnalyticsTitle,
        description: _l10n.premiumBenefitAnalyticsDesc,
      ),
      _PremiumBenefit(
        icon: Icons.auto_awesome,
        title: _l10n.premiumBenefitAiTitle,
        description: _l10n.premiumBenefitAiDesc,
      ),
      _PremiumBenefit(
        icon: Icons.camera_alt,
        title: _l10n.premiumBenefitPhotoTitle,
        description: _l10n.premiumBenefitPhotoDesc,
      ),
      _PremiumBenefit(
        icon: Icons.restaurant_menu,
        title: _l10n.premiumBenefitMealPlanTitle,
        description: _l10n.premiumBenefitMealPlanDesc,
      ),
      _PremiumBenefit(
        icon: Icons.notifications_active,
        title: _l10n.premiumBenefitReminderTitle,
        description: _l10n.premiumBenefitReminderDesc,
      ),
      _PremiumBenefit(
        icon: Icons.show_chart,
        title: _l10n.premiumBenefitProgressTitle,
        description: _l10n.premiumBenefitProgressDesc,
      ),
    ];

    return benefits
        .map(
          (benefit) => Card(
            margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(AppDimensions.spacingSm),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: AppDimensions.borderRadiusMd,
                ),
                child: Icon(
                  benefit.icon,
                  color: AppColors.primary,
                ),
              ),
              title: Text(
                benefit.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                benefit.description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: isPremium
                  ? Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: AppColors.success,
                        size: 20,
                      ),
                    )
                  : null,
            ),
          ),
        )
        .toList();
  }

  Widget _buildPricingCard(bool isPremium, bool isLoading) {
    final priceText = _selectedPlan == PremiumPlan.monthly
        ? _l10n.premiumPriceMonthly
        : _l10n.premiumPriceYearly;
    final originalYearlyPrice = _l10n.premiumPriceYearlyOriginal;
    final planLabel = _selectedPlan == PremiumPlan.monthly
        ? _l10n.premiumPlanMonthly
        : _l10n.premiumPlanYearly;

    return Card(
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<PremiumPlan>(
              segments: [
                ButtonSegment(
                  value: PremiumPlan.monthly,
                  label: Text(_l10n.premiumPlanMonthly),
                ),
                ButtonSegment(
                  value: PremiumPlan.yearly,
                  label: Text(_l10n.premiumPlanYearly),
                ),
              ],
              selected: {_selectedPlan},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isEmpty) return;
                setState(() => _selectedPlan = selection.first);
              },
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      priceText,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontH4,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Text(
                      planLabel,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodySm,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (_selectedPlan == PremiumPlan.yearly) ...[
                  const SizedBox(height: AppDimensions.spacingXs),
                  Wrap(
                    spacing: AppDimensions.spacingSm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        originalYearlyPrice,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodySm,
                          color: AppColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spacingSm,
                          vertical: AppDimensions.spacingXs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryLight,
                          borderRadius: AppDimensions.borderRadiusMd,
                        ),
                        child: Text(
                          _l10n.premiumYearlySavings,
                          style: const TextStyle(
                            fontSize: AppDimensions.fontCaption,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            SizedBox(
              width: double.infinity,
              child: isPremium
                  ? OutlinedButton(
                      onPressed: isLoading ? null : _showNotAvailable,
                      child: Text(_l10n.premiumManage),
                    )
                  : ElevatedButton(
                      onPressed: isLoading ? null : _handlePurchase,
                      child: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textWhite,
                              ),
                            )
                          : Text(_l10n.premiumCtaStart),
                    ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Center(
              child: TextButton(
                onPressed: isLoading ? null : _handleRestore,
                child: Text(_l10n.premiumRestore),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaq() {
    return Column(
      children: [
        ExpansionTile(
          title: Text(_l10n.premiumFaqCancelTitle),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          children: [
            Text(
              _l10n.premiumFaqCancelDesc,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        ExpansionTile(
          title: Text(_l10n.premiumFaqFreeTitle),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          children: [
            Text(
              _l10n.premiumFaqFreeDesc,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        ExpansionTile(
          title: Text(_l10n.premiumFaqDiffTitle),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: AppDimensions.spacingSm,
          ),
          children: [
            Text(
              _l10n.premiumFaqDiffDesc,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  void _showNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_l10n.premiumNotAvailable),
      ),
    );
  }

  Future<void> _handlePurchase() async {
    // Show mock checkout dialog
    await _showCheckoutDialog();
  }

  Future<void> _handleRestore() async {
    // Mock restore flow - TODO: Integrate with RevenueCat when ready
    _showSnackBar('Mock: Tidak ada langganan yang ditemukan', isError: true);
  }

  Widget _buildActiveSubscriptionCard() {
    final mockPremiumState = ref.watch(mockPremiumControllerProvider);
    final plan = mockPremiumState.plan;
    final expiryDate = mockPremiumState.expiryDate;

    // Format expiry date
    String formattedExpiry = '';
    if (expiryDate != null) {
      try {
        final expiry = DateTime.parse(expiryDate!);
        formattedExpiry = DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(expiry);
      } catch (e) {
        formattedExpiry = expiryDate!;
      }
    }

    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success icon and title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.success,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Langganan Aktif',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan == PremiumPlan.monthly ? 'Paket Bulanan' : 'Paket Tahunan',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Subscription details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    Icons.workspace_premium,
                    'Paket',
                    plan == PremiumPlan.monthly ? 'Bulanan' : 'Tahunan',
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.event,
                    'Berlaku sampai',
                    formattedExpiry,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.receipt_long,
                    'Status Pembayaran',
                    'Berhasil',
                    isHighlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Navigate to subscription management
                      _showSnackBar('Fitur manajemen langganan segera hadir!', isError: false);
                    },
                    icon: const Icon(Icons.settings, size: 16),
                    label: const Text('Kelola'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Deactivate mock premium (for testing)
                      ref.read(mockPremiumControllerProvider.notifier).deactivatePremium();
                      _showSnackBar('Langganan berhasil dibatalkan', isError: false);
                    },
                    icon: const Icon(Icons.cancel, size: 16),
                    label: const Text('Batalkan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool isHighlight = false}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isHighlight ? AppColors.success : AppColors.textSecondary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isHighlight ? FontWeight.w600 : FontWeight.w500,
                  color: isHighlight ? AppColors.success : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showCheckoutDialog() async {
    final priceText = _selectedPlan == PremiumPlan.monthly
        ? _l10n.premiumPriceMonthly
        : _l10n.premiumPriceYearly;
    final planLabel = _selectedPlan == PremiumPlan.monthly
        ? _l10n.premiumPlanMonthly
        : _l10n.premiumPlanYearly;

    bool isLoading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(_l10n.premiumTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _l10n.premiumHeroSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Paket:',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(planLabel),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Harga:',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      priceText,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading
                    ? null
                    : () {
                        Navigator.of(dialogContext).pop();
                      },
                child: Text(_l10n.btnCancel),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() {
                          isLoading = true;
                        });

                        // Simulate payment processing
                        await Future.delayed(const Duration(seconds: 2));

                        if (!context.mounted) return;

                        Navigator.of(dialogContext).pop();

                        // Activate mock premium
                        ref.read(mockPremiumControllerProvider.notifier).activatePremium(_selectedPlan);

                        // Show success message
                        _showSnackBar(
                          'Berhasil berlangganan Premium!',
                          isError: false,
                        );

                        // Navigate to home using widget context
                        if (this.context.mounted) {
                          this.context.go(RouteNames.home);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(isLoading ? 'Memproses...' : 'Bayar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.textPrimary,
      ),
    );
  }
}

class _PremiumBenefit {
  final IconData icon;
  final String title;
  final String description;

  const _PremiumBenefit({
    required this.icon,
    required this.title,
    required this.description,
  });
}
