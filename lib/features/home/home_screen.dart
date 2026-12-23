import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../core/constants/app_strings.dart';
import '../../core/constants/azkar_library.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/hijri_helper.dart';
import '../../core/widgets/islamic_pattern.dart';
import '../../data/models/azkar_entry.dart';
import '../../providers/app_controller.dart';
import '../azkar/azkar_reader_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final streak = ref.watch(streakSummaryProvider);
    final strings = AppStrings(state.settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();

    final gregorianDate = DateFormat.yMMMEd().format(now);
    final hijriDate = HijriHelper.format(now, arabic: state.settings.isArabic);
    final featured = AzkarLibrary.featuredForDate(now);
    final dailyGoal = state.settings.dailyGoal;
    final progress =
        dailyGoal > 0 ? (streak.todayTotal / dailyGoal).clamp(0.0, 1.0) : 0.0;

    final streakMessage = streak.todayGoalMet
        ? strings.goalMetToday
        : streak.isPendingToday
            ? strings.activePendingMessage
            : strings.zeroStreakMessage;

    final quickCategories = <(AzkarCategory, IconData)>[
      (AzkarCategory.morning, Icons.wb_sunny_outlined),
      (AzkarCategory.evening, Icons.nights_stay_outlined),
      (AzkarCategory.afterPrayer, Icons.mosque_outlined),
      (AzkarCategory.sleepAndWaking, Icons.bedtime_outlined),
    ];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header with subtle 8-pointed Islamic geometric lattice
            SliverToBoxAdapter(
              child: IslamicPatternBackground(
                opacity: 0.055,
                cellSize: 54,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.greeting,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$gregorianDate  •  $hijriDate',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                        label: strings.settingsTitle,
                        button: true,
                        child: IconButton(
                          icon: const Icon(Icons.settings_outlined),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Daily Streak Hero Card
                  Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => ref
                          .read(appControllerProvider.notifier)
                          .setTabIndex(3),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: streak.currentStreak >= 1
                                        ? colorScheme.secondaryContainer
                                        : colorScheme.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 26,
                                    color: streak.currentStreak >= 1
                                        ? colorScheme.secondary
                                        : colorScheme.onSurfaceVariant
                                            .withOpacity(0.55),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.dailyStreak,
                                        style: textTheme.labelMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        strings.daysLabel(streak.currentStreak),
                                        style: AppTheme.tabularStyle(
                                          color: colorScheme.onSurface,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  strings.todayGoal,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${streak.todayTotal} / $dailyGoal',
                                  style: AppTheme.tabularStyle(
                                    color: streak.todayGoalMet
                                        ? colorScheme.primary
                                        : colorScheme.onSurface,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor:
                                    colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  streak.todayGoalMet
                                      ? colorScheme.secondary
                                      : colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              streakMessage,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Continue Tasbeeh Quick Action Card
                  Card(
                    color: colorScheme.primaryContainer.withOpacity(0.65),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => ref
                          .read(appControllerProvider.notifier)
                          .setTabIndex(1),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.touch_app_rounded,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.continueTasbeeh,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.activeDhikr.displayLabel(
                                      arabic: state.settings.isArabic,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    strings.tapToCount,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: colorScheme.outline),
                              ),
                              child: Text(
                                '${state.activeDhikr.currentSessionCount}',
                                style: AppTheme.tabularStyle(
                                  color: colorScheme.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 2×2 Azkar Categories Grid
                  Text(
                    strings.azkarCategories,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.48,
                    children: quickCategories.map((tuple) {
                      final category = tuple.$1;
                      final icon = tuple.$2;
                      final items = AzkarLibrary.byCategory(category);
                      final completed = items
                          .where(
                            (entry) =>
                                state.azkarProgress.countFor(entry.id) >=
                                entry.targetCount,
                          )
                          .length;
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AzkarReaderScreen(
                                  category: category,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(
                                      icon,
                                      color: colorScheme.primary,
                                      size: 22,
                                    ),
                                    Text(
                                      '$completed / ${items.length}',
                                      style: AppTheme.tabularStyle(
                                        color: completed == items.length &&
                                                items.isNotEmpty
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  strings.categoryLabel(category),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // Featured Du'aa Card (cycles daily, zero fake completion badges)
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        strings.featuredDuaa,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              featured.arabicText,
                              style: AppTheme.arabicStyle(
                                color: colorScheme.onSurface,
                                fontSize: 22 * state.settings.fontScale,
                                height: 2.0,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          if (state.settings.showTranslation) ...[
                            const SizedBox(height: 12),
                            Text(
                              featured.translation,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            featured.reference,
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
