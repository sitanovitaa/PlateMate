/// Centralized route names for the application
/// 
/// Provides static constants for all application routes
/// to ensure consistency and prevent typos in navigation
class RouteNames {
  // Private constructor to prevent instantiation
  RouteNames._();

  /// Initial splash screen route
  static const String splash = '/splash';

  /// Authentication routes
  static const String login = '/login';
  static const String register = '/register';

  /// Onboarding flow route
  static const String onboarding = '/onboarding';

  /// Main application routes
  static const String home = '/home';
  static const String premium = '/premium';
  static const String addFood = '/add-food';
  static const String foodDetail = '/food-detail';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String document = '/document';

  /// Helper method to get food detail route with ID
  static String getFoodDetailRoute(String id) => '$foodDetail/$id';

  /// Helper method to get document route by type
  static String getDocumentRoute(String type) => '$document/$type';
}
