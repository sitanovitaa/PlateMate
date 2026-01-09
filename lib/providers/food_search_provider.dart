import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../models/food_model.dart';
import '../services/nutrition_api_service.dart';

/// Provider for search query string
/// 
/// Stores the current search query entered by the user
final searchQueryProvider = StateProvider<String>((ref) {
  return '';
});

/// Provider for search loading state
/// 
/// Indicates whether a search is currently in progress
final isSearchingProvider = StateProvider<bool>((ref) {
  return false;
});

/// Provider for food search results
/// 
/// Watches [searchQueryProvider] and performs search when query changes
/// Returns empty list if query is empty or less than 3 characters
final foodSearchResultsProvider = FutureProvider<List<Food>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  // Don't search if query is too short
  if (query.trim().isEmpty || query.trim().length < 3) {
    return [];
  }

  try {
    final results = await NutritionAPIService.instance.searchFood(query);
    return results;
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) {
      throw Exception(
        'Invalid API key. Please check your Spoonacular API key.',
      );
    } else if (e.response?.statusCode == 402) {
      throw Exception(
        'API quota exceeded. Please upgrade your Spoonacular plan.',
      );
    }
    throw Exception('Failed to search food: ${e.message}');
  } catch (e) {
    throw Exception('An unexpected error occurred while searching: $e');
  }
});

/// State class for food search operations
class FoodSearchState {
  final List<Food> results;
  final bool isLoading;
  final String? error;
  final String query;

  const FoodSearchState({
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.query = '',
  });

  FoodSearchState copyWith({
    List<Food>? results,
    bool? isLoading,
    String? error,
    String? query,
  }) {
    return FoodSearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      query: query ?? this.query,
    );
  }
}

/// Controller for food search operations
/// 
/// Alternative to using the provider-based approach
/// Useful when you need more control over the search flow
class FoodSearchController extends StateNotifier<FoodSearchState> {
  final NutritionAPIService _nutritionService;

  FoodSearchController(this._nutritionService)
      : super(const FoodSearchState());

  /// Perform a food search with the given query
  /// 
  /// Returns true if successful, false otherwise
  /// Updates state with search results or error message
  Future<bool> searchFood(
    String query, {
    AppLocalizations? l10n,
  }) async {
    if (query.trim().isEmpty || query.trim().length < 3) {
      state = const FoodSearchState(
        results: [],
        query: '',
      );
      return true;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      query: query,
    );

    try {
      final results = await _nutritionService.searchFood(query);
      state = FoodSearchState(
        results: results,
        isLoading: false,
        query: query,
      );
      return true;
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.statusCode == 401) {
        errorMessage = l10n?.errorInvalidApiKey ??
            'Invalid API key. Please check your Spoonacular API key.';
      } else if (e.response?.statusCode == 402) {
        errorMessage = l10n?.errorApiQuotaExceeded ??
            'API quota exceeded. Please upgrade your Spoonacular plan.';
      } else {
        final details = l10n != null
            ? (e.message ?? l10n.errorGeneral)
            : (e.message ?? '');
        errorMessage = l10n != null
            ? l10n.errorSearchFoodFailed(details)
            : 'Failed to search food: ${e.message}';
      }

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: l10n != null
            ? l10n.errorSearchUnexpected(e.toString())
            : 'An unexpected error occurred while searching: $e',
      );
      return false;
    }
  }

  /// Get detailed information for a specific food by ID
  /// 
  /// Returns [Food] if found, null otherwise
  Future<Food?> getFoodDetails(
    int foodId, {
    AppLocalizations? l10n,
  }) async {
    try {
      return await _nutritionService.getFoodDetails(foodId);
    } catch (e) {
      state = state.copyWith(
        error: l10n != null
            ? l10n.errorFoodDetailsFailed(e.toString())
            : 'Failed to get food details: $e',
      );
      return null;
    }
  }

  /// Clear search results and reset state
  void clearSearch() {
    state = const FoodSearchState();
  }

  /// Clear error message from state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for food search controller
final foodSearchControllerProvider =
    StateNotifierProvider<FoodSearchController, FoodSearchState>((ref) {
  return FoodSearchController(NutritionAPIService.instance);
});
