import 'dart:io';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Custom exception for network errors
class NetworkException implements Exception {
  final String message;
  
  NetworkException(this.message);
  
  @override
  String toString() => 'NetworkException: $message';
}

/// Utility class for network-related operations
class NetworkUtils {
  /// Private constructor to prevent instantiation
  NetworkUtils._();

  /// Check if device has internet connection
  /// 
  /// Returns true if connected, false otherwise
  /// 
  /// This method checks connectivity and performs a lightweight
  /// DNS lookup to verify actual internet access
  static Future<bool> checkInternetConnection() async {
    try {
      // First check connectivity status
      final connectivityResult = await Connectivity().checkConnectivity();
      
      // If no connectivity at all, return false immediately
      if (connectivityResult.contains(ConnectivityResult.none)) {
        return false;
      }
      
      // If connected via mobile or wifi, verify with actual internet check
      if (connectivityResult.contains(ConnectivityResult.mobile) ||
          connectivityResult.contains(ConnectivityResult.wifi)) {
        // Perform a lightweight DNS lookup to verify internet access
        try {
          final result = await InternetAddress.lookup('google.com')
              .timeout(const Duration(seconds: 5));
          return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
        } on SocketException catch (_) {
          return false;
        } on TimeoutException catch (_) {
          return false;
        }
      }
      
      return false;
    } catch (e) {
      // If any error occurs during check, assume no connection
      return false;
    }
  }

  /// Verify internet connection or throw NetworkException
  /// 
  /// Throws [NetworkException] if no internet connection
  static Future<void> requireInternetConnection() async {
    final hasConnection = await checkInternetConnection();
    if (!hasConnection) {
      throw NetworkException('Tidak ada koneksi internet');
    }
  }

  /// Get current connectivity status
  /// 
  /// Returns list of [ConnectivityResult] representing current connection types
  static Future<List<ConnectivityResult>> getConnectivityStatus() async {
    return await Connectivity().checkConnectivity();
  }

  /// Stream of connectivity changes
  /// 
  /// Emits [List<ConnectivityResult>] whenever connectivity changes
  static Stream<List<ConnectivityResult>> get connectivityStream =>
      Connectivity().onConnectivityChanged;
}
