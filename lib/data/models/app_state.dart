import 'package:flutter/foundation.dart';
import 'app_settings.dart';
import 'azkar_entry.dart';
import 'daily_log.dart';
import 'dhikr_item.dart';

/// Root immutable application state.
/// Enforces strict zero-state defaults on fresh install.
@immutable
class AppState {
  final AppSettings settings;
  final List<DhikrItem> dhikrItems;
  final String activeDhikrId;
  final Map<String, DailyLog> dailyLogs;
  final AzkarProgress azkarProgress;
  final Set<String> bookmarks;
  final int currentTabIndex;

  const AppState({
    required this.settings,
    required this.dhikrItems,
    required this.activeDhikrId,
    required this.dailyLogs,
    required this.azkarProgress,
    required this.bookmarks,
    this.currentTabIndex = 0,
  });

  DhikrItem get activeDhikr {
    return dhikrItems.firstWhere(
      (item) => item.id == activeDhikrId,
      orElse: () => dhikrItems.first,
    );
  }

  /// Lifetime total across all logged calendar days. Strictly `0` on first launch.
  int get totalLifetimeDhikr {
    var total = 0;
    for (final log in dailyLogs.values) {
      total += log.totalCount;
    }
    return total;
  }

  /// Aggregated lifetime breakdown keyed by dhikr id or label.
  Map<String, int> get lifetimeBreakdown {
    final result = <String, int>{};
    for (final log in dailyLogs.values) {
      log.breakdownByDhikr.forEach((key, count) {
        if (count > 0) {
          result[key] = (result[key] ?? 0) + count;
        }
      });
    }
    return result;
  }

  AppState copyWith({
    AppSettings? settings,
    List<DhikrItem>? dhikrItems,
    String? activeDhikrId,
    Map<String, DailyLog>? dailyLogs,
    AzkarProgress? azkarProgress,
    Set<String>? bookmarks,
    int? currentTabIndex,
  }) {
    return AppState(
      settings: settings ?? this.settings,
      dhikrItems: dhikrItems ?? this.dhikrItems,
      activeDhikrId: activeDhikrId ?? this.activeDhikrId,
      dailyLogs: dailyLogs ?? this.dailyLogs,
      azkarProgress: azkarProgress ?? this.azkarProgress,
      bookmarks: bookmarks ?? this.bookmarks,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
    );
  }
}
