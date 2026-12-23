import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/app_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showCustomGoalDialog(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
    int currentGoal,
  ) async {
    final controller = TextEditingController(text: '$currentGoal');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.dailyGoal),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 50, 150, 300'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value != null && value > 0) {
                Navigator.pop(ctx, value);
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      final settings = ref.read(appControllerProvider).settings;
      ref
          .read(appControllerProvider.notifier)
          .updateSettings(settings.copyWith(dailyGoal: result));
    }
  }

  Future<void> _confirmTwoStepReset(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) async {
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.resetStep1Title),
        content: Text(strings.resetStep1Body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (step1 != true || !context.mounted) return;

    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.resetStep2Title),
        content: Text(strings.resetStep2Body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.resetAllProgress),
          ),
        ],
      ),
    );
    if (step2 == true) {
      await ref.read(appControllerProvider.notifier).resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(strings.resetConfirmed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appControllerProvider).settings;
    final notifier = ref.read(appControllerProvider.notifier);
    final strings = AppStrings(settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Appearance
          _SectionLabel(strings.appearance),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(strings.themeSystem),
                        icon: const Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(strings.themeLight),
                        icon: const Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(strings.themeDark),
                        icon: const Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) =>
                        notifier.setThemeMode(selection.first),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.language,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'ar', label: Text('العربية')),
                        ],
                        selected: {settings.localeCode},
                        onSelectionChanged: (selection) => notifier
                            .updateSettings(
                          settings.copyWith(localeCode: selection.first),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Reading Preferences
          _SectionLabel(strings.readingPreferences),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.arabicFontSize,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${(settings.fontScale * 100).round()}%',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Slider(
                  value: settings.fontScale,
                  min: 0.75,
                  max: 1.6,
                  divisions: 17,
                  onChanged: (value) => notifier.updateSettings(
                    settings.copyWith(fontScale: value),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text(strings.showTransliteration),
                  value: settings.showTransliteration,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(showTransliteration: v),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text(strings.showTranslation),
                  value: settings.showTranslation,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(showTranslation: v),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tasbeeh Feedback
          _SectionLabel(strings.tasbeehFeedback),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(strings.haptics),
                  value: settings.hapticsEnabled,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(hapticsEnabled: v),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: Text(strings.soundEffects),
                  value: settings.soundEnabled,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(soundEnabled: v),
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.touch_app_outlined),
                  title: Text(strings.fullScreenTap),
                  value: settings.fullScreenTapEnabled,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(fullScreenTapEnabled: v),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Streak & Goal
          _SectionLabel(strings.streakAndGoal),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.dailyGoal,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset in const [10, 33, 99, 100])
                            ChoiceChip(
                              label: Text('$preset'),
                              selected: settings.dailyGoal == preset,
                              onSelected: (_) => notifier.updateSettings(
                                settings.copyWith(dailyGoal: preset),
                              ),
                            ),
                          ChoiceChip(
                            label: Text(
                              const [10, 33, 99, 100]
                                      .contains(settings.dailyGoal)
                                  ? strings.custom
                                  : '${strings.custom} (${settings.dailyGoal})',
                            ),
                            selected: !const [10, 33, 99, 100]
                                .contains(settings.dailyGoal),
                            onSelected: (_) => _showCustomGoalDialog(
                              context,
                              ref,
                              strings,
                              settings.dailyGoal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text(strings.countAzkarTowardStreak),
                  value: settings.countAzkarTowardStreak,
                  onChanged: (v) => notifier.updateSettings(
                    settings.copyWith(countAzkarTowardStreak: v),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Data Management (Two-Step Destructive Reset)
          _SectionLabel(strings.dataManagement),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: colorScheme.error,
              ),
              title: Text(
                strings.resetAllProgress,
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(strings.resetAllSubtitle),
              onTap: () => _confirmTwoStepReset(context, ref, strings),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
