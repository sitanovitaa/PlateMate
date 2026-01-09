import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';
import '../providers/connectivity_provider.dart';

/// Banner widget that displays at the top of screen when offline
/// 
/// Automatically shows when device loses internet connection
/// and hides when connection is restored.
/// 
/// Usage: Wrap your Scaffold with OfflineBanner.wrap()
class OfflineBanner extends ConsumerWidget {
  /// Child widget to display below the banner
  final Widget child;

  const OfflineBanner({
    super.key,
    required this.child,
  });

  /// Convenient wrapper method to wrap any widget with offline banner
  /// 
  /// Example:
  /// ```dart
  /// return OfflineBanner.wrap(
  ///   child: Scaffold(...),
  /// );
  /// ```
  static Widget wrap({required Widget child}) {
    return OfflineBanner(child: child);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Show banner when offline
        if (!isOnline)
          Material(
            color: AppColors.warning,
            elevation: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconMd,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: Text(
                      l10n.offlineNoConnection,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  // Connection type indicator (optional)
                  Consumer(
                    builder: (context, ref, child) {
                      final connectivity = ref.watch(currentConnectivityProvider);
                      if (connectivity != null && connectivity.isNotEmpty) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacingSm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textPrimary.withValues(alpha: 0.2),
                            borderRadius: AppDimensions.borderRadiusSm,
                          ),
                          child: Text(
                            _getConnectionText(connectivity, l10n),
                            style: const TextStyle(
                              fontSize: AppDimensions.fontBodySm,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        
        // Main content
        Expanded(child: child),
      ],
    );
  }

  /// Get human-readable connection type text
  String _getConnectionText(
    List<ConnectivityResult> connectivity,
    AppLocalizations l10n,
  ) {
    if (connectivity.contains(ConnectivityResult.wifi)) {
      return l10n.connectionWifi;
    } else if (connectivity.contains(ConnectivityResult.mobile)) {
      return l10n.connectionMobile;
    } else if (connectivity.contains(ConnectivityResult.ethernet)) {
      return l10n.connectionEthernet;
    } else {
      return l10n.offlineStatus;
    }
  }
}

/// Compact offline indicator for use in AppBar or other tight spaces
class CompactOfflineIndicator extends ConsumerWidget {
  const CompactOfflineIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final l10n = AppLocalizations.of(context)!;

    if (isOnline) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(right: AppDimensions.spacingSm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning,
        borderRadius: AppDimensions.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wifi_off,
            color: AppColors.textPrimary,
            size: AppDimensions.iconSm,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.offlineStatus,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodySm,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated offline banner with slide animation
class AnimatedOfflineBanner extends ConsumerStatefulWidget {
  final Widget child;

  const AnimatedOfflineBanner({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AnimatedOfflineBanner> createState() =>
      _AnimatedOfflineBannerState();
}

class _AnimatedOfflineBannerState extends ConsumerState<AnimatedOfflineBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final l10n = AppLocalizations.of(context)!;

    // Animate banner in/out
    if (!isOnline) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    return Column(
      children: [
        SlideTransition(
          position: _slideAnimation,
          child: Material(
            color: AppColors.warning,
            elevation: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingSm,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconMd,
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: Text(
                      l10n.offlineNoConnection,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyMd,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
