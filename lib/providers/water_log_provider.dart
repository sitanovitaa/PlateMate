import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/water_log_model.dart';
import '../services/water_log_service.dart';
import 'auth_provider.dart';

/// Provider for water log for today
/// 
/// Watches [currentUserProvider]
/// Returns [WaterLog] if found, null if no log for today
final waterLogProvider = FutureProvider<WaterLog?>((ref) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return null;
  }

  try {
    return await WaterLogService.instance.getWaterLogByDate(
      user.id,
      DateTime.now(),
    );
  } catch (e) {
    throw Exception('Failed to load water log: $e');
  }
});

/// State class for water log operations
class WaterLogState {
  final bool isLoading;
  final String? error;
  final DateTime? lastRefreshed;

  const WaterLogState({
    this.isLoading = false,
    this.error,
    this.lastRefreshed,
  });

  WaterLogState copyWith({
    bool? isLoading,
    String? error,
    DateTime? lastRefreshed,
  }) {
    return WaterLogState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastRefreshed: lastRefreshed ?? this.lastRefreshed,
    );
  }
}

/// Controller for water log operations
class WaterLogController extends StateNotifier<WaterLogState> {
  final WaterLogService _waterLogService;
  final Ref _ref;

  WaterLogController(this._waterLogService, this._ref)
      : super(const WaterLogState());

  /// Add one glass of water to today's log
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the water log after adding
  Future<bool> addGlass({AppLocalizations? l10n}) async {
    state = state.copyWith(isLoading: true, error: null);

    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorUserNotAuthenticated ?? 'User not authenticated',
      );
      return false;
    }

    try {
      await _waterLogService.addGlass(user.id, DateTime.now());
      state = state.copyWith(isLoading: false);

      // Refresh the water log
      await refreshLog();

      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.homeWaterIncreaseError ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.homeWaterIncreaseError ?? 'Failed to add glass: $e',
      );
      return false;
    }
  }

  /// Remove one glass of water from today's log
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the water log after removing
  Future<bool> removeGlass({AppLocalizations? l10n}) async {
    state = state.copyWith(isLoading: true, error: null);

    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorUserNotAuthenticated ?? 'User not authenticated',
      );
      return false;
    }

    try {
      await _waterLogService.removeGlass(user.id, DateTime.now());
      state = state.copyWith(isLoading: false);

      // Refresh the water log
      await refreshLog();

      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.homeWaterDecreaseError ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.homeWaterDecreaseError ?? 'Failed to remove glass: $e',
      );
      return false;
    }
  }

  /// Set exact number of glasses for today
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the water log after setting
  Future<bool> setGlasses(int glasses, {AppLocalizations? l10n}) async {
    state = state.copyWith(isLoading: true, error: null);

    final user = _ref.read(currentUserProvider);
    if (user == null) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.errorUserNotAuthenticated ?? 'User not authenticated',
      );
      return false;
    }

    try {
      await _waterLogService.setGlasses(user.id, DateTime.now(), glasses);
      state = state.copyWith(isLoading: false);

      // Refresh the water log
      await refreshLog();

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
        error: l10n?.errorGeneral ?? 'Failed to set glasses: $e',
      );
      return false;
    }
  }

  /// Manually refresh the water log
  /// 
  /// Invalidates the [waterLogProvider] to trigger a refetch
  Future<void> refreshLog() async {
    _ref.invalidate(waterLogProvider);
    state = state.copyWith(
      lastRefreshed: DateTime.now(),
    );
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(isLoading: false, error: null);
  }
}

/// Provider for water log controller
final waterLogControllerProvider =
    StateNotifierProvider<WaterLogController, WaterLogState>((ref) {
  return WaterLogController(WaterLogService.instance, ref);
});
