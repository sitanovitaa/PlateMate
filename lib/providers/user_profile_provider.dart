import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

/// Provider for fetching user profile by user ID
/// 
/// Uses .family to accept userId parameter
/// Returns [UserProfile] if found, null if not found
final userProfileProvider =
    FutureProvider.family<UserProfile?, String>((ref, userId) async {
  try {
    return await UserService.instance.getProfile(userId);
  } catch (e) {
    throw Exception('Failed to load user profile: $e');
  }
});

/// State class for user profile operations
class UserProfileState {
  final UserProfile? profile;
  final bool isLoading;
  final String? error;

  const UserProfileState({
    this.profile,
    this.isLoading = false,
    this.error,
  });

  UserProfileState copyWith({
    UserProfile? profile,
    bool? isLoading,
    String? error,
  }) {
    return UserProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Controller for user profile operations
class UserProfileController extends StateNotifier<UserProfileState> {
  final UserService _userService;

  UserProfileController(this._userService) : super(const UserProfileState());

  /// Load user profile by user ID
  /// 
  /// Updates state with loaded profile
  /// Returns true if successful, false otherwise
  Future<bool> loadProfile(
    String userId, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final profile = await _userService.getProfile(userId);
      state = UserProfileState(profile: profile, isLoading: false);
      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorGeneral ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorGeneral ?? 'Failed to load profile: $e',
      );
      return false;
    }
  }

  /// Create a new user profile
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if creation fails
  Future<bool> createProfile(
    UserProfile profile, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _userService.createProfile(profile);
      state = UserProfileState(profile: profile, isLoading: false);
      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.onboardingErrorSaveProfileFailed ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.onboardingErrorSaveProfileFailed ??
            'Failed to create profile: $e',
      );
      return false;
    }
  }

  /// Update an existing user profile
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if update fails
  Future<bool> updateProfile(
    UserProfile profile, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _userService.updateProfile(profile);
      state = UserProfileState(profile: profile, isLoading: false);
      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorGeneral ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorGeneral ?? 'Failed to update profile: $e',
      );
      return false;
    }
  }

  /// Check if a user has a profile
  /// 
  /// Returns true if profile exists, false otherwise
  Future<bool> hasProfile(String userId) async {
    try {
      return await _userService.hasProfile(userId);
    } catch (e) {
      return false;
    }
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(isLoading: false, error: null);
  }

  /// Clear the current profile from state
  void clearProfile() {
    state = const UserProfileState();
  }
}

/// Provider for user profile controller
final userProfileControllerProvider =
    StateNotifierProvider<UserProfileController, UserProfileState>((ref) {
  return UserProfileController(UserService.instance);
});
