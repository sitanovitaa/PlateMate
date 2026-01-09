/// Barrel file for all services in PlateMate
/// 
/// This file exports all service classes for convenient imports
/// throughout the application.
/// 
/// Usage:
/// ```dart
/// import 'package:platemate/services/services.dart';
/// 
/// // Now you can use any service
/// final user = AuthService.instance.getCurrentUser();
/// await UserService.instance.getProfile(userId);
/// ```

export 'auth_service.dart';
export 'food_log_service.dart';
export 'gemini_ai_service.dart';
export 'nutrition_api_service.dart';
export 'revenuecat_service.dart';
export 'supabase_config.dart';
export 'user_service.dart';
export 'water_log_service.dart';
export 'weight_log_service.dart';
