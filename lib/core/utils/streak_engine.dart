import '../../data/models/daily_log.dart';
import 'date_utils.dart';

/// Immutable snapshot of calculated streak metrics for a given local date.
class StreakSummary {
  final int currentStreak;
  final int longestStreak;
  final bool todayGoalMet;
  final bool isPendingToday;
  final int todayTotal;
  final int totalLifetime;

  const StreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.todayGoalMet,
    required this.isPendingToday,
    required this.todayTotal,
    required this.totalLifetime,
  });

  static const StreakSummary zero = StreakSummary(
    currentStreak: 0,
    longestStreak: 0,
    todayGoalMet: false,
    isPendingToday: false,
    todayTotal: 0,
    totalLifetime: 0,
  );
}

/// Pure, unit-testable streak calculation engine operating strictly on local
/// calendar dates (`YYYY-MM-DD`) so DST transitions and app restarts never
/// corrupt streaks.
class StreakEngine {
  StreakEngine._();

  static StreakSummary calculate({
    required Map<String, DailyLog> dailyLogs,
    required int dailyGoal,
    required DateTime now,
  }) {
    if (dailyGoal <= 0) {
      return StreakSummary.zero;
    }

    final today = LocalDateUtils.stripTime(now);
    final todayKey = LocalDateUtils.dateKey(today);
    final todayTotal = dailyLogs[todayKey]?.totalCount ?? 0;

    var totalLifetime = 0;
    final qualifyingDates = <DateTime>[];

    for (final entry in dailyLogs.entries) {
      totalLifetime += entry.value.totalCount;
      if (entry.value.totalCount >= dailyGoal) {
        try {
          qualifyingDates.add(LocalDateUtils.parseDateKey(entry.key));
        } on FormatException {
          // Ignore malformed keys defensively.
        }
      }
    }

    if (qualifyingDates.isEmpty) {
      return StreakSummary(
        currentStreak: 0,
        longestStreak: 0,
        todayGoalMet: todayTotal >= dailyGoal,
        isPendingToday: false,
        todayTotal: todayTotal,
        totalLifetime: totalLifetime,
      );
    }

    // Deduplicate and sort ascending by calendar date.
    final uniqueKeys = {
      for (final d in qualifyingDates) LocalDateUtils.dateKey(d)
    }.toList()
      ..sort();
    final sortedDates =
        uniqueKeys.map(LocalDateUtils.parseDateKey).toList(growable: false);

    // Compute longest consecutive streak across history.
    var longestStreak = 1;
    var runningStreak = 1;
    for (var i = 1; i < sortedDates.length; i++) {
      final diff = LocalDateUtils.calendarDaysBetween(
        sortedDates[i - 1],
        sortedDates[i],
      );
      if (diff == 1) {
        runningStreak++;
        if (runningStreak > longestStreak) {
          longestStreak = runningStreak;
        }
      } else if (diff > 1) {
        runningStreak = 1;
      }
    }

    // Compute current streak relative to local today/yesterday.
    final qualifyingSet = uniqueKeys.toSet();
    final todayGoalMet = qualifyingSet.contains(todayKey);
    final yesterday = LocalDateUtils.addCalendarDays(today, -1);
    final yesterdayKey = LocalDateUtils.dateKey(yesterday);
    final yesterdayGoalMet = qualifyingSet.contains(yesterdayKey);

    int currentStreak = 0;
    bool isPendingToday = false;

    if (todayGoalMet || yesterdayGoalMet) {
      var cursor = todayGoalMet ? today : yesterday;
      isPendingToday = !todayGoalMet && yesterdayGoalMet;
      while (qualifyingSet.contains(LocalDateUtils.dateKey(cursor))) {
        currentStreak++;
        cursor = LocalDateUtils.addCalendarDays(cursor, -1);
      }
    }

    return StreakSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      todayGoalMet: todayGoalMet,
      isPendingToday: isPendingToday,
      todayTotal: todayTotal,
      totalLifetime: totalLifetime,
    );
  }
}
