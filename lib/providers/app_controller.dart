import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/default_dhikr.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/streak_engine.dart';
import '../data/models/app_settings.dart';
import '../data/models/app_state.dart';
import '../data/models/azkar_entry.dart';
import '../data/models/daily_log.dart';
import '../data/models/dhikr_item.dart';
import '../data/repositories/local_storage_repository.dart';

/// Overridden in `main()` after `SharedPreferences.getInstance()`.
final localStorageRepositoryProvider = Provider<LocalStorageRepository>((ref) {
  throw UnimplementedError(
    'localStorageRepositoryProvider must be overridden in main().',
  );
});

final appControllerProvider =
    StateNotifierProvider<AppController, AppState>((ref) {
  final repo = ref.watch(localStorageRepositoryProvider);
  return AppController(repo);
});

final streakSummaryProvider = Provider<StreakSummary>((ref) {
  final state = ref.watch(appControllerProvider);
  return StreakEngine.calculate(
    dailyLogs: state.dailyLogs,
    dailyGoal: state.settings.dailyGoal,
    now: DateTime.now(),
  );
});

/// Central state controller managing Tasbeeh, Azkar daily auto-reset,
/// streaks, bookmarks, custom dhikr items, and settings.
class AppController extends StateNotifier<AppState> {
  final LocalStorageRepository _repo;

  AppController(this._repo) : super(_repo.loadInitialState(DateTime.now()));

  /// Ensures Azkar progress resets automatically if the app crosses midnight.
  void ensureTodayAzkarProgress() {
    final todayKey = LocalDateUtils.dateKey(DateTime.now());
    if (state.azkarProgress.dateKey != todayKey) {
      final reset = AzkarProgress(dateKey: todayKey, counts: const {});
      state = state.copyWith(azkarProgress: reset);
      _repo.saveAzkarProgress(reset);
    }
  }

  void setTabIndex(int index) {
    if (index == state.currentTabIndex) return;
    state = state.copyWith(currentTabIndex: index);
  }

  void selectDhikr(String id) {
    if (state.activeDhikrId == id) return;
    state = state.copyWith(activeDhikrId: id);
    _repo.saveActiveDhikrId(id);
  }

  /// Increments the active Tasbeeh counter and logs it to today's local date.
  /// Returns `true` if this tap just reached the dhikr's configured target.
  bool incrementActiveDhikr() {
    final active = state.activeDhikr;
    final nextCount = active.currentSessionCount + 1;
    final justCompletedTarget =
        active.targetCount != null && nextCount == active.targetCount;

    final updatedItems = state.dhikrItems
        .map(
          (item) => item.id == active.id
              ? item.copyWith(currentSessionCount: nextCount)
              : item,
        )
        .toList();

    final todayKey = LocalDateUtils.dateKey(DateTime.now());
    final existingLog = state.dailyLogs[todayKey] ?? DailyLog(dateKey: todayKey);
    final updatedBreakdown = Map<String, int>.from(existingLog.breakdownByDhikr);
    updatedBreakdown[active.id] = (updatedBreakdown[active.id] ?? 0) + 1;

    final updatedLogs = Map<String, DailyLog>.from(state.dailyLogs);
    updatedLogs[todayKey] = existingLog.copyWith(
      totalCount: existingLog.totalCount + 1,
      breakdownByDhikr: updatedBreakdown,
    );

    state = state.copyWith(
      dhikrItems: updatedItems,
      dailyLogs: updatedLogs,
    );

    _repo.saveDhikrItems(updatedItems);
    _repo.saveDailyLogs(updatedLogs);
    return justCompletedTarget;
  }

  /// Decrements the active Tasbeeh counter by 1 (minimum 0) and adjusts today's log.
  void decrementActiveDhikr() {
    final active = state.activeDhikr;
    if (active.currentSessionCount <= 0) return;

    final updatedItems = state.dhikrItems
        .map(
          (item) => item.id == active.id
              ? item.copyWith(currentSessionCount: active.currentSessionCount - 1)
              : item,
        )
        .toList();

    final todayKey = LocalDateUtils.dateKey(DateTime.now());
    final existingLog = state.dailyLogs[todayKey];
    final updatedLogs = Map<String, DailyLog>.from(state.dailyLogs);

    if (existingLog != null && existingLog.totalCount > 0) {
      final updatedBreakdown =
          Map<String, int>.from(existingLog.breakdownByDhikr);
      final currentForDhikr = updatedBreakdown[active.id] ?? 0;
      if (currentForDhikr > 0) {
        if (currentForDhikr == 1) {
          updatedBreakdown.remove(active.id);
        } else {
          updatedBreakdown[active.id] = currentForDhikr - 1;
        }
      }
      final newTotal = existingLog.totalCount - 1;
      if (newTotal <= 0 && existingLog.azkarCompletedCount == 0) {
        updatedLogs.remove(todayKey);
      } else {
        updatedLogs[todayKey] = existingLog.copyWith(
          totalCount: newTotal,
          breakdownByDhikr: updatedBreakdown,
        );
      }
    }

    state = state.copyWith(
      dhikrItems: updatedItems,
      dailyLogs: updatedLogs,
    );

    _repo.saveDhikrItems(updatedItems);
    _repo.saveDailyLogs(updatedLogs);
  }

  /// Resets ONLY the active dhikr's current session counter without wiping
  /// today's log, streak, or lifetime counts.
  void resetActiveSessionOnly() {
    final active = state.activeDhikr;
    final updatedItems = state.dhikrItems
        .map(
          (item) => item.id == active.id
              ? item.copyWith(currentSessionCount: 0)
              : item,
        )
        .toList();

    state = state.copyWith(dhikrItems: updatedItems);
    _repo.saveDhikrItems(updatedItems);
  }

  /// Updates the target count for the active dhikr (`null` means infinity).
  void setActiveDhikrTarget(int? targetCount) {
    final active = state.activeDhikr;
    final updatedItems = state.dhikrItems.map((item) {
      if (item.id != active.id) return item;
      return targetCount == null
          ? item.copyWith(clearTargetCount: true)
          : item.copyWith(targetCount: targetCount.clamp(1, 100000));
    }).toList();

    state = state.copyWith(dhikrItems: updatedItems);
    _repo.saveDhikrItems(updatedItems);
  }

  /// Switches to the next dhikr item in order (e.g. SubhanAllah -> Alhamdulillah -> Allahu Akbar).
  void switchToNextDhikr() {
    if (state.dhikrItems.length < 2) return;
    final currentIndex =
        state.dhikrItems.indexWhere((e) => e.id == state.activeDhikrId);
    final nextIndex = (currentIndex + 1) % state.dhikrItems.length;
    selectDhikr(state.dhikrItems[nextIndex].id);
  }

  /// Creates a custom dhikr preset with initial count strictly at `0`.
  void addCustomDhikr({
    required String arabicText,
    String? transliteration,
    String? translation,
    int? targetCount,
  }) {
    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
    final item = DhikrItem(
      id: id,
      arabicText: arabicText.trim(),
      transliteration: transliteration?.trim().isEmpty == true
          ? null
          : transliteration?.trim(),
      translation:
          translation?.trim().isEmpty == true ? null : translation?.trim(),
      targetCount: targetCount,
      currentSessionCount: 0,
      isCustom: true,
    );
    final updatedItems = [...state.dhikrItems, item];
    state = state.copyWith(
      dhikrItems: updatedItems,
      activeDhikrId: id,
    );
    _repo.saveDhikrItems(updatedItems);
    _repo.saveActiveDhikrId(id);
  }

  void updateCustomDhikr({
    required String id,
    required String arabicText,
    String? transliteration,
    String? translation,
    int? targetCount,
  }) {
    final updatedItems = state.dhikrItems.map((item) {
      if (item.id != id) return item;
      return item.copyWith(
        arabicText: arabicText.trim(),
        transliteration: transliteration?.trim().isEmpty == true
            ? null
            : transliteration?.trim(),
        translation:
            translation?.trim().isEmpty == true ? null : translation?.trim(),
        targetCount: targetCount,
        clearTargetCount: targetCount == null,
      );
    }).toList();

    state = state.copyWith(dhikrItems: updatedItems);
    _repo.saveDhikrItems(updatedItems);
  }

  void deleteCustomDhikr(String id) {
    final target = state.dhikrItems.where((e) => e.id == id).firstOrNull;
    if (target == null || !target.isCustom) return;

    final updatedItems = state.dhikrItems.where((e) => e.id != id).toList();
    final nextActiveId = state.activeDhikrId == id
        ? updatedItems.first.id
        : state.activeDhikrId;

    state = state.copyWith(
      dhikrItems: updatedItems,
      activeDhikrId: nextActiveId,
    );
    _repo.saveDhikrItems(updatedItems);
    _repo.saveActiveDhikrId(nextActiveId);
  }

  /// Increments an Azkar entry's repetition count for today (capped at targetCount).
  /// Optionally contributes to today's total dhikr & daily streak when enabled in Settings.
  /// Returns `true` when the entry reaches completion.
  bool incrementAzkar(AzkarEntry entry) {
    ensureTodayAzkarProgress();
    final current = state.azkarProgress.countFor(entry.id);
    if (current >= entry.targetCount) return false;

    final next = current + 1;
    final updatedCounts = Map<String, int>.from(state.azkarProgress.counts);
    updatedCounts[entry.id] = next;
    final updatedProgress = state.azkarProgress.copyWith(counts: updatedCounts);

    Map<String, DailyLog> updatedLogs = state.dailyLogs;
    if (state.settings.countAzkarTowardStreak) {
      final todayKey = LocalDateUtils.dateKey(DateTime.now());
      final existingLog =
          state.dailyLogs[todayKey] ?? DailyLog(dateKey: todayKey);
      final updatedBreakdown =
          Map<String, int>.from(existingLog.breakdownByDhikr);
      final breakdownKey = 'azkar_${entry.category.name}';
      updatedBreakdown[breakdownKey] =
          (updatedBreakdown[breakdownKey] ?? 0) + 1;

      updatedLogs = Map<String, DailyLog>.from(state.dailyLogs);
      updatedLogs[todayKey] = existingLog.copyWith(
        totalCount: existingLog.totalCount + 1,
        azkarCompletedCount: existingLog.azkarCompletedCount + 1,
        breakdownByDhikr: updatedBreakdown,
      );
      _repo.saveDailyLogs(updatedLogs);
    }

    state = state.copyWith(
      azkarProgress: updatedProgress,
      dailyLogs: updatedLogs,
    );
    _repo.saveAzkarProgress(updatedProgress);
    return next == entry.targetCount;
  }

  void toggleBookmark(String entryId) {
    final updated = Set<String>.from(state.bookmarks);
    if (updated.contains(entryId)) {
      updated.remove(entryId);
    } else {
      updated.add(entryId);
    }
    state = state.copyWith(bookmarks: updated);
    _repo.saveBookmarks(updated);
  }

  void updateSettings(AppSettings settings) {
    state = state.copyWith(settings: settings);
    _repo.saveSettings(settings);
  }

  void setThemeMode(ThemeMode mode) =>
      updateSettings(state.settings.copyWith(themeMode: mode));

  /// Completely wipes every user count, log, bookmark, and custom dhikr item,
  /// restoring strict zero state.
  Future<void> resetAllProgress() async {
    await _repo.clearAllUserProgress();
    final todayKey = LocalDateUtils.dateKey(DateTime.now());
    state = AppState(
      settings: state.settings,
      dhikrItems: DefaultDhikr.items,
      activeDhikrId: DefaultDhikr.items.first.id,
      dailyLogs: const {},
      azkarProgress: AzkarProgress(dateKey: todayKey, counts: const {}),
      bookmarks: const {},
      currentTabIndex: 0,
    );
  }
}
