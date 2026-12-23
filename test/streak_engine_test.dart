import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/utils/date_utils.dart';
import 'package:sakinah/core/utils/streak_engine.dart';
import 'package:sakinah/data/models/daily_log.dart';

void main() {
  group('StreakEngine', () {
    test('returns strict zero state when dailyLogs is empty', () {
      final result = StreakEngine.calculate(
        dailyLogs: const {},
        dailyGoal: 100,
        now: DateTime(2026, 5, 10, 14, 30),
      );

      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
      expect(result.todayTotal, 0);
      expect(result.totalLifetime, 0);
      expect(result.todayGoalMet, isFalse);
      expect(result.isPendingToday, isFalse);
    });

    test('counts streak = 1 when first day goal is met', () {
      final now = DateTime(2026, 5, 10, 9, 0);
      final logs = {
        '2026-05-10': const DailyLog(dateKey: '2026-05-10', totalCount: 100),
      };

      final result = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 100,
        now: now,
      );

      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
      expect(result.todayGoalMet, isTrue);
      expect(result.isPendingToday, isFalse);
      expect(result.todayTotal, 100);
      expect(result.totalLifetime, 100);
    });

    test('increments across consecutive days and preserves active pending today', () {
      final now = DateTime(2026, 5, 10, 8, 0);
      final logs = {
        '2026-05-07': const DailyLog(dateKey: '2026-05-07', totalCount: 100),
        '2026-05-08': const DailyLog(dateKey: '2026-05-08', totalCount: 120),
        '2026-05-09': const DailyLog(dateKey: '2026-05-09', totalCount: 105),
      };

      // Today not met yet — yesterday's 3-day streak stays active!
      final pending = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 100,
        now: now,
      );
      expect(pending.currentStreak, 3);
      expect(pending.longestStreak, 3);
      expect(pending.todayGoalMet, isFalse);
      expect(pending.isPendingToday, isTrue);

      // Once today meets the goal, streak increments to 4.
      logs['2026-05-10'] = const DailyLog(dateKey: '2026-05-10', totalCount: 100);
      final met = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 100,
        now: now,
      );
      expect(met.currentStreak, 4);
      expect(met.longestStreak, 4);
      expect(met.todayGoalMet, isTrue);
      expect(met.isPendingToday, isFalse);
    });

    test('resets current streak to 0 after a missed full calendar day while keeping longest', () {
      final logs = {
        '2026-05-01': const DailyLog(dateKey: '2026-05-01', totalCount: 100),
        '2026-05-02': const DailyLog(dateKey: '2026-05-02', totalCount: 100),
        '2026-05-03': const DailyLog(dateKey: '2026-05-03', totalCount: 100),
        '2026-05-04': const DailyLog(dateKey: '2026-05-04', totalCount: 100),
        // 2026-05-05 missed completely
        '2026-05-06': const DailyLog(dateKey: '2026-05-06', totalCount: 50),
      };

      final result = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 100,
        now: DateTime(2026, 5, 6, 18, 0),
      );

      expect(result.currentStreak, 0);
      expect(result.longestStreak, 4);
      expect(result.totalLifetime, 450);
      expect(result.todayGoalMet, isFalse);
    });

    test('handles DST transitions and midnight boundaries accurately', () {
      // Around US spring-forward DST (2026-03-08) and fall-back DST (2026-11-01)
      final springLogs = {
        '2026-03-07': const DailyLog(dateKey: '2026-03-07', totalCount: 33),
        '2026-03-08': const DailyLog(dateKey: '2026-03-08', totalCount: 33),
        '2026-03-09': const DailyLog(dateKey: '2026-03-09', totalCount: 33),
      };
      final springResult = StreakEngine.calculate(
        dailyLogs: springLogs,
        dailyGoal: 33,
        now: DateTime(2026, 3, 9, 0, 1), // 1 minute past midnight
      );
      expect(springResult.currentStreak, 3);
      expect(springResult.longestStreak, 3);

      final fallLogs = {
        '2026-10-31': const DailyLog(dateKey: '2026-10-31', totalCount: 33),
        '2026-11-01': const DailyLog(dateKey: '2026-11-01', totalCount: 33),
        '2026-11-02': const DailyLog(dateKey: '2026-11-02', totalCount: 33),
      };
      final fallResult = StreakEngine.calculate(
        dailyLogs: fallLogs,
        dailyGoal: 33,
        now: DateTime(2026, 11, 2, 23, 59), // 1 minute before midnight
      );
      expect(fallResult.currentStreak, 3);
      expect(fallResult.longestStreak, 3);

      // Verify calendar day arithmetic directly
      expect(
        LocalDateUtils.calendarDaysBetween(
          DateTime(2026, 3, 7),
          DateTime(2026, 3, 9),
        ),
        2,
      );
    });

    test('recalculates streak dynamically when custom dailyGoal changes', () {
      final logs = {
        '2026-05-08': const DailyLog(dateKey: '2026-05-08', totalCount: 40),
        '2026-05-09': const DailyLog(dateKey: '2026-05-09', totalCount: 45),
        '2026-05-10': const DailyLog(dateKey: '2026-05-10', totalCount: 33),
      };
      final now = DateTime(2026, 5, 10, 12, 0);

      // With goal 33 -> 3-day streak
      final goal33 = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 33,
        now: now,
      );
      expect(goal33.currentStreak, 3);
      expect(goal33.longestStreak, 3);

      // With goal 40 -> today (33) not met yet, yesterday & day before met (2 active)
      final goal40 = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 40,
        now: now,
      );
      expect(goal40.currentStreak, 2);
      expect(goal40.isPendingToday, isTrue);

      // With goal 100 -> 0-day streak
      final goal100 = StreakEngine.calculate(
        dailyLogs: logs,
        dailyGoal: 100,
        now: now,
      );
      expect(goal100.currentStreak, 0);
      expect(goal100.longestStreak, 0);
    });
  });
}
