import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../data/models/azkar_entry.dart';
import '../../data/models/daily_log.dart';
import '../../providers/app_controller.dart';
import '../settings/settings_screen.dart';

class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  late DateTime _visibleMonth;
  String? _selectedDateKey;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);
  }

  String _resolveLabel(
    String key,
    AppStrings strings,
    List<dynamic> dhikrItems,
    bool isArabic,
  ) {
    if (key.startsWith('azkar_')) {
      final catName = key.substring('azkar_'.length);
      final match = AzkarCategory.values
          .where((c) => c.name == catName)
          .firstOrNull;
      if (match != null) return strings.categoryLabel(match);
    }
    for (final item in dhikrItems) {
      if (item.id == key) {
        return item.displayLabel(arabic: isArabic) as String;
      }
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final streak = ref.watch(streakSummaryProvider);
    final strings = AppStrings(state.settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final firstWeekdayOffset = _visibleMonth.weekday % 7; // Sunday = 0
    final monthLabel = DateFormat.yMMMM().format(_visibleMonth);
    final todayKey = LocalDateUtils.dateKey(DateTime.now());

    final breakdown = state.lifetimeBreakdown;
    final sortedBreakdown = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxBreakdown =
        sortedBreakdown.isNotEmpty ? sortedBreakdown.first.value : 1;

    final selectedLog =
        _selectedDateKey != null ? state.dailyLogs[_selectedDateKey!] : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.streakTitle),
        actions: [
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Zero-State Ready 3-Card Metrics Row
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: streak.currentStreak >= 1
                      ? colorScheme.secondary
                      : colorScheme.onSurfaceVariant.withOpacity(0.5),
                  label: strings.currentStreak,
                  value: '${streak.currentStreak}',
                  subtitle: strings.daysUnit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.emoji_events_outlined,
                  iconColor: streak.longestStreak >= 1
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant.withOpacity(0.5),
                  label: strings.longestStreak,
                  value: '${streak.longestStreak}',
                  subtitle: strings.daysUnit,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  icon: Icons.auto_awesome_outlined,
                  iconColor: streak.totalLifetime >= 1
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant.withOpacity(0.5),
                  label: strings.totalDhikr,
                  value: '${streak.totalLifetime}',
                  subtitle: '',
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Interactive Monthly Activity Calendar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () {
                          setState(() {
                            _visibleMonth = DateTime(
                              _visibleMonth.year,
                              _visibleMonth.month - 1,
                              1,
                            );
                          });
                        },
                      ),
                      Text(
                        monthLabel,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () {
                          setState(() {
                            _visibleMonth = DateTime(
                              _visibleMonth.year,
                              _visibleMonth.month + 1,
                              1,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                        .map(
                          (d) => Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: firstWeekdayOffset + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < firstWeekdayOffset) {
                        return const SizedBox.shrink();
                      }
                      final day = index - firstWeekdayOffset + 1;
                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        day,
                      );
                      final key = LocalDateUtils.dateKey(date);
                      final DailyLog? log = state.dailyLogs[key];
                      final goalMet = log != null &&
                          log.totalCount >= state.settings.dailyGoal;
                      final hasPartial = log != null &&
                          log.totalCount > 0 &&
                          !goalMet;
                      final isSelected = _selectedDateKey == key;
                      final isToday = key == todayKey;

                      Color bg = colorScheme.surfaceContainerHighest
                          .withOpacity(0.5);
                      Color fg = colorScheme.onSurfaceVariant;
                      if (goalMet) {
                        bg = colorScheme.primary;
                        fg = colorScheme.onPrimary;
                      } else if (hasPartial) {
                        bg = colorScheme.primaryContainer;
                        fg = colorScheme.primary;
                      }

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _selectedDateKey = key),
                        child: Container(
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(
                                    color: colorScheme.secondary,
                                    width: 2,
                                  )
                                : isToday
                                    ? Border.all(
                                        color: colorScheme.primary,
                                        width: 1.5,
                                      )
                                    : null,
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: AppTheme.tabularStyle(
                                color: fg,
                                fontSize: 12,
                                fontWeight: goalMet || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Selected date breakdown panel
                  if (_selectedDateKey != null) ...[
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 12),
                    Text(
                      _selectedDateKey!,
                      style: AppTheme.tabularStyle(
                        color: colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (selectedLog == null || selectedLog.totalCount == 0)
                      Text(
                        strings.noActivityRecorded,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    else ...[
                      Text(
                        '${strings.totalDhikr}: ${selectedLog.totalCount}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...selectedLog.breakdownByDhikr.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _resolveLabel(
                                    e.key,
                                    strings,
                                    state.dhikrItems,
                                    state.settings.isArabic,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                '${e.value}',
                                style: AppTheme.tabularStyle(
                                  color: colorScheme.onSurface,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Breakdown by Dhikr
          Text(
            strings.breakdownByDhikr,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          if (sortedBreakdown.isEmpty)
            EmptyStateView(
              icon: Icons.bar_chart_rounded,
              title: strings.breakdownByDhikr,
              message: strings.noBreakdownYet,
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: sortedBreakdown.map((entry) {
                    final ratio = (entry.value / maxBreakdown).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _resolveLabel(
                                    entry.key,
                                    strings,
                                    state.dhikrItems,
                                    state.settings.isArabic,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${entry.value}',
                                style: AppTheme.tabularStyle(
                                  color: colorScheme.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String subtitle;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTheme.tabularStyle(
                color: colorScheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withOpacity(0.75),
                  fontSize: 10,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
