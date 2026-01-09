import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../utils/network_utils.dart';

/// Provider for connectivity status stream
/// 
/// Emits [List<ConnectivityResult>] whenever connectivity changes
/// (e.g., WiFi to Mobile, Online to Offline, etc.)
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return NetworkUtils.connectivityStream;
});

/// Provider for online/offline status
/// 
/// Returns true if device has any network connection (WiFi, Mobile, Ethernet)
/// Returns false if no connection or in loading/error state
final isOnlineProvider = Provider<bool>((ref) {
  final connectivityState = ref.watch(connectivityStreamProvider);
  
  return connectivityState.when(
    data: (connectivityList) {
      // Check if any connection type is available (not none)
      return !connectivityList.contains(ConnectivityResult.none) &&
             connectivityList.isNotEmpty;
    },
    loading: () => false, // Assume offline while loading
    error: (error, stackTrace) => false, // Assume offline on error
  );
});

/// Provider for current connectivity result
/// 
/// Returns the list of current connectivity types
/// Useful for checking specific connection types (WiFi vs Mobile)
final currentConnectivityProvider = Provider<List<ConnectivityResult>?>((ref) {
  final connectivityState = ref.watch(connectivityStreamProvider);
  
  return connectivityState.when(
    data: (connectivityList) => connectivityList,
    loading: () => null,
    error: (error, stackTrace) => null,
  );
});

/// Provider to check if connected via WiFi
final isWifiProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(currentConnectivityProvider);
  return connectivity?.contains(ConnectivityResult.wifi) ?? false;
});

/// Provider to check if connected via Mobile data
final isMobileDataProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(currentConnectivityProvider);
  return connectivity?.contains(ConnectivityResult.mobile) ?? false;
});

/// Provider for actual internet connection check
/// 
/// This performs an actual DNS lookup to verify internet access,
/// not just connectivity status
final hasInternetConnectionProvider = FutureProvider<bool>((ref) async {
  // Watch online status first
  final isOnline = ref.watch(isOnlineProvider);
  
  // If not connected at all, return false immediately
  if (!isOnline) return false;
  
  // If connected, verify actual internet access
  return await NetworkUtils.checkInternetConnection();
});
