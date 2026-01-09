import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/food_model.dart';
import '../providers/providers.dart';
import '../views/splash/splash_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/onboarding/onboarding_screen.dart';
import '../views/main/main_scaffold.dart';
import '../views/premium/premium_screen.dart';
import '../views/food/add_food_screen.dart';
import '../views/food/food_detail_screen.dart';
import '../views/settings/settings_screen.dart';
import '../views/settings/document_screen.dart';
import 'route_names.dart';

/// Provider for GoRouter instance
/// 
/// Watches [authStateProvider] to handle authentication state changes
/// and redirect users appropriately based on their auth and profile status
final routerProvider = Provider<GoRouter>((ref) {
  final authStateStream = ref.watch(authStateProvider.stream);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authStateStream),
    redirect: (context, state) async {
      final location = state.matchedLocation;
      final authState = ref.read(authStateProvider);

      if (authState.isLoading || authState.hasError) {
        return null;
      }
      
      // Get current user from auth state
      final user = authState.value?.session?.user;
      final isAuthenticated = user != null;

      // Routes that don't require authentication
      final publicRoutes = [
        RouteNames.splash,
        RouteNames.login,
        RouteNames.register,
      ];

      // If on splash screen, let it handle the navigation
      if (location == RouteNames.splash) {
        return null;
      }

      // If not authenticated and trying to access protected route
      if (!isAuthenticated && !publicRoutes.contains(location)) {
        return RouteNames.login;
      }

      // If authenticated and on login/register, redirect to home
      if (isAuthenticated && 
          (location == RouteNames.login || location == RouteNames.register)) {
        return RouteNames.home;
      }

      // Check if user has profile when authenticated
      if (isAuthenticated && location != RouteNames.onboarding) {
        try {
          final profileController = ref.read(userProfileControllerProvider.notifier);
          final hasProfile = await profileController.hasProfile(user.id);
          
          // If no profile and not on onboarding, redirect to onboarding
          if (!hasProfile && location != RouteNames.onboarding) {
            return RouteNames.onboarding;
          }
        } catch (e) {
          // If error checking profile, continue to requested route
          debugPrint('Error checking profile: $e');
        }
      }

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.home,
        name: 'home',
        builder: (context, state) => const MainScaffold(),
      ),
      GoRoute(
        path: RouteNames.premium,
        name: 'premium',
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: RouteNames.addFood,
        name: 'add-food',
        builder: (context, state) => const AddFoodScreen(),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '${RouteNames.document}/:type',
        name: 'document',
        builder: (context, state) {
          final type = state.pathParameters['type'] ?? 'help';
          return DocumentScreen(type: type);
        },
      ),
      GoRoute(
        path: '${RouteNames.foodDetail}/:id',
        name: 'food-detail',
        builder: (context, state) {
          final food = state.extra as Food?;
          if (food == null) {
            // If no food object is passed, show error
            return const ErrorScreen(error: null);
          }
          return FoodDetailScreen(food: food);
        },
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

/// Helper class to convert Stream to Listenable for GoRouter
/// 
/// Allows GoRouter to refresh when the auth state stream emits new values
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Error screen displayed when route is not found
class ErrorScreen extends StatelessWidget {
  final GoException? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dialogError),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.errorPageNotFoundTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                error?.toString() ?? l10n.errorPageNotFoundSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => context.go(RouteNames.home),
                icon: const Icon(Icons.home),
                label: Text(l10n.btnGoHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
