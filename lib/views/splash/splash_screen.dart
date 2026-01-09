import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../providers/providers.dart';
import '../../router/route_names.dart';

/// Splash screen displayed on app launch
/// 
/// Checks authentication status and navigates accordingly:
/// - If authenticated with profile -> home
/// - If authenticated without profile -> onboarding
/// - If not authenticated -> login
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for initial auth state
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final user = ref.read(currentUserProvider);

    if (user == null) {
      // Not authenticated, go to login
      context.go(RouteNames.login);
      return;
    }

    // Check if user has profile
    try {
      final profileController = ref.read(userProfileControllerProvider.notifier);
      final hasProfile = await profileController.hasProfile(user.id);

      if (!mounted) return;

      if (hasProfile) {
        // Has profile, go to home
        context.go(RouteNames.home);
      } else {
        // No profile, go to onboarding
        context.go(RouteNames.onboarding);
      }
    } catch (e) {
      if (!mounted) return;
      // Error checking profile, default to login
      context.go(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/splash/splash_icon.png',
                width: 120,
                height: 120,
              ),
              const SizedBox(height: 24),
              Text(
                _l10n.appName,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _l10n.appTagline,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textWhite.withOpacity(0.9),
                    ),
              ),
              const SizedBox(height: 32),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
