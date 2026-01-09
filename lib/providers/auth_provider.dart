import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:platemate/l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../utils/error_handler.dart';

/// Provider for auth state changes stream
/// 
/// Emits [supabase.AuthState] whenever the authentication state changes
/// (e.g., user signs in, signs out, token refreshes)
final authStateProvider = StreamProvider<supabase.AuthState>((ref) {
  return AuthService.instance.authStateChanges;
});

/// Provider for current authenticated user
/// 
/// Returns [User] if authenticated, null otherwise
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.maybeWhen(
    data: (state) => state.session?.user,
    orElse: () => AuthService.instance.getCurrentUser(),
  );
});

/// Provider to check if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

/// Provider for current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id;
});

/// State class for auth controller operations
class AuthControllerState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AuthControllerState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  AuthControllerState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return AuthControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }

  /// Clear all messages
  AuthControllerState clearMessages() {
    return AuthControllerState(
      isLoading: isLoading,
      error: null,
      successMessage: null,
    );
  }
}

/// Controller for authentication operations
class AuthController extends StateNotifier<AuthControllerState> {
  final AuthService _authService;

  AuthController(this._authService) : super(const AuthControllerState());

  /// Sign in with email and password
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if sign in fails using ErrorHandler
  Future<bool> signIn(
    String email,
    String password, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _authService.signIn(email, password);
      state = state.copyWith(
        isLoading: false,
        successMessage: l10n?.successLogin ?? 'Berhasil login',
      );
      return true;
    } catch (e) {
      final errorMessage = ErrorHandler.handleError(
        e,
        context: 'AuthController.signIn',
        l10n: l10n,
      );
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  /// Sign up with email and password
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if sign up fails using ErrorHandler
  Future<bool> signUp(
    String email,
    String password, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _authService.signUp(email, password);
      state = state.copyWith(
        isLoading: false,
        successMessage: l10n?.successSignUp ?? 'Berhasil mendaftar',
      );
      return true;
    } catch (e) {
      final errorMessage = ErrorHandler.handleError(
        e,
        context: 'AuthController.signUp',
        l10n: l10n,
      );
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  /// Sign out the current user
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if sign out fails using ErrorHandler
  Future<bool> signOut({AppLocalizations? l10n}) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _authService.signOut();
      state = state.copyWith(
        isLoading: false,
        successMessage: l10n?.successLogout ?? 'Berhasil logout',
      );
      return true;
    } catch (e) {
      final errorMessage = ErrorHandler.handleError(
        e,
        context: 'AuthController.signOut',
        l10n: l10n,
      );
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  /// Reset password for user email
  /// 
  /// Returns true if successful, false otherwise
  /// Sets error message in state if request fails
  Future<bool> resetPassword(
    String email, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      await _authService.resetPassword(email);
      state = state.copyWith(
        isLoading: false,
        successMessage:
            l10n?.settingsResetPasswordEmailSent ??
            'Email reset password telah dikirim',
      );
      return true;
    } catch (e) {
      final errorMessage = ErrorHandler.handleError(
        e,
        context: 'AuthController.resetPassword',
        l10n: l10n,
      );
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear success message from state
  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }

  /// Clear all messages from state
  void clearMessages() {
    state = state.clearMessages();
  }
}

/// Provider for authentication controller
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthControllerState>((ref) {
  return AuthController(AuthService.instance);
});
