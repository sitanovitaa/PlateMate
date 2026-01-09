import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/bmi_model.dart';
import '../../models/nutrition_stats_model.dart';
import '../../models/water_log_model.dart';
import '../../models/weight_log_model.dart';
import '../../providers/analytics_range_provider.dart';
import '../../providers/analytics_stats_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/premium_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/weight_log_provider.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_dialog.dart';
import '../../widgets/nutrient_bar.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_l10n.analyticsTitle),
          bottom: TabBar(
            indicatorColor: AppColors.textWhite,
            labelColor: AppColors.textWhite,
            unselectedLabelColor: AppColors.textWhite.withValues(alpha: 0.7),
            tabs: [
              Tab(text: _l10n.analyticsTabSummary),
              Tab(text: _l10n.analyticsTabTrends),
              Tab(text: _l10n.analyticsTabInsights),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildSummaryTab(),
            _buildTrendsTab(),
            _buildInsightsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryTab() {
    final statsAsync = ref.watch(nutritionStatsRangeProvider);
    final waterAsync = ref.watch(waterLogsRangeProvider);
    final weightAsync = ref.watch(weightLogsRangeProvider);
    final profileAsync = _watchProfile();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(nutritionStatsRangeProvider);
        ref.invalidate(waterLogsRangeProvider);
        ref.invalidate(weightLogsRangeProvider);
      },
      child: ListView(
        padding: AppDimensions.screenPadding,
        children: [
          _buildRangeSelector(),
          const SizedBox(height: AppDimensions.spacingLg),
          statsAsync.when(
            data: (stats) => _buildCaloriesSummary(stats),
            loading: () => _buildLoadingCard(),
            error: (error, stack) =>
                ErrorEmptyState(message: _l10n.errorGeneral),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          statsAsync.when(
            data: (stats) => _buildMacroSummary(stats),
            loading: () => _buildLoadingCard(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          waterAsync.when(
            data: (logs) => _buildWaterSummary(statsAsync, logs),
            loading: () => _buildLoadingCard(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          weightAsync.when(
            data: (logs) => _buildWeightSummary(logs, profileAsync),
            loading: () => _buildLoadingCard(),
            error: (error, stack) =>
                ErrorEmptyState(message: _l10n.errorGeneral),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          weightAsync.when(
            data: (logs) => _buildRecentWeightLogs(logs),
            loading: () => _buildLoadingCard(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppDimensions.spacingXl),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    final statsAsync = ref.watch(nutritionStatsRangeProvider);
    final weightAsync = ref.watch(weightLogsRangeProvider);
    final profileAsync = _watchProfile();

    return ListView(
      padding: AppDimensions.screenPadding,
      children: [
        _buildRangeSelector(),
        const SizedBox(height: AppDimensions.spacingLg),
        statsAsync.when(
          data: (stats) => _buildCaloriesTrend(stats),
          loading: () => _buildLoadingCard(),
          error: (error, stack) => ErrorEmptyState(message: _l10n.errorGeneral),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        statsAsync.when(
          data: (stats) => _buildMacroTrend(stats),
          loading: () => _buildLoadingCard(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        weightAsync.when(
          data: (logs) => _buildWeightTrend(logs),
          loading: () => _buildLoadingCard(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        const SizedBox(height: AppDimensions.spacingLg),
        weightAsync.when(
          data: (logs) => _buildBmiTrend(logs, profileAsync),
          loading: () => _buildLoadingCard(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        const SizedBox(height: AppDimensions.spacingXl),
      ],
    );
  }

  Widget _buildInsightsTab() {
    final statsAsync = ref.watch(nutritionStatsRangeProvider);
    final waterAsync = ref.watch(waterLogsRangeProvider);
    final weightAsync = ref.watch(weightLogsRangeProvider);

    if (statsAsync.isLoading || waterAsync.isLoading || weightAsync.isLoading) {
      return ListView(
        padding: AppDimensions.screenPadding,
        children: [
          _buildRangeSelector(),
          const SizedBox(height: AppDimensions.spacingLg),
          _buildLoadingCard(),
        ],
      );
    }

    if (statsAsync.hasError) {
      return ErrorEmptyState(message: _l10n.errorGeneral);
    }

    // Check premium status
    final isPremiumEnabled = ref.watch(mockIsPremiumProvider);

    // Premium gate for insights
    if (!isPremiumEnabled) {
      return ListView(
        padding: AppDimensions.screenPadding,
        children: [
          _buildRangeSelector(),
          const SizedBox(height: AppDimensions.spacingLg),
          EmptyState(
            icon: Icons.lock_outlined,
            title: 'Analitik Canggih Terkunci',
            subtitle:
                'Upgrade ke Premium untuk akses wawasan kesehatan mendetail, tren grafik, dan statistik lanjutan.',
            actionText: 'Upgrade Sekarang',
            onAction: () {
              Navigator.of(context).pushNamed('premium');
            },
          ),
        ],
      );
    }

    final stats = statsAsync.value ?? {};
    final waterLogs = waterAsync.value ?? [];
    final weightLogs = weightAsync.value ?? [];
    final insights = _buildInsights(stats, waterLogs, weightLogs);

    if (insights.isEmpty) {
      return ListView(
        padding: AppDimensions.screenPadding,
        children: [
          _buildRangeSelector(),
          const SizedBox(height: AppDimensions.spacingLg),
          EmptyState(
            icon: Icons.insights_outlined,
            title: _l10n.emptyNoInsights,
            subtitle: _l10n.emptyHistorySubtitle,
          ),
        ],
      );
    }

    return ListView(
      padding: AppDimensions.screenPadding,
      children: [
        _buildRangeSelector(),
        const SizedBox(height: AppDimensions.spacingLg),
        Text(
          _l10n.analyticsInsightsTitle,
          style: const TextStyle(
            fontSize: AppDimensions.fontH6,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        ...insights.map(_buildInsightCard),
      ],
    );
  }

  Widget _buildRangeSelector() {
    final range = ref.watch(analyticsRangeProvider);
    final isPremium = ref.watch(premiumControllerProvider).isPremium;
    return Wrap(
      spacing: AppDimensions.spacingSm,
      children: AnalyticsRange.values.map((item) {
        final isSelected = item == range;
        final isLocked = !isPremium && item != AnalyticsRange.week;
        final labelColor = isLocked
            ? AppColors.textDisabled
            : isSelected
            ? AppColors.textWhite
            : AppColors.textSecondary;
        return ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.label(_l10n),
                style: TextStyle(
                  color: labelColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (isLocked) ...[
                const SizedBox(width: 4),
                Icon(Icons.lock, size: 14, color: labelColor),
              ],
            ],
          ),
          selected: isSelected,
          onSelected: isLocked
              ? null
              : (_) => ref.read(analyticsRangeProvider.notifier).state = item,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surfaceLight,
        );
      }).toList(),
    );
  }

  Widget _buildCaloriesSummary(Map<DateTime, NutritionStats> statsByDate) {
    final summary = _calculateSummary(statsByDate);
    if (summary.days == 0) {
      return _buildEmptyCard(
        title: _l10n.analyticsCaloriesTitle,
        subtitle: _l10n.emptyNoHistory,
      );
    }

    final progress = summary.targetCalories > 0
        ? (summary.avgCalories / summary.targetCalories).clamp(0.0, 1.0)
        : 0.0;

    return _buildCard(
      title: _l10n.analyticsCaloriesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow(
            _l10n.analyticsAvgCalories,
            '${summary.avgCalories.toStringAsFixed(0)} ${_l10n.unitCal}',
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? AppColors.error : AppColors.primary,
            ),
            borderRadius: AppDimensions.borderRadiusSm,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.analyticsTargetCalories(
              summary.targetCalories.toStringAsFixed(0),
            ),
            style: const TextStyle(
              fontSize: AppDimensions.fontBodySm,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroSummary(Map<DateTime, NutritionStats> statsByDate) {
    final summary = _calculateSummary(statsByDate);
    if (summary.days == 0) {
      return const SizedBox.shrink();
    }

    return _buildCard(
      title: _l10n.analyticsMacroTitle,
      child: Column(
        children: [
          NutrientBar(
            label: _l10n.labelProtein,
            current: summary.avgProtein,
            target: summary.targetProtein,
            unit: _l10n.unitGram,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          NutrientBar(
            label: _l10n.labelCarbs,
            current: summary.avgCarbs,
            target: summary.targetCarbs,
            unit: _l10n.unitGram,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          NutrientBar(
            label: _l10n.labelFat,
            current: summary.avgFat,
            target: summary.targetFat,
            unit: _l10n.unitGram,
          ),
        ],
      ),
    );
  }

  Widget _buildWaterSummary(
    AsyncValue<Map<DateTime, NutritionStats>> statsAsync,
    List<WaterLog> waterLogs,
  ) {
    final days = statsAsync.value?.length ?? 0;
    if (days == 0) {
      return const SizedBox.shrink();
    }

    final totalGlasses = waterLogs.fold<int>(
      0,
      (sum, log) => sum + log.glasses,
    );
    final avgGlasses = totalGlasses / days;
    const targetGlasses = 8;
    final progress = (avgGlasses / targetGlasses).clamp(0.0, 1.0);

    return _buildCard(
      title: _l10n.analyticsWaterTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow(
            _l10n.analyticsAvgWater,
            '${avgGlasses.toStringAsFixed(1)} ${_l10n.unitGlass}',
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.info),
            borderRadius: AppDimensions.borderRadiusSm,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.analyticsTargetWater(targetGlasses.toString()),
            style: const TextStyle(
              fontSize: AppDimensions.fontBodySm,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightSummary(
    List<WeightLog> weightLogs,
    AsyncValue profileAsync,
  ) {
    if (weightLogs.isEmpty) {
      return _buildEmptyCard(
        title: _l10n.analyticsWeightTitle,
        subtitle: _l10n.analyticsNoWeightLogsSubtitle,
        actionText: _l10n.analyticsAddWeight,
        onAction: _showWeightLogDialog,
      );
    }

    final sorted = List<WeightLog>.from(weightLogs)
      ..sort((a, b) => a.logDate.compareTo(b.logDate));
    final latest = sorted.last;
    final previous = sorted.length > 1 ? sorted[sorted.length - 2] : null;
    final change = previous == null ? 0.0 : latest.weightKg - previous.weightKg;
    final heightCm = profileAsync.valueOrNull?.height;
    final bmiResult = heightCm == null
        ? null
        : BMIResult.calculate(latest.weightKg, heightCm);

    return _buildCard(
      title: _l10n.analyticsWeightTitle,
      action: TextButton(
        onPressed: _showWeightLogDialog,
        child: Text(_l10n.analyticsAddWeight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow(
            _l10n.analyticsLatestWeight,
            '${latest.weightKg.toStringAsFixed(1)} ${_l10n.unitKg}',
          ),
          if (bmiResult != null) ...[
            const SizedBox(height: AppDimensions.spacingSm),
            _buildValueRow(
              _l10n.analyticsLatestBmi,
              '${bmiResult.value.toStringAsFixed(1)} (${bmiResult.label(_l10n)})',
              valueColor: bmiResult.color,
            ),
          ],
          const SizedBox(height: AppDimensions.spacingSm),
          _buildValueRow(
            _l10n.analyticsWeightChange,
            _formatWeightChange(change),
            valueColor: change >= 0 ? AppColors.error : AppColors.success,
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            DateFormatter.formatDate(
              latest.logDate,
              localeCode: Localizations.localeOf(context).languageCode,
            ),
            style: const TextStyle(
              fontSize: AppDimensions.fontBodySm,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentWeightLogs(List<WeightLog> weightLogs) {
    if (weightLogs.isEmpty) {
      return const SizedBox.shrink();
    }

    final sorted = List<WeightLog>.from(weightLogs)
      ..sort((a, b) => b.logDate.compareTo(a.logDate));
    final recentLogs = sorted.take(5).toList();

    return _buildCard(
      title: _l10n.analyticsRecentWeights,
      child: Column(
        children: recentLogs.map((log) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spacingSm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormatter.formatDate(
                      log.logDate,
                      localeCode: Localizations.localeOf(context).languageCode,
                    ),
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${log.weightKg.toStringAsFixed(1)} ${_l10n.unitKg}',
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyMd,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                IconButton(
                  icon: const Icon(Icons.edit, size: AppDimensions.iconSm),
                  onPressed: () => _showWeightLogDialog(existing: log),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: AppDimensions.iconSm,
                    color: AppColors.error,
                  ),
                  onPressed: () => _confirmDeleteWeightLog(log),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCaloriesTrend(Map<DateTime, NutritionStats> statsByDate) {
    final points = _mapStatsToPoints(
      statsByDate,
      (stats) => stats.totalCalories,
    );
    return _buildChartCard(
      title: _l10n.trendCaloriesTitle,
      child: _buildLineChart(points, color: AppColors.primary),
    );
  }

  Widget _buildMacroTrend(Map<DateTime, NutritionStats> statsByDate) {
    final protein = _mapStatsToPoints(statsByDate, (s) => s.totalProtein);
    final carbs = _mapStatsToPoints(statsByDate, (s) => s.totalCarbs);
    final fat = _mapStatsToPoints(statsByDate, (s) => s.totalFat);

    return _buildChartCard(
      title: _l10n.trendMacroTitle,
      child: Column(
        children: [
          _buildMultiLineChart([
            _LineSeries(
              label: _l10n.labelProtein,
              color: AppColors.error,
              points: protein,
            ),
            _LineSeries(
              label: _l10n.labelCarbs,
              color: AppColors.warning,
              points: carbs,
            ),
            _LineSeries(
              label: _l10n.labelFat,
              color: AppColors.info,
              points: fat,
            ),
          ]),
          const SizedBox(height: AppDimensions.spacingSm),
          Wrap(
            spacing: AppDimensions.spacingMd,
            children: [
              _buildLegendItem(AppColors.error, _l10n.labelProtein),
              _buildLegendItem(AppColors.warning, _l10n.labelCarbs),
              _buildLegendItem(AppColors.info, _l10n.labelFat),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightTrend(List<WeightLog> weightLogs) {
    if (weightLogs.isEmpty) {
      return _buildEmptyCard(
        title: _l10n.trendWeightTitle,
        subtitle: _l10n.analyticsNoWeightLogsSubtitle,
        actionText: _l10n.analyticsAddWeight,
        onAction: _showWeightLogDialog,
      );
    }

    final points = _mapWeightToPoints(weightLogs, (log) => log.weightKg);
    return _buildChartCard(
      title: _l10n.trendWeightTitle,
      child: _buildLineChart(points, color: AppColors.secondary),
    );
  }

  Widget _buildBmiTrend(List<WeightLog> weightLogs, AsyncValue profileAsync) {
    if (weightLogs.isEmpty) {
      return const SizedBox.shrink();
    }

    final heightCm = profileAsync.valueOrNull?.height;
    if (heightCm == null) {
      return _buildEmptyCard(
        title: _l10n.trendBmiTitle,
        subtitle: _l10n.errorInvalidInput,
      );
    }

    final points = _mapWeightToPoints(weightLogs, (log) {
      return log.bmi(heightCm) ?? 0.0;
    });

    return _buildChartCard(
      title: _l10n.trendBmiTitle,
      child: _buildLineChart(points, color: AppColors.primary, minY: 10),
    );
  }

  Widget _buildLineChart(
    _ChartPoints points, {
    required Color color,
    double? minY,
  }) {
    if (points.spots.isEmpty) {
      return EmptyState(
        icon: Icons.show_chart,
        title: _l10n.emptyNoHistory,
        subtitle: _l10n.emptyHistorySubtitle,
        compact: true,
      );
    }

    final maxY = _maxValue(points.spots);
    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: minY ?? 0,
          maxY: (maxY * 1.2).clamp(1, double.infinity),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY <= 0 ? 1 : maxY / 4,
          ),
          titlesData: _buildChartTitles(points.dates, maxY: maxY),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: points.spots,
              isCurved: true,
              barWidth: 3,
              color: color,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMultiLineChart(List<_LineSeries> series) {
    if (series.isEmpty || series.first.points.spots.isEmpty) {
      return EmptyState(
        icon: Icons.show_chart,
        title: _l10n.emptyNoHistory,
        subtitle: _l10n.emptyHistorySubtitle,
        compact: true,
      );
    }

    final maxY = series
        .expand((item) => item.points.spots)
        .map((spot) => spot.y)
        .fold<double>(0, (prev, value) => value > prev ? value : prev);

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: (maxY * 1.2).clamp(1, double.infinity),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY <= 0 ? 1 : maxY / 4,
          ),
          titlesData: _buildChartTitles(series.first.points.dates, maxY: maxY),
          borderData: FlBorderData(show: false),
          lineBarsData: series.map((item) {
            return LineChartBarData(
              spots: item.points.spots,
              isCurved: true,
              barWidth: 2.5,
              color: item.color,
              dotData: const FlDotData(show: false),
            );
          }).toList(),
        ),
      ),
    );
  }

  FlTitlesData _buildChartTitles(List<DateTime> dates, {required double maxY}) {
    final interval = _chartInterval(maxY);
    final reservedSize = _chartReservedSize(maxY);
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: reservedSize,
          interval: interval,
          getTitlesWidget: (value, meta) {
            return SideTitleWidget(
              axisSide: meta.axisSide,
              space: 4,
              child: Text(
                _formatYAxisValue(value),
                style: const TextStyle(
                  fontSize: AppDimensions.fontCaption,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= dates.length) {
              return const SizedBox.shrink();
            }

            final showIndex = _chartLabelIndexes(dates.length);
            if (!showIndex.contains(index)) {
              return const SizedBox.shrink();
            }

            final date = dates[index];
            final label = _formatChartDate(date);
            final alignment = index == 0
                ? Alignment.centerLeft
                : index == dates.length - 1
                ? Alignment.centerRight
                : Alignment.center;
            return SideTitleWidget(
              axisSide: meta.axisSide,
              space: 6,
              fitInside: SideTitleFitInsideData.fromTitleMeta(
                meta,
                distanceFromEdge: 2,
              ),
              child: SizedBox(
                width: 38,
                child: Align(
                  alignment: alignment,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontCaption,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatChartDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  double _chartInterval(double maxY) {
    if (maxY <= 0) {
      return 1;
    }
    if (maxY <= 10) {
      return 2;
    }
    if (maxY <= 25) {
      return 5;
    }
    if (maxY <= 50) {
      return 10;
    }
    if (maxY <= 100) {
      return 20;
    }
    if (maxY <= 200) {
      return 50;
    }
    if (maxY <= 500) {
      return 100;
    }
    if (maxY <= 1000) {
      return 200;
    }
    if (maxY <= 2000) {
      return 500;
    }
    return 1000;
  }

  double _chartReservedSize(double maxY) {
    if (maxY >= 1000) {
      return 32;
    }
    if (maxY >= 100) {
      return 30;
    }
    if (maxY >= 10) {
      return 28;
    }
    return 26;
  }

  String _formatYAxisValue(double value) {
    final absValue = value.abs();
    if (absValue >= 1000) {
      final compact = absValue >= 10000
          ? (value / 1000).toStringAsFixed(0)
          : (value / 1000).toStringAsFixed(1);
      return '${compact}k';
    }
    if (value == value.roundToDouble() || absValue >= 100) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  Set<int> _chartLabelIndexes(int length) {
    if (length <= 1) {
      return {0};
    }
    final mid = (length / 2).floor();
    return {0, mid, length - 1};
  }

  Widget _buildChartCard({required String title, required Widget child}) {
    return _buildCard(title: title, child: child);
  }

  Widget _buildCard({
    required String title,
    required Widget child,
    Widget? action,
  }) {
    return Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(borderRadius: AppDimensions.borderRadiusLg),
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyLg,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (action != null) action,
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(borderRadius: AppDimensions.borderRadiusLg),
      child: const Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildEmptyCard({
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return _buildCard(
      title: title,
      child: EmptyState(
        icon: Icons.history,
        title: subtitle,
        subtitle: null,
        actionText: actionText,
        onAction: onAction,
        compact: true,
      ),
    );
  }

  Widget _buildValueRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodySm,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  List<_InsightItem> _buildInsights(
    Map<DateTime, NutritionStats> statsByDate,
    List<WaterLog> waterLogs,
    List<WeightLog> weightLogs,
  ) {
    final summary = _calculateSummary(statsByDate);
    final insights = <_InsightItem>[];

    if (summary.days == 0) {
      return insights;
    }

    final avgCalories = summary.avgCalories;
    if (avgCalories > summary.targetCalories * 1.1) {
      insights.add(
        _InsightItem(
          icon: Icons.local_fire_department,
          color: AppColors.error,
          title: _l10n.insightCaloriesOverTitle,
          description: _l10n.insightCaloriesOverDesc(
            avgCalories.toStringAsFixed(0),
          ),
        ),
      );
    } else if (avgCalories < summary.targetCalories * 0.8) {
      insights.add(
        _InsightItem(
          icon: Icons.local_fire_department_outlined,
          color: AppColors.info,
          title: _l10n.insightCaloriesUnderTitle,
          description: _l10n.insightCaloriesUnderDesc(
            avgCalories.toStringAsFixed(0),
          ),
        ),
      );
    }

    if (summary.avgProtein < summary.targetProtein * 0.7) {
      insights.add(
        _InsightItem(
          icon: Icons.fitness_center,
          color: AppColors.warning,
          title: _l10n.insightProteinLowTitle,
          description: _l10n.insightProteinLowDesc(
            summary.avgProtein.toStringAsFixed(0),
          ),
        ),
      );
    }

    final totalGlasses = waterLogs.fold<int>(
      0,
      (sum, log) => sum + log.glasses,
    );
    final avgGlasses = totalGlasses / summary.days;
    if (avgGlasses < 6) {
      insights.add(
        _InsightItem(
          icon: Icons.water_drop_outlined,
          color: AppColors.info,
          title: _l10n.insightWaterLowTitle,
          description: _l10n.insightWaterLowDesc(avgGlasses.toStringAsFixed(1)),
        ),
      );
    }

    if (weightLogs.length >= 2) {
      final sorted = List<WeightLog>.from(weightLogs)
        ..sort((a, b) => a.logDate.compareTo(b.logDate));
      final first = sorted.first;
      final last = sorted.last;
      final diff = last.weightKg - first.weightKg;
      if (diff >= 0.5) {
        insights.add(
          _InsightItem(
            icon: Icons.trending_up,
            color: AppColors.error,
            title: _l10n.insightWeightUpTitle,
            description: _l10n.insightWeightUpDesc(diff.toStringAsFixed(1)),
          ),
        );
      } else if (diff <= -0.5) {
        insights.add(
          _InsightItem(
            icon: Icons.trending_down,
            color: AppColors.success,
            title: _l10n.insightWeightDownTitle,
            description: _l10n.insightWeightDownDesc(
              diff.abs().toStringAsFixed(1),
            ),
          ),
        );
      }
    }

    return insights;
  }

  Widget _buildInsightCard(_InsightItem item) {
    return Card(
      elevation: AppDimensions.cardElevation,
      shape: RoundedRectangleBorder(borderRadius: AppDimensions.borderRadiusLg),
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      child: Padding(
        padding: AppDimensions.cardPaddingInsets,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingSm),
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: item.color),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodySm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _SummaryStats _calculateSummary(Map<DateTime, NutritionStats> statsByDate) {
    if (statsByDate.isEmpty) {
      return const _SummaryStats.empty();
    }

    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    int days = statsByDate.length;

    for (final stats in statsByDate.values) {
      totalCalories += stats.totalCalories;
      totalProtein += stats.totalProtein;
      totalCarbs += stats.totalCarbs;
      totalFat += stats.totalFat;
    }

    final sample = statsByDate.values.first;
    return _SummaryStats(
      days: days,
      avgCalories: totalCalories / days,
      avgProtein: totalProtein / days,
      avgCarbs: totalCarbs / days,
      avgFat: totalFat / days,
      targetCalories: sample.targetCalories.toDouble(),
      targetProtein: sample.targetProtein,
      targetCarbs: sample.targetCarbs,
      targetFat: sample.targetFat,
    );
  }

  _ChartPoints _mapStatsToPoints(
    Map<DateTime, NutritionStats> statsByDate,
    double Function(NutritionStats) selector,
  ) {
    final dates = statsByDate.keys.toList()..sort();
    final spots = <FlSpot>[];
    for (var i = 0; i < dates.length; i++) {
      final stats = statsByDate[dates[i]];
      if (stats == null) continue;
      spots.add(FlSpot(i.toDouble(), selector(stats)));
    }
    return _ChartPoints(dates: dates, spots: spots);
  }

  _ChartPoints _mapWeightToPoints(
    List<WeightLog> logs,
    double Function(WeightLog) selector,
  ) {
    final dates = logs.map((log) => log.logDate).toList()..sort();
    final sorted = List<WeightLog>.from(logs)
      ..sort((a, b) => a.logDate.compareTo(b.logDate));
    final spots = <FlSpot>[];
    for (var i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), selector(sorted[i])));
    }
    return _ChartPoints(dates: dates, spots: spots);
  }

  double _maxValue(List<FlSpot> spots) {
    if (spots.isEmpty) {
      return 0;
    }
    return spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);
  }

  String _formatWeightChange(double change) {
    if (change == 0) {
      return _l10n.analyticsWeightNoChange;
    }
    final sign = change > 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(1)} ${_l10n.unitKg}';
  }

  AsyncValue _watchProfile() {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const AsyncValue.loading();
    }
    return ref.watch(userProfileProvider(user.id));
  }

  Future<void> _showWeightLogDialog({WeightLog? existing}) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      return;
    }

    final profile = ref.read(userProfileProvider(user.id)).valueOrNull;
    final controller = TextEditingController(
      text: existing?.weightKg.toStringAsFixed(1),
    );
    final notesController = TextEditingController(text: existing?.notes ?? '');
    DateTime selectedDate = existing?.logDate ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? _l10n.weightLogAddTitle
                    : _l10n.weightLogEditTitle,
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _l10n.weightLogInputLabel,
                        suffixText: _l10n.unitKg,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return _l10n.errorFieldRequired;
                        }
                        final weight = double.tryParse(value.trim());
                        if (weight == null) {
                          return _l10n.errorInvalidInput;
                        }
                        if (weight < 20 || weight > 300) {
                          return _l10n.weightLogInvalidRange(20, 300);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    TextFormField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: _l10n.weightLogNotesLabel,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _l10n.weightLogDateLabel(
                              DateFormatter.formatDate(
                                selectedDate,
                                localeCode: Localizations.localeOf(
                                  context,
                                ).languageCode,
                              ),
                            ),
                            style: const TextStyle(
                              fontSize: AppDimensions.fontBodySm,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                              initialDate: selectedDate,
                            );
                            if (picked != null) {
                              setState(() => selectedDate = picked);
                            }
                          },
                          child: Text(_l10n.weightLogPickDate),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(_l10n.btnCancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.pop(context, true);
                    }
                  },
                  child: Text(_l10n.btnSave),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true) return;

    final weight = double.parse(controller.text.trim());
    final now = DateTime.now();
    final notes = notesController.text.trim();
    final log = WeightLog(
      id: existing?.id ?? '',
      userId: user.id,
      weightKg: weight,
      logDate: DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      ),
      recordedAt: now,
      heightCmSnapshot: existing?.heightCmSnapshot ?? profile?.height,
      notes: notes.isEmpty ? null : notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final success = await ref
        .read(weightLogControllerProvider.notifier)
        .upsertWeightLog(log, l10n: _l10n);

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? _l10n.successSaved : _l10n.successUpdated,
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final error = ref.read(weightLogControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? _l10n.errorGeneral),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _confirmDeleteWeightLog(WeightLog log) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: _l10n.dialogConfirmation,
      message: _l10n.confirmDelete,
      confirmText: _l10n.btnDelete,
      cancelText: _l10n.btnCancel,
      isDangerous: true,
    );

    if (confirmed != true) return;

    final success = await ref
        .read(weightLogControllerProvider.notifier)
        .deleteWeightLog(log.id, l10n: _l10n);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_l10n.successDeleted),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final error = ref.read(weightLogControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? _l10n.errorGeneral),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

class _SummaryStats {
  final int days;
  final double avgCalories;
  final double avgProtein;
  final double avgCarbs;
  final double avgFat;
  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;

  const _SummaryStats({
    required this.days,
    required this.avgCalories,
    required this.avgProtein,
    required this.avgCarbs,
    required this.avgFat,
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFat,
  });

  const _SummaryStats.empty()
    : days = 0,
      avgCalories = 0,
      avgProtein = 0,
      avgCarbs = 0,
      avgFat = 0,
      targetCalories = 0,
      targetProtein = 0,
      targetCarbs = 0,
      targetFat = 0;
}

class _ChartPoints {
  final List<DateTime> dates;
  final List<FlSpot> spots;

  const _ChartPoints({required this.dates, required this.spots});
}

class _LineSeries {
  final String label;
  final Color color;
  final _ChartPoints points;

  const _LineSeries({
    required this.label,
    required this.color,
    required this.points,
  });
}

class _InsightItem {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _InsightItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}
