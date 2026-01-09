import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/food_log_model.dart';
import '../services/food_log_service.dart';
import 'auth_provider.dart';

/// Provider for selected date in food log view
/// 
/// Default is today's date
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// Provider for food logs by selected date
/// 
/// Watches [selectedDateProvider] and [currentUserProvider]
/// Returns list of [FoodLog] entries for the selected date
final foodLogsProvider = FutureProvider<List<FoodLog>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return [];
  }

  try {
    return await FoodLogService.instance.getFoodLogsByDate(
      user.id,
      selectedDate,
    );
  } catch (e) {
    throw Exception('Failed to load food logs: $e');
  }
});

/// State class for food log operations
class FoodLogState {
  final bool isLoading;
  final String? error;
  final DateTime? lastRefreshed;

  const FoodLogState({
    this.isLoading = false,
    this.error,
    this.lastRefreshed,
  });

  FoodLogState copyWith({
    bool? isLoading,
    String? error,
    DateTime? lastRefreshed,
  }) {
    return FoodLogState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastRefreshed: lastRefreshed ?? this.lastRefreshed,
    );
  }
}

/// Controller for food log operations
class FoodLogController extends StateNotifier<FoodLogState> {
  final FoodLogService _foodLogService;
  final Ref _ref;

  FoodLogController(this._foodLogService, this._ref)
      : super(const FoodLogState());

  /// Add a new food log entry
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the food logs list after adding
  Future<bool> addFoodLog(
    FoodLog log, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _foodLogService.addFoodLog(log);
      state = state.copyWith(isLoading: false);

      // Refresh the food logs list
      await refreshLogs();

      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.addFoodLogFailed ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.addFoodLogFailed ?? 'Failed to add food log: $e',
      );
      return false;
    }
  }

  /// Add multiple food log entries
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the food logs list after adding
  Future<bool> addFoodLogs(
    List<FoodLog> logs, {
    AppLocalizations? l10n,
  }) async {
    if (logs.isEmpty) {
      return true;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _foodLogService.addFoodLogs(logs);
      state = state.copyWith(isLoading: false);

      // Refresh the food logs list
      await refreshLogs();

      return true;
    } on PostgrestException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.addFoodLogFailed ?? e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n?.addFoodLogFailed ?? 'Failed to add food logs: $e',
      );
      return false;
    }
  }

  /// Delete a food log entry by ID
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the food logs list after deleting
  Future<bool> deleteFoodLog(
    String logId, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _foodLogService.deleteFoodLog(logId);
      state = state.copyWith(isLoading: false);

      // Refresh the food logs list
      await refreshLogs();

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
        error: l10n?.errorGeneral ?? 'Failed to delete food log: $e',
      );
      return false;
    }
  }

  /// Update an existing food log entry
  /// 
  /// Returns true if successful, false otherwise
  /// Automatically refreshes the food logs list after updating
  Future<bool> updateFoodLog(
    FoodLog log, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _foodLogService.updateFoodLog(log);
      state = state.copyWith(isLoading: false);

      // Refresh the food logs list
      await refreshLogs();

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
        error: l10n?.errorGeneral ?? 'Failed to update food log: $e',
      );
      return false;
    }
  }

  /// Manually refresh the food logs list
  /// 
  /// Invalidates the [foodLogsProvider] to trigger a refetch
  Future<void> refreshLogs() async {
    _ref.invalidate(foodLogsProvider);
    state = state.copyWith(
      lastRefreshed: DateTime.now(),
    );
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(isLoading: false, error: null);
  }
}

/// Provider for food log controller
final foodLogControllerProvider =
    StateNotifierProvider<FoodLogController, FoodLogState>((ref) {
  return FoodLogController(FoodLogService.instance, ref);
});
