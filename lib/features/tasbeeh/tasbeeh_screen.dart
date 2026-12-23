import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/circular_progress_ring.dart';
import '../../core/widgets/islamic_pattern.dart';
import '../../data/models/dhikr_item.dart';
import '../../providers/app_controller.dart';

class TasbeehScreen extends ConsumerStatefulWidget {
  const TasbeehScreen({super.key});

  @override
  ConsumerState<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends ConsumerState<TasbeehScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap() {
    final settings = ref.read(appControllerProvider).settings;
    final controller = ref.read(appControllerProvider.notifier);

    _pulseController.forward().then((_) {
      if (mounted) _pulseController.reverse();
    });

    final completedTarget = controller.incrementActiveDhikr();

    if (settings.hapticsEnabled) {
      if (completedTarget) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }

    if (settings.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }

    if (completedTarget && mounted) {
      final strings = AppStrings(settings.isArabic);
      final active = ref.read(appControllerProvider).activeDhikr;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${strings.milestoneReached} (${active.targetCount}/${active.targetCount})',
            ),
            action: SnackBarAction(
              label: strings.nextDhikr,
              textColor: Theme.of(context).colorScheme.secondary,
              onPressed: () {
                ref.read(appControllerProvider.notifier).switchToNextDhikr();
              },
            ),
          ),
        );
    }
  }

  Future<void> _showCustomTargetDialog(AppStrings strings) async {
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.target),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 50, 200, 1000'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value != null && value > 0) {
                Navigator.pop(context, value);
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      ref.read(appControllerProvider.notifier).setActiveDhikrTarget(result);
    }
  }

  Future<void> _confirmResetSession(AppStrings strings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.resetSessionTitle),
        content: Text(strings.resetSessionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.reset),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(appControllerProvider.notifier).resetActiveSessionOnly();
    }
  }

  Future<void> _showDhikrEditorSheet({
    required AppStrings strings,
    DhikrItem? existing,
  }) async {
    final arabicCtrl = TextEditingController(text: existing?.arabicText ?? '');
    final translitCtrl =
        TextEditingController(text: existing?.transliteration ?? '');
    final transCtrl = TextEditingController(text: existing?.translation ?? '');
    final targetCtrl = TextEditingController(
      text: existing?.targetCount?.toString() ?? '33',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? strings.newDhikr : existing.displayLabel(),
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: arabicCtrl,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  labelText: 'Arabic Text *',
                  hintText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: translitCtrl,
                decoration: const InputDecoration(
                  labelText: 'Transliteration (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: transCtrl,
                decoration: const InputDecoration(
                  labelText: 'Translation (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: '${strings.target} (blank for ∞)',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (existing != null && existing.isCustom) ...[
                    OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(appControllerProvider.notifier)
                            .deleteCustomDhikr(existing.id);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(strings.delete),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final arabic = arabicCtrl.text.trim();
                        if (arabic.isEmpty) return;
                        final parsedTarget =
                            int.tryParse(targetCtrl.text.trim());
                        final target = (parsedTarget != null && parsedTarget > 0)
                            ? parsedTarget
                            : null;

                        final notifier =
                            ref.read(appControllerProvider.notifier);
                        if (existing == null) {
                          notifier.addCustomDhikr(
                            arabicText: arabic,
                            transliteration: translitCtrl.text,
                            translation: transCtrl.text,
                            targetCount: target,
                          );
                        } else {
                          notifier.updateCustomDhikr(
                            id: existing.id,
                            arabicText: arabic,
                            transliteration: translitCtrl.text,
                            translation: transCtrl.text,
                            targetCount: target,
                          );
                        }
                        Navigator.pop(ctx);
                      },
                      child: Text(strings.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    arabicCtrl.dispose();
    translitCtrl.dispose();
    transCtrl.dispose();
    targetCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final strings = AppStrings(state.settings.isArabic);
    final active = state.activeDhikr;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final progress = active.targetCount == null
        ? 0.0
        : (active.currentSessionCount / active.targetCount!).clamp(0.0, 1.0);
    final isCompleted = active.targetCount != null &&
        active.currentSessionCount >= active.targetCount!;

    final ringWidget = ScaleTransition(
      scale: _scaleAnim,
      child: CircularProgressRing(
        progress: progress,
        size: 244,
        strokeWidth: 11,
        trackColor: colorScheme.surfaceContainerHighest,
        progressColor: colorScheme.primary,
        accentColor: colorScheme.secondary,
        completed: isCompleted,
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${active.currentSessionCount}',
                style: AppTheme.tabularStyle(
                  color: isCompleted
                      ? colorScheme.secondary
                      : colorScheme.onSurface,
                  fontSize: 64,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? colorScheme.secondaryContainer
                      : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  strings.ofTarget(active.targetCount),
                  style: AppTheme.tabularStyle(
                    color: isCompleted
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.tasbeehTitle),
        actions: [
          if (active.isCustom)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  _showDhikrEditorSheet(strings: strings, existing: active),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Horizontal Dhikr Chip Selector
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ...state.dhikrItems.map((item) {
                    final selected = item.id == active.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          item.displayLabel(arabic: state.settings.isArabic),
                        ),
                        selected: selected,
                        onSelected: (_) => ref
                            .read(appControllerProvider.notifier)
                            .selectDhikr(item.id),
                      ),
                    );
                  }),
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: Text(strings.newDhikr),
                    onPressed: () => _showDhikrEditorSheet(strings: strings),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Active Dhikr Arabic Text & Translation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      active.arabicText,
                      textAlign: TextAlign.center,
                      style: AppTheme.arabicStyle(
                        color: colorScheme.primary,
                        fontSize: 30 * state.settings.fontScale.clamp(0.85, 1.3),
                        fontWeight: FontWeight.w700,
                        height: 1.6,
                      ),
                    ),
                  ),
                  if (state.settings.showTranslation &&
                      active.translation != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      active.translation!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Large Interactive Tap Area
            Expanded(
              child: IslamicPatternBackground(
                opacity: 0.045,
                cellSize: 64,
                child: Semantics(
                  label:
                      '${active.displayLabel()}, count ${active.currentSessionCount}, ${strings.tapAnywhereHint}',
                  button: true,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: state.settings.fullScreenTapEnabled
                          ? _handleTap
                          : null,
                      splashColor: colorScheme.primary.withOpacity(0.10),
                      highlightColor: colorScheme.primary.withOpacity(0.05),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            state.settings.fullScreenTapEnabled
                                ? ringWidget
                                : GestureDetector(
                                    onTap: _handleTap,
                                    child: ringWidget,
                                  ),
                            const SizedBox(height: 18),
                            Text(
                              strings.tapAnywhereHint,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Preset Target Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final preset in const [33, 99, 100])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('$preset'),
                        selected: active.targetCount == preset,
                        onSelected: (_) => ref
                            .read(appControllerProvider.notifier)
                            .setActiveDhikrTarget(preset),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(strings.custom),
                      selected: active.targetCount != null &&
                          active.targetCount != 33 &&
                          active.targetCount != 99 &&
                          active.targetCount != 100,
                      onSelected: (_) => _showCustomTargetDialog(strings),
                    ),
                  ),
                  FilterChip(
                    label: const Text('∞'),
                    selected: active.targetCount == null,
                    onSelected: (_) => ref
                        .read(appControllerProvider.notifier)
                        .setActiveDhikrTarget(null),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Undo & Reset Controls Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: active.currentSessionCount > 0
                          ? () => ref
                              .read(appControllerProvider.notifier)
                              .decrementActiveDhikr()
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                      label: Text(strings.undo),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: active.currentSessionCount > 0
                          ? () => _confirmResetSession(strings)
                          : null,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(strings.reset),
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
}
