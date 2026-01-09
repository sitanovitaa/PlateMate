import 'dart:io';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import '../utils/error_handler.dart';

/// Service for handling authentication operations
class AuthService {
  /// Private constructor to prevent instantiation
  AuthService._();

  /// Singleton instance
  static final AuthService instance = AuthService._();

  /// Get the Supabase auth client
  GoTrueClient get _auth => SupabaseConfig.auth;

  /// Sign up a new user with email and password
  /// 
  /// Returns [AuthResponse] containing user data and session
  /// Throws [AuthException] with user-friendly message if sign up fails
  /// Throws [SocketException] if no internet connection
  /// Throws [TimeoutException] if request times out
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      // Validate input
      if (email.isEmpty) {
        throw AuthException('Email tidak boleh kosong');
      }
      if (password.isEmpty) {
        throw AuthException('Password tidak boleh kosong');
      }
      if (password.length < 6) {
        throw AuthException('Password minimal 6 karakter');
      }
      if (!_isValidEmail(email)) {
        throw AuthException('Format email tidak valid');
      }

      final response = await _auth.signUp(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Silakan coba lagi.');
        },
      );
      
      return response;
    } on AuthException {
      // Re-throw AuthException as is (already has good message)
      rethrow;
    } on SocketException {
      ErrorHandler.logError(
        SocketException('No internet connection during sign up'),
        context: 'AuthService.signUp',
      );
      throw SocketException('Tidak ada koneksi internet');
    } on TimeoutException catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signUp');
      rethrow;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signUp');
      throw AuthException('Gagal mendaftar. Silakan coba lagi.');
    }
  }

  /// Sign in an existing user with email and password
  /// 
  /// Returns [AuthResponse] containing user data and session
  /// Throws [AuthException] with user-friendly message if sign in fails
  /// Throws [SocketException] if no internet connection
  /// Throws [TimeoutException] if request times out
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      // Validate input
      if (email.isEmpty) {
        throw AuthException('Email tidak boleh kosong');
      }
      if (password.isEmpty) {
        throw AuthException('Password tidak boleh kosong');
      }
      if (!_isValidEmail(email)) {
        throw AuthException('Format email tidak valid');
      }

      final response = await _auth.signInWithPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Silakan coba lagi.');
        },
      );
      
      return response;
    } on AuthException {
      // Re-throw AuthException (will be handled by ErrorHandler for user message)
      rethrow;
    } on SocketException {
      ErrorHandler.logError(
        SocketException('No internet connection during sign in'),
        context: 'AuthService.signIn',
      );
      throw SocketException('Tidak ada koneksi internet');
    } on TimeoutException catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signIn');
      rethrow;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signIn');
      throw AuthException('Gagal login. Silakan coba lagi.');
    }
  }

  /// Sign out the current user
  /// 
  /// Throws [AuthException] if sign out fails
  /// Throws [SocketException] if no internet connection
  /// Throws [TimeoutException] if request times out
  Future<void> signOut() async {
    try {
      await _auth.signOut().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Silakan coba lagi.');
        },
      );
    } on SocketException {
      ErrorHandler.logError(
        SocketException('No internet connection during sign out'),
        context: 'AuthService.signOut',
      );
      throw SocketException('Tidak ada koneksi internet');
    } on TimeoutException catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signOut');
      rethrow;
    } on AuthException catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signOut');
      throw AuthException('Gagal logout. Silakan coba lagi.');
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.signOut');
      throw AuthException('Gagal logout. Silakan coba lagi.');
    }
  }

  /// Get the currently authenticated user
  /// 
  /// Returns [User] if authenticated, null otherwise
  User? getCurrentUser() {
    try {
      return _auth.currentUser;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.getCurrentUser');
      return null;
    }
  }

  /// Check if user is authenticated
  /// 
  /// Returns true if user has valid session, false otherwise
  bool isAuthenticated() {
    try {
      return _auth.currentUser != null && _auth.currentSession != null;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.isAuthenticated');
      return false;
    }
  }

  /// Get current user's ID
  /// 
  /// Returns user ID if authenticated, null otherwise
  String? getCurrentUserId() {
    try {
      return _auth.currentUser?.id;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.getCurrentUserId');
      return null;
    }
  }

  /// Stream of authentication state changes
  /// 
  /// Emits [AuthState] whenever the authentication state changes
  /// (e.g., user signs in, signs out, token refreshes)
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// Validate email format
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Reset password for user email
  /// 
  /// Sends password reset email to the provided email address
  /// Throws [AuthException] if request fails
  Future<void> resetPassword(String email) async {
    try {
      if (email.isEmpty) {
        throw AuthException('Email tidak boleh kosong');
      }
      if (!_isValidEmail(email)) {
        throw AuthException('Format email tidak valid');
      }

      await _auth.resetPasswordForEmail(email).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Koneksi timeout. Silakan coba lagi.');
        },
      );
    } on AuthException {
      rethrow;
    } on SocketException {
      ErrorHandler.logError(
        SocketException('No internet connection during password reset'),
        context: 'AuthService.resetPassword',
      );
      throw SocketException('Tidak ada koneksi internet');
    } on TimeoutException catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.resetPassword');
      rethrow;
    } catch (e) {
      ErrorHandler.logError(e, context: 'AuthService.resetPassword');
      throw AuthException('Gagal mengirim email reset password.');
    }
  }
}
