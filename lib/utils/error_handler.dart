import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dio/dio.dart';
import 'package:platemate/l10n/app_localizations.dart';
import 'network_utils.dart';

/// Centralized error handler for the application
/// 
/// Converts various exception types into user-friendly Indonesian messages
/// and provides logging capabilities for debugging
class ErrorHandler {
  /// Private constructor to prevent instantiation
  ErrorHandler._();

  /// Handle any error and return user-friendly message
  /// 
  /// [error] - The error/exception to handle
  /// [context] - Optional context about where the error occurred
  /// [logToConsole] - Whether to log error details to console (default: true)
  /// 
  /// Returns a user-friendly error message in Indonesian
  static String handleError(
    dynamic error, {
    String? context,
    bool logToConsole = true,
    AppLocalizations? l10n,
  }) {
    String userMessage;

    // Determine user-friendly message based on error type
    if (error is SocketException) {
      userMessage = _pick(
        l10n,
        (l10n) => l10n.errorNetwork,
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    } else if (error is TimeoutException) {
      userMessage = _pick(
        l10n,
        (l10n) => l10n.errorTimeout,
        'Koneksi timeout. Silakan coba lagi.',
      );
    } else if (error is NetworkException) {
      userMessage = l10n?.errorNetwork ?? error.message;
    } else if (error is AuthException) {
      userMessage = _handleAuthException(error, l10n);
    } else if (error is PostgrestException) {
      userMessage = _handlePostgrestException(error, l10n);
    } else if (error is DioException) {
      userMessage = _handleDioException(error, l10n);
    } else if (error is FormatException) {
      userMessage = _pick(
        l10n,
        (l10n) => l10n.errorInvalidInput,
        'Format data tidak valid. Periksa kembali input Anda.',
      );
    } else if (error is String) {
      userMessage = error;
    } else {
      userMessage = _pick(
        l10n,
        (l10n) => l10n.errorGeneral,
        'Terjadi kesalahan. Silakan coba lagi.',
      );
    }

    // Log error if enabled
    if (logToConsole) {
      logError(error, context: context, userMessage: userMessage);
    }

    return userMessage;
  }

  /// Handle Supabase AuthException
  static String _handleAuthException(
    AuthException error,
    AppLocalizations? l10n,
  ) {
    final message = error.message.toLowerCase();

    // Check for specific auth error patterns
    if (message.contains('invalid login credentials') ||
        message.contains('invalid email or password') ||
        message.contains('email atau password')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorInvalidCredentials,
        'Email atau password salah. Silakan coba lagi.',
      );
    } else if (message.contains('email not confirmed') ||
        message.contains('email belum dikonfirmasi')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorEmailNotConfirmed,
        'Email belum dikonfirmasi. Periksa inbox Anda.',
      );
    } else if (message.contains('user already registered') ||
        message.contains('email already in use') ||
        message.contains('email sudah terdaftar')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorEmailAlreadyRegistered,
        'Email sudah terdaftar. Gunakan email lain atau login.',
      );
    } else if (message.contains('user not found') ||
        message.contains('pengguna tidak ditemukan')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorUserNotFound,
        'Pengguna tidak ditemukan. Periksa email Anda.',
      );
    } else if (message.contains('invalid email')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorEmailInvalid,
        'Format email tidak valid.',
      );
    } else if (message.contains('password') ||
        message.contains('kata sandi')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorPasswordInvalid,
        'Password tidak valid. Minimal 6 karakter.',
      );
    } else if (message.contains('network') ||
        message.contains('timeout') ||
        message.contains('koneksi')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorNetwork,
        'Koneksi bermasalah. Periksa internet Anda.',
      );
    } else if (message.contains('too many requests') ||
        message.contains('terlalu banyak')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorTooManyRequests,
        'Terlalu banyak percobaan. Tunggu beberapa saat.',
      );
    }

    // Default auth error message
    return _pick(
      l10n,
      (l10n) => l10n.errorAuth,
      'Gagal autentikasi. Silakan coba lagi.',
    );
  }

  /// Handle Supabase PostgrestException
  static String _handlePostgrestException(
    PostgrestException error,
    AppLocalizations? l10n,
  ) {
    final message = error.message.toLowerCase();

    if (message.contains('duplicate') || message.contains('unique')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorDataExists,
        'Data sudah ada. Gunakan data yang berbeda.',
      );
    } else if (message.contains('foreign key') ||
        message.contains('violates foreign key')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorRelatedDataNotFound,
        'Data terkait tidak ditemukan. Periksa kembali.',
      );
    } else if (message.contains('not found')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorDataNotFound,
        'Data tidak ditemukan.',
      );
    } else if (message.contains('permission') ||
        message.contains('not authorized')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorPermissionDenied,
        'Anda tidak memiliki izin untuk aksi ini.',
      );
    } else if (message.contains('invalid')) {
      return _pick(
        l10n,
        (l10n) => l10n.errorInvalidInput,
        'Data tidak valid. Periksa kembali input Anda.',
      );
    }

    // Default database error message
    return _pick(
      l10n,
      (l10n) => l10n.errorSaveFailed,
      'Gagal menyimpan data. Silakan coba lagi.',
    );
  }

  /// Handle Dio HTTP exceptions
  static String _handleDioException(
    DioException error,
    AppLocalizations? l10n,
  ) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return _pick(
          l10n,
          (l10n) => l10n.errorTimeout,
          'Koneksi timeout. Silakan coba lagi.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          if (statusCode >= 400 && statusCode < 500) {
            return _pick(
              l10n,
              (l10n) => l10n.errorInvalidInput,
              'Request tidak valid. Periksa data Anda.',
            );
          } else if (statusCode >= 500) {
            return _pick(
              l10n,
              (l10n) => l10n.errorServer,
              'Server bermasalah. Coba lagi nanti.',
            );
          }
        }
        return _pick(
          l10n,
          (l10n) => l10n.errorGeneral,
          'Gagal mengambil data. Silakan coba lagi.',
        );

      case DioExceptionType.cancel:
        return _pick(
          l10n,
          (l10n) => l10n.errorRequestCancelled,
          'Request dibatalkan.',
        );

      case DioExceptionType.connectionError:
        return _pick(
          l10n,
          (l10n) => l10n.errorNetwork,
          'Tidak ada koneksi internet. Periksa jaringan Anda.',
        );

      case DioExceptionType.badCertificate:
        return _pick(
          l10n,
          (l10n) => l10n.errorInsecureConnection,
          'Koneksi tidak aman. Periksa sertifikat.',
        );

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return _pick(
            l10n,
            (l10n) => l10n.errorNetwork,
            'Tidak ada koneksi internet. Periksa jaringan Anda.',
          );
        }
        return _pick(
          l10n,
          (l10n) => l10n.errorNetwork,
          'Terjadi kesalahan jaringan. Silakan coba lagi.',
        );
    }
  }

  static String _pick(
    AppLocalizations? l10n,
    String Function(AppLocalizations l10n) selector,
    String fallback,
  ) {
    if (l10n == null) {
      return fallback;
    }
    return selector(l10n);
  }

  /// Log error to console for debugging
  /// 
  /// [error] - The error to log
  /// [context] - Optional context about where error occurred
  /// [userMessage] - The user-friendly message that was shown
  /// [stackTrace] - Optional stack trace
  static void logError(
    dynamic error, {
    String? context,
    String? userMessage,
    StackTrace? stackTrace,
  }) {
    // Only log in debug mode
    if (!kDebugMode) return;
    
    final timestamp = DateTime.now().toIso8601String();
    final contextStr = context != null ? ' [$context]' : '';
    
    debugPrint('═══════════════════════════════════════════════════════');
    debugPrint('ERROR$contextStr @ $timestamp');
    debugPrint('───────────────────────────────────────────────────────');
    debugPrint('Type: ${error.runtimeType}');
    debugPrint('Error: $error');
    if (userMessage != null) {
      debugPrint('User Message: $userMessage');
    }
    if (stackTrace != null) {
      debugPrint('Stack Trace:');
      debugPrint(stackTrace.toString());
    }
    debugPrint('═══════════════════════════════════════════════════════');
  }

  /// Get a brief error summary for logging
  static String getErrorSummary(dynamic error) {
    if (error is Exception) {
      return error.toString();
    } else if (error is String) {
      return error;
    } else {
      return 'Unknown error: ${error.runtimeType}';
    }
  }

  /// Check if error is network-related
  static bool isNetworkError(dynamic error) {
    return error is SocketException ||
        error is TimeoutException ||
        error is NetworkException ||
        (error is DioException &&
            (error.type == DioExceptionType.connectionTimeout ||
                error.type == DioExceptionType.connectionError ||
                error.error is SocketException));
  }

  /// Check if error is authentication-related
  static bool isAuthError(dynamic error) {
    return error is AuthException;
  }

  /// Check if error requires retry
  static bool shouldRetry(dynamic error) {
    // Network errors and timeouts are usually retryable
    if (isNetworkError(error)) return true;

    // Some auth errors are retryable (like network issues)
    if (error is AuthException) {
      final message = error.message.toLowerCase();
      return message.contains('network') || 
             message.contains('timeout') ||
             message.contains('too many requests');
    }

    // Dio errors
    if (error is DioException) {
      return error.type == DioExceptionType.connectionTimeout ||
             error.type == DioExceptionType.receiveTimeout ||
             error.type == DioExceptionType.sendTimeout ||
             error.type == DioExceptionType.connectionError;
    }

    return false;
  }
}
