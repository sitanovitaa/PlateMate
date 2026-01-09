import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/weight_log_model.dart';
import '../services/weight_log_service.dart';
import '../utils/error_handler.dart';
import 'auth_provider.dart';
import 'analytics_range_provider.dart';

/// Provider for weight logs by selected analytics range
final weightLogsRangeProvider = FutureProvider<List<WeightLog>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final range = ref.watch(analyticsRangeProvider);

  if (user == null) {
    return [];
  }

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  final start = end.subtract(Duration(days: range.days - 1));

  return WeightLogService.instance.getWeightLogsByDateRange(
    user.id,
    start,
    end,
  );
});

/// Provider for latest weight log entry
final latestWeightLogProvider = FutureProvider<WeightLog?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return null;
  }

  return WeightLogService.instance.getLatestWeightLog(user.id);
});

class WeightLogState {
  final bool isLoading;
  final String? error;

  const WeightLogState({
    this.isLoading = false,
    this.error,
  });

  WeightLogState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return WeightLogState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class WeightLogController extends StateNotifier<WeightLogState> {
  final WeightLogService _service;
  final Ref _ref;

  WeightLogController(this._service, this._ref)
      : super(const WeightLogState());

  Future<bool> upsertWeightLog(
    WeightLog log, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.upsertWeightLog(log);
      state = state.copyWith(isLoading: false);
      _ref.invalidate(weightLogsRangeProvider);
      _ref.invalidate(latestWeightLogProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.handleError(
          e,
          context: 'WeightLogController.upsertWeightLog',
          l10n: l10n,
        ),
      );
      return false;
    }
  }

  Future<bool> deleteWeightLog(
    String id, {
    AppLocalizations? l10n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _service.deleteWeightLog(id);
      state = state.copyWith(isLoading: false);
      _ref.invalidate(weightLogsRangeProvider);
      _ref.invalidate(latestWeightLogProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.handleError(
          e,
          context: 'WeightLogController.deleteWeightLog',
          l10n: l10n,
        ),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(isLoading: false, error: null);
  }
}

final weightLogControllerProvider =
    StateNotifierProvider<WeightLogController, WeightLogState>((ref) {
  return WeightLogController(WeightLogService.instance, ref);
});
