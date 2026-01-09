import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/food_model.dart';
import '../services/gemini_ai_service.dart';

/// Provider for AI input text
/// 
/// Stores the current food description entered by the user
final aiInputProvider = StateProvider<String>((ref) {
  return '';
});

/// Provider for AI processing state
/// 
/// Indicates whether AI is currently processing a request
final isProcessingProvider = StateProvider<bool>((ref) {
  return false;
});

/// Provider for AI estimation results
/// 
/// Watches [aiInputProvider] and performs estimation when input changes
/// Returns empty list if input is empty or less than 5 characters
final aiEstimationProvider = FutureProvider<List<Food>>((ref) async {
  final input = ref.watch(aiInputProvider);

  // Don't process if input is too short
  if (input.trim().isEmpty || input.trim().length < 5) {
    return [];
  }

  try {
    final results = await GeminiAIService.instance.estimateFoodFromText(input);
    return results;
  } catch (e) {
    throw Exception('Failed to estimate food: $e');
  }
});

/// State class for AI estimation operations
class AIEstimationState {
  final List<Food> results;
  final bool isProcessing;
  final String? error;
  final String input;

  const AIEstimationState({
    this.results = const [],
    this.isProcessing = false,
    this.error,
    this.input = '',
  });

  AIEstimationState copyWith({
    List<Food>? results,
    bool? isProcessing,
    String? error,
    String? input,
  }) {
    return AIEstimationState(
      results: results ?? this.results,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      input: input ?? this.input,
    );
  }
}

/// Controller for AI estimation operations
/// 
/// Handles food nutrition estimation using Gemini AI
class AIEstimationController extends StateNotifier<AIEstimationState> {
  final GeminiAIService _aiService;

  AIEstimationController(this._aiService) : super(const AIEstimationState());

  /// Estimate food nutrition from text description
  /// 
  /// Accepts natural language descriptions (including Indonesian)
  /// Examples:
  /// - "nasi goreng 1 piring dan es teh"
  /// - "bakso 1 mangkok"
  /// - "chicken breast 200g with rice"
  /// 
  /// Returns true if successful, false otherwise
  /// Updates state with estimation results or error message
  Future<bool> estimateFood(
    String description, {
    AppLocalizations? l10n,
  }) async {
    if (description.trim().isEmpty || description.trim().length < 5) {
      state = const AIEstimationState(
        results: [],
        input: '',
      );
      return true;
    }

    state = state.copyWith(
      isProcessing: true,
      error: null,
      input: description,
    );

    try {
      final results = await _aiService.estimateFoodFromText(description);

      state = AIEstimationState(
        results: results,
        isProcessing: false,
        input: description,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: l10n != null
            ? l10n.errorEstimateFoodFailed(e.toString())
            : 'Failed to estimate food: $e',
      );
      return false;
    }
  }

  /// Retry the last estimation
  /// 
  /// Useful when an estimation fails and user wants to retry
  /// Returns true if successful, false otherwise
  Future<bool> retry() async {
    final lastInput = state.input;
    if (lastInput.isEmpty) {
      return false;
    }

    return await estimateFood(lastInput);
  }

  /// Clear estimation results and reset state
  void clearEstimation() {
    state = const AIEstimationState();
  }

  /// Remove a single food item from the current estimation results.
  void removeResult(String foodId) {
    final updated = state.results.where((food) => food.id != foodId).toList();
    state = state.copyWith(results: updated);
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Set input without triggering estimation
  /// 
  /// Useful for text field updates without immediate processing
  void setInput(String input) {
    state = state.copyWith(input: input);
  }
}

/// Provider for AI estimation controller
final aiEstimationControllerProvider =
    StateNotifierProvider<AIEstimationController, AIEstimationState>((ref) {
  return AIEstimationController(GeminiAIService.instance);
});
