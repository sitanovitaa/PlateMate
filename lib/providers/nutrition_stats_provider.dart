import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/nutrition_stats_model.dart';
import '../services/food_log_service.dart';
import 'auth_provider.dart';
import 'food_log_provider.dart';
import 'user_profile_provider.dart';

/// Provider for daily nutrition statistics
/// 
/// Computed from [foodLogsProvider] and [userProfileProvider]
/// Calculates total calories, protein, carbs, and fat from food logs
final dailyNutritionStatsProvider = Provider<AsyncValue<NutritionStats>>((ref) {
  final foodLogsAsync = ref.watch(foodLogsProvider);
  final user = ref.watch(currentUserProvider);

  // Get user profile to fetch target values
  final userProfileAsync = user != null
      ? ref.watch(userProfileProvider(user.id))
      : const AsyncValue.loading();

  // Combine both async values
  return foodLogsAsync.when(
    data: (foodLogs) {
      return userProfileAsync.when(
        data: (profile) {
          // Calculate totals from food logs
          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;

          for (final log in foodLogs) {
            totalCalories += log.calories;
            totalProtein += log.protein;
            totalCarbs += log.carbs;
            totalFat += log.fat;
          }

          // Get target values from profile or use defaults
          final targetCalories = profile?.targetCalories ?? 2000;
          final targetProtein = profile != null
              ? (profile.targetCalories * 0.30) / 4 // 30% of calories from protein
              : 150.0;
          final targetCarbs = profile != null
              ? (profile.targetCalories * 0.40) / 4 // 40% of calories from carbs
              : 200.0;
          final targetFat = profile != null
              ? (profile.targetCalories * 0.30) / 9 // 30% of calories from fat
              : 67.0;

          final stats = NutritionStats(
            totalCalories: totalCalories,
            totalProtein: totalProtein,
            totalCarbs: totalCarbs,
            totalFat: totalFat,
            targetCalories: targetCalories,
            targetProtein: targetProtein,
            targetCarbs: targetCarbs,
            targetFat: targetFat,
          );

          return AsyncValue.data(stats);
        },
        loading: () {
          // If profile is loading, return stats with default targets
          double totalCalories = 0;
          double totalProtein = 0;
          double totalCarbs = 0;
          double totalFat = 0;

          for (final log in foodLogs) {
            totalCalories += log.calories;
            totalProtein += log.protein;
            totalCarbs += log.carbs;
            totalFat += log.fat;
          }

          final stats = NutritionStats(
            totalCalories: totalCalories,
            totalProtein: totalProtein,
            totalCarbs: totalCarbs,
            totalFat: totalFat,
            targetCalories: 2000,
            targetProtein: 150.0,
            targetCarbs: 200.0,
            targetFat: 67.0,
          );

          return AsyncValue.data(stats);
        },
        error: (error, stackTrace) {
          return AsyncValue.error(error, stackTrace);
        },
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stackTrace) => AsyncValue.error(error, stackTrace),
  );
});

/// Provider for weekly nutrition statistics (last 7 days)
/// 
/// Returns a map of [DateTime] to [NutritionStats] for the past 7 days
final weeklyStatsProvider =
    FutureProvider<Map<DateTime, NutritionStats>>((ref) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return {};
  }

  try {
    // Get user profile for target values
    final profile = await ref.watch(userProfileProvider(user.id).future);

    // Get target values from profile or use defaults
    final targetCalories = profile?.targetCalories ?? 2000;
    final targetProtein = profile != null
        ? (profile.targetCalories * 0.30) / 4 // 30% of calories from protein
        : 150.0;
    final targetCarbs = profile != null
        ? (profile.targetCalories * 0.40) / 4 // 40% of calories from carbs
        : 200.0;
    final targetFat = profile != null
        ? (profile.targetCalories * 0.30) / 9 // 30% of calories from fat
        : 67.0;

    // Calculate date range (last 7 days including today)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sevenDaysAgo = today.subtract(const Duration(days: 6));

    // Fetch food logs for the past 7 days
    final foodLogs = await FoodLogService.instance.getFoodLogsByDateRange(
      user.id,
      sevenDaysAgo,
      today,
    );

    // Group logs by date and calculate stats
    final Map<DateTime, NutritionStats> weeklyStats = {};

    // Initialize all 7 days with zero values
    for (int i = 0; i < 7; i++) {
      final date = today.subtract(Duration(days: i));
      weeklyStats[date] = NutritionStats(
        totalCalories: 0,
        totalProtein: 0,
        totalCarbs: 0,
        totalFat: 0,
        targetCalories: targetCalories,
        targetProtein: targetProtein,
        targetCarbs: targetCarbs,
        targetFat: targetFat,
      );
    }

    // Calculate totals for each day
    for (final log in foodLogs) {
      final logDate = DateTime(
        log.loggedAt.year,
        log.loggedAt.month,
        log.loggedAt.day,
      );

      if (weeklyStats.containsKey(logDate)) {
        final currentStats = weeklyStats[logDate]!;
        weeklyStats[logDate] = NutritionStats(
          totalCalories: currentStats.totalCalories + log.calories,
          totalProtein: currentStats.totalProtein + log.protein,
          totalCarbs: currentStats.totalCarbs + log.carbs,
          totalFat: currentStats.totalFat + log.fat,
          targetCalories: targetCalories,
          targetProtein: targetProtein,
          targetCarbs: targetCarbs,
          targetFat: targetFat,
        );
      }
    }

    return weeklyStats;
  } catch (e) {
    throw Exception('Failed to load weekly stats: $e');
  }
});
