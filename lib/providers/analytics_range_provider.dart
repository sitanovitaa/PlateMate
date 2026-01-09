import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:platemate/l10n/app_localizations.dart';

enum AnalyticsRange {
  week,
  month,
  quarter,
}

extension AnalyticsRangeX on AnalyticsRange {
  int get days {
    switch (this) {
      case AnalyticsRange.week:
        return 7;
      case AnalyticsRange.month:
        return 30;
      case AnalyticsRange.quarter:
        return 90;
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case AnalyticsRange.week:
        return l10n.range7Days;
      case AnalyticsRange.month:
        return l10n.range30Days;
      case AnalyticsRange.quarter:
        return l10n.range90Days;
    }
  }
}

final analyticsRangeProvider = StateProvider<AnalyticsRange>((ref) {
  return AnalyticsRange.week;
});
