import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import 'supabase_config.dart';

/// Service for managing user profiles
class UserService {
  /// Private constructor to prevent instantiation
  UserService._();

  /// Singleton instance
  static final UserService instance = UserService._();

  /// Get the Supabase client
  SupabaseClient get _client => SupabaseConfig.client;

  /// Table name for user profiles
  static const String _tableName = 'user_profiles';

  /// Create a new user profile
  /// 
  /// Throws [PostgrestException] if creation fails
  Future<void> createProfile(UserProfile profile) async {
    try {
      await _client
          .from(_tableName)
          .insert(profile.toJson());
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to create profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while creating profile: $e');
    }
  }

  /// Get a user profile by user ID
  /// 
  /// Returns [UserProfile] if found, null otherwise
  /// Throws [PostgrestException] if query fails
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return UserProfile.fromJson(response);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to get profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while getting profile: $e');
    }
  }

  /// Update an existing user profile
  /// 
  /// Throws [PostgrestException] if update fails
  Future<void> updateProfile(UserProfile profile) async {
    try {
      await _client
          .from(_tableName)
          .update(profile.toJson())
          .eq('id', profile.id);
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to update profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while updating profile: $e');
    }
  }

  /// Check if a user has a profile
  /// 
  /// Returns true if profile exists, false otherwise
  /// Throws [PostgrestException] if query fails
  Future<bool> hasProfile(String userId) async {
    try {
      final response = await _client
          .from(_tableName)
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      return response != null;
    } on PostgrestException catch (e) {
      throw PostgrestException(
        message: 'Failed to check profile existence: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw Exception('An unexpected error occurred while checking profile: $e');
    }
  }
}
