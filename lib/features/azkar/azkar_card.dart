import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/azkar_entry.dart';
import '../../providers/app_controller.dart';

/// Interactive Du'aa / Zikr card with repetition counter, animated progress bar,
/// bookmark toggle, clipboard copy, and system share.
class AzkarCard extends ConsumerWidget {
  final AzkarEntry entry;

  const AzkarCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final strings = AppStrings(state.settings.isArabic);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final currentCount = state.azkarProgress.countFor(entry.id);
    final isCompleted = currentCount >= entry.targetCount;
    final isBookmarked = state.bookmarks.contains(entry.id);
    final progress = entry.targetCount > 0
        ? (currentCount / entry.targetCount).clamp(0.0, 1.0)
        : 0.0;

    void onIncrement() {
      final justCompleted =
          ref.read(appControllerProvider.notifier).incrementAzkar(entry);
      if (state.settings.hapticsEnabled) {
        if (justCompleted) {
          HapticFeedback.heavyImpact();
        } else {
          HapticFeedback.lightImpact();
        }
      }
      if (state.settings.soundEnabled && !isCompleted) {
        SystemSound.play(SystemSoundType.click);
      }
    }

    String buildShareText() {
      return '${entry.arabicText}\n\n${entry.translation}\n— ${entry.reference}';
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isCompleted ? null : onIncrement,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header row: Title + Bookmark
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          state.settings.isArabic ? entry.titleAr : entry.titleEn,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isCompleted
                                ? colorScheme.primary
                                : colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                        ),
                      Semantics(
                        label: isBookmarked ? 'Remove bookmark' : 'Bookmark',
                        button: true,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: isBookmarked
                                ? colorScheme.secondary
                                : colorScheme.onSurfaceVariant,
                          ),
                          onPressed: () => ref
                              .read(appControllerProvider.notifier)
                              .toggleBookmark(entry.id),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Arabic Text (RTL, generous line height for diacritics)
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      entry.arabicText,
                      textAlign: TextAlign.right,
                      style: AppTheme.arabicStyle(
                        color: colorScheme.onSurface,
                        fontSize: 23 * state.settings.fontScale,
                        height: 2.05,
                      ),
                    ),
                  ),

                  if (state.settings.showTransliteration) ...[
                    const SizedBox(height: 12),
                    Text(
                      entry.transliteration,
                      style: textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],

                  if (state.settings.showTranslation) ...[
                    const SizedBox(height: 8),
                    Text(
                      entry.translation,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.88),
                        height: 1.5,
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Footer row: Reference, Copy, Share, Counter button
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.reference,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Copy',
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        color: colorScheme.onSurfaceVariant,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: buildShareText()),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(content: Text(strings.copied)),
                              );
                          }
                        },
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Share',
                        icon: const Icon(Icons.share_rounded, size: 18),
                        color: colorScheme.onSurfaceVariant,
                        onPressed: () {
                          Share.share(buildShareText());
                        },
                      ),
                      const SizedBox(width: 4),
                      FilledButton.tonal(
                        onPressed: isCompleted ? null : onIncrement,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          minimumSize: const Size(64, 34),
                          backgroundColor: isCompleted
                              ? colorScheme.primaryContainer
                              : colorScheme.primary,
                          foregroundColor: isCompleted
                              ? colorScheme.primary
                              : colorScheme.onPrimary,
                        ),
                        child: Text(
                          '$currentCount / ${entry.targetCount}',
                          style: AppTheme.tabularStyle(
                            color: isCompleted
                                ? colorScheme.primary
                                : colorScheme.onPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Animated completion progress bar along bottom edge
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: const Duration(milliseconds: 220),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 4,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted ? colorScheme.secondary : colorScheme.primary,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
