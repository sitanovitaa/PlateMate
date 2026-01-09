import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/food_log_model.dart';
import '../models/nutrition_stats_model.dart';
import '../models/water_log_model.dart';
import '../services/food_log_service.dart';
import '../services/water_log_service.dart';
import 'analytics_range_provider.dart';
import 'auth_provider.dart';
import 'user_profile_provider.dart';

/// Provider for food logs within the selected analytics range
final foodLogsRangeProvider = FutureProvider<List<FoodLog>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final range = ref.watch(analyticsRangeProvider);

  if (user == null) {
    return [];
  }

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  final start = end.subtract(Duration(days: range.days - 1));

  return FoodLogService.instance.getFoodLogsByDateRange(
    user.id,
    start,
    end,
  );
});

/// Provider for water logs within the selected analytics range
final waterLogsRangeProvider = FutureProvider<List<WaterLog>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final range = ref.watch(analyticsRangeProvider);

  if (user == null) {
    return [];
  }

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  final start = end.subtract(Duration(days: range.days - 1));

  return WaterLogService.instance.getWaterLogsByDateRange(
    user.id,
    start,
    end,
  );
});

/// Provider for nutrition stats map within the selected analytics range
final nutritionStatsRangeProvider =
    FutureProvider<Map<DateTime, NutritionStats>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final range = ref.watch(analyticsRangeProvider);

  if (user == null) {
    return {};
  }

  final profile = await ref.watch(userProfileProvider(user.id).future);
  final targetCalories = profile?.targetCalories ?? 2000;
  final targetProtein = profile != null
      ? (profile.targetCalories * 0.30) / 4
      : 150.0;
  final targetCarbs = profile != null
      ? (profile.targetCalories * 0.40) / 4
      : 200.0;
  final targetFat = profile != null
      ? (profile.targetCalories * 0.30) / 9
      : 67.0;

  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  final start = end.subtract(Duration(days: range.days - 1));

  final foodLogs = await FoodLogService.instance.getFoodLogsByDateRange(
    user.id,
    start,
    end,
  );

  final Map<DateTime, NutritionStats> statsByDate = {};
  for (int i = 0; i < range.days; i++) {
    final date = end.subtract(Duration(days: i));
    final day = DateTime(date.year, date.month, date.day);
    statsByDate[day] = NutritionStats(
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

  for (final log in foodLogs) {
    final logDate = DateTime(
      log.loggedAt.year,
      log.loggedAt.month,
      log.loggedAt.day,
    );
    final current = statsByDate[logDate];
    if (current == null) {
      continue;
    }

    statsByDate[logDate] = NutritionStats(
      totalCalories: current.totalCalories + log.calories,
      totalProtein: current.totalProtein + log.protein,
      totalCarbs: current.totalCarbs + log.carbs,
      totalFat: current.totalFat + log.fat,
      targetCalories: current.targetCalories,
      targetProtein: current.targetProtein,
      targetCarbs: current.targetCarbs,
      targetFat: current.targetFat,
    );
  }

  return statsByDate;
});
