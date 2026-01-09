import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/enums/meal_type_enum.dart';
import '../../models/food_model.dart';
import '../../models/food_log_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/food_log_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/nutrition_stats_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/water_log_provider.dart';
import '../../router/route_names.dart';
import '../../utils/date_formatter.dart';

/// Home screen - Main dashboard for PlateMate
///
/// Displays user's daily nutrition summary, water intake, and food logs
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final userProfileAsync = user != null
        ? ref.watch(userProfileProvider(user.id))
        : const AsyncValue<void>.loading();
    final nutritionStatsAsync = ref.watch(dailyNutritionStatsProvider);
    final waterLogAsync = ref.watch(waterLogProvider);
    final foodLogsAsync = ref.watch(foodLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_l10n.appName),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(foodLogsProvider);
          ref.invalidate(waterLogProvider);
          ref.invalidate(dailyNutritionStatsProvider);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: AppDimensions.screenPaddingH,
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: AppDimensions.spacingMd),
                  // Header Section
                  _buildHeader(userProfileAsync),
                  const SizedBox(height: AppDimensions.spacingLg),
                  // Calorie Ring Chart
                  nutritionStatsAsync.when(
                    data: (stats) => _buildCalorieRing(stats),
                    loading: () => _buildLoadingCalorieRing(),
                    error: (error, stack) =>
                        _buildErrorWidget(_l10n.homeErrorLoadingStats),
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  // Nutrient Progress Bars
                  nutritionStatsAsync.when(
                    data: (stats) => _buildNutrientBars(stats),
                    loading: () => _buildLoadingNutrientBars(),
                    error: (error, stack) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  // Water Tracker
                  _buildWaterTracker(waterLogAsync),
                  const SizedBox(height: AppDimensions.spacingLg),
                  // Meal List Section
                  _buildMealListTitle(),
                  const SizedBox(height: AppDimensions.spacingMd),
                ]),
              ),
            ),
            SliverPadding(
              padding: AppDimensions.screenPaddingH,
              sliver: _buildMealListSliver(foodLogsAsync),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppDimensions.spacingXl),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<dynamic> userProfileAsync) {
    final locale = ref.watch(localeProvider);
    final greeting = DateFormatter.getGreeting(
      localeCode: locale.languageCode,
    );
    final dateStr = DateFormatter.formatDate(
      DateTime.now(),
      localeCode: locale.languageCode,
    );

    return userProfileAsync.when(
      data: (profile) {
        final name = profile?.name ?? _l10n.homeGenericUser;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: const TextStyle(
                fontSize: AppDimensions.fontH6,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXs),
            Text(
              name,
              style: const TextStyle(
                fontSize: AppDimensions.fontH4,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXs),
            Text(
              dateStr,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) =>
          Text('$greeting\n${_l10n.homeGenericUser}'),
    );
  }

  Widget _buildCalorieRing(stats) {
    final consumed = stats.totalCalories;
    final target = stats.targetCalories.toDouble();
    final isOver = stats.isOverCalories;
    final remaining = math.max(0, target - consumed);
    final over = math.max(0, consumed - target);
    final percentage = target <= 0 ? 0.0 : math.min(consumed / target, 1.0);
    final ringColor = isOver ? AppColors.error : AppColors.primary;
    final labelText = isOver
        ? _l10n.homeCalorieLabelOver
        : _l10n.homeCalorieLabelRemaining;
    final valueText = isOver ? over.toInt().toString() : remaining.toInt().toString();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final animatedValue = _animation.value * percentage;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 70,
                        startDegreeOffset: -90,
                        sections: [
                          PieChartSectionData(
                            value: animatedValue * 100,
                            color: ringColor,
                            radius: 25,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: (1 - animatedValue) * 100,
                            color: AppColors.divider,
                            radius: 25,
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            valueText,
                            style: TextStyle(
                              fontSize: AppDimensions.fontH3,
                              fontWeight: FontWeight.bold,
                              color: ringColor,
                            ),
                          ),
                          Text(
                            labelText,
                            style: TextStyle(
                              fontSize: AppDimensions.fontBodySm,
                              color: isOver
                                  ? ringColor
                                  : AppColors.textSecondary,
                              fontWeight:
                                  isOver ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Wrap(
              spacing: AppDimensions.spacingSm,
              runSpacing: AppDimensions.spacingSm,
              alignment: WrapAlignment.center,
              children: [
                _buildCalorieInfoChip(
                  label: _l10n.homeCalorieConsumed,
                  value: '${consumed.toInt()} ${_l10n.unitCal}',
                  color: ringColor,
                ),
                _buildCalorieInfoChip(
                  label: _l10n.homeCalorieTarget,
                  value: '${target.toInt()} ${_l10n.unitCal}',
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            if (isOver) ...[
              const SizedBox(height: AppDimensions.spacingSm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingMd,
                  vertical: AppDimensions.spacingSm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.12),
                  borderRadius: AppDimensions.borderRadiusLg,
                  border: Border.all(
                    color: AppColors.error.withOpacity(0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: AppDimensions.iconSm,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Text(
                      _l10n.homeCalorieOverAmount(over.toInt()),
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodySm,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCalorieInfoChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: AppDimensions.borderRadiusLg,
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: AppDimensions.fontCaption,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            value,
            style: TextStyle(
              fontSize: AppDimensions.fontBodyLg,
              fontWeight: FontWeight.w600,
              color: color == AppColors.textSecondary
                  ? AppColors.textPrimary
                  : color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCalorieRing() {
    return const Center(
      child: SizedBox(
        width: 200,
        height: 200,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildNutrientBars(stats) {
    return Column(
      children: [
        _buildNutrientBar(
          label: _l10n.labelProtein,
          current: stats.totalProtein,
          target: stats.targetProtein,
          color: AppColors.primary,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        _buildNutrientBar(
          label: _l10n.labelCarbsShort,
          current: stats.totalCarbs,
          target: stats.targetCarbs,
          color: AppColors.secondary,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        _buildNutrientBar(
          label: _l10n.labelFat,
          current: stats.totalFat,
          target: stats.targetFat,
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildNutrientBar({
    required String label,
    required double current,
    required double target,
    required Color color,
  }) {
    final percentage = math.min(current / target, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${current.toInt()}${_l10n.unitGram} / ${target.toInt()}${_l10n.unitGram}',
              style: const TextStyle(
                fontSize: AppDimensions.fontBodySm,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: AppColors.divider,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildLoadingNutrientBars() {
    return Column(
      children: [
        _buildNutrientBar(
          label: _l10n.labelProtein,
          current: 0,
          target: 150,
          color: AppColors.primary,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        _buildNutrientBar(
          label: _l10n.labelCarbsShort,
          current: 0,
          target: 200,
          color: AppColors.secondary,
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        _buildNutrientBar(
          label: _l10n.labelFat,
          current: 0,
          target: 67,
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildWaterTracker(AsyncValue<dynamic> waterLogAsync) {
    return waterLogAsync.when(
      data: (waterLog) {
        final glasses = waterLog?.glasses ?? 0;
        const targetGlasses = 8;

        return Card(
          elevation: AppDimensions.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusLg,
          ),
          child: Padding(
            padding: AppDimensions.cardPaddingInsets,
            child: Row(
              children: [
                const Icon(
                  Icons.water_drop,
                  size: AppDimensions.iconLg,
                  color: AppColors.info,
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _l10n.homeWaterTitle,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        _l10n.homeWaterCount(glasses, targetGlasses),
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodySm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: glasses > 0
                      ? () async {
                          HapticFeedback.lightImpact();
                          final success = await ref
                                .read(waterLogControllerProvider.notifier)
                                .removeGlass(l10n: _l10n);

                          if (!success && mounted) {
                            final error =
                                ref.read(waterLogControllerProvider).error;
                            _showSnackBar(
                              error ?? _l10n.homeWaterDecreaseError,
                              isError: true,
                            );
                          }
                        }
                      : null,
                  color: AppColors.error,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    final success = await ref
                        .read(waterLogControllerProvider.notifier)
                        .addGlass(l10n: _l10n);
                    
                    if (!success && mounted) {
                      final error =
                          ref.read(waterLogControllerProvider).error;
                      _showSnackBar(
                        error ?? _l10n.homeWaterIncreaseError,
                        isError: true,
                      );
                    }
                  },
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Card(
        child: Padding(
          padding: AppDimensions.cardPaddingInsets,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildMealListTitle() {
    return Text(
      _l10n.homeMealsToday,
      style: const TextStyle(
        fontSize: AppDimensions.fontH5,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMealListSliver(AsyncValue<List<FoodLog>> foodLogsAsync) {
    return foodLogsAsync.when(
      data: (foodLogs) {
        if (foodLogs.isEmpty) {
          return SliverToBoxAdapter(child: _buildEmptyState());
        }

        final entries = _buildMealEntries(foodLogs);
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final entry = entries[index];
              switch (entry.type) {
                case _MealListEntryType.header:
                  return _buildMealGroupHeader(entry.mealType!);
                case _MealListEntryType.item:
                  return _buildFoodLogItem(entry.log!);
                case _MealListEntryType.empty:
                  return _buildMealEmptyItem();
                case _MealListEntryType.spacer:
                  return SizedBox(height: entry.spacerHeight ?? 0);
              }
            },
            childCount: entries.length,
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(AppDimensions.spacingXl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) =>
          SliverToBoxAdapter(
            child: _buildErrorWidget(_l10n.homeErrorLoadingFoodLogs),
          ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          children: [
            Icon(
              Icons.restaurant,
              size: AppDimensions.iconXxl,
              color: AppColors.textHint,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              _l10n.homeNoMealsToday,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_MealListEntry> _buildMealEntries(List<FoodLog> foodLogs) {
    final Map<MealType, List<FoodLog>> groupedLogs = {};
    for (final mealType in MealType.values) {
      groupedLogs[mealType] = [];
    }

    for (final log in foodLogs) {
      groupedLogs[log.mealType]?.add(log);
    }

    final entries = <_MealListEntry>[];
    for (var i = 0; i < MealType.values.length; i++) {
      final mealType = MealType.values[i];
      final logs = groupedLogs[mealType] ?? [];

      entries.add(_MealListEntry.header(mealType));
      entries.add(const _MealListEntry.spacer(AppDimensions.spacingSm));

      if (logs.isEmpty) {
        entries.add(_MealListEntry.empty(mealType));
      } else {
        for (final log in logs) {
          entries.add(_MealListEntry.item(log));
        }
      }

      if (i < MealType.values.length - 1) {
        entries.add(const _MealListEntry.spacer(AppDimensions.spacingMd));
      }
    }

    return entries;
  }

  Widget _buildMealGroupHeader(MealType mealType) {
    return Row(
      children: [
        Icon(
          mealType.icon,
          size: AppDimensions.iconMd,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppDimensions.spacingSm),
        Text(
          mealType.label(_l10n),
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyLg,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildMealEmptyItem() {
    return const Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppDimensions.spacingSm,
        horizontal: AppDimensions.spacingMd,
      ),
      child: Text(
        '-',
        style: TextStyle(
          fontSize: AppDimensions.fontBodySm,
          color: AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildFoodLogItem(FoodLog log) {
    final food = Food(
      id: log.id,
      name: log.foodName,
      calories: log.calories,
      protein: log.protein,
      carbs: log.carbs,
      fat: log.fat,
      servingSize: log.servingSize,
    );

    return Dismissible(
      key: Key(log.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimensions.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        child: const Icon(
          Icons.delete,
          color: AppColors.textWhite,
        ),
      ),
      onDismissed: (direction) async {
        await ref.read(foodLogControllerProvider.notifier).deleteFoodLog(log.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLg,
        ),
        child: InkWell(
          onTap: () =>
              context.push(RouteNames.getFoodDetailRoute(log.id), extra: food),
          borderRadius: AppDimensions.borderRadiusLg,
          child: Padding(
            padding: AppDimensions.cardPaddingInsets,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.foodName,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyMd,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        log.servingSize,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodySm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${log.calories.toInt()} ${_l10n.unitCal}',
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyMd,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        child: Text(
          message,
          style: const TextStyle(
            color: AppColors.error,
            fontSize: AppDimensions.fontBodyMd,
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

enum _MealListEntryType { header, item, empty, spacer }

class _MealListEntry {
  final _MealListEntryType type;
  final MealType? mealType;
  final FoodLog? log;
  final double? spacerHeight;

  const _MealListEntry._({
    required this.type,
    this.mealType,
    this.log,
    this.spacerHeight,
  });

  const _MealListEntry.header(MealType mealType)
      : this._(type: _MealListEntryType.header, mealType: mealType);

  const _MealListEntry.item(FoodLog log)
      : this._(type: _MealListEntryType.item, log: log);

  const _MealListEntry.empty(MealType mealType)
      : this._(type: _MealListEntryType.empty, mealType: mealType);

  const _MealListEntry.spacer(double height)
      : this._(type: _MealListEntryType.spacer, spacerHeight: height);
}
