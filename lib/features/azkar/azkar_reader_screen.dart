import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/azkar_library.dart';
import '../../data/models/azkar_entry.dart';
import '../../providers/app_controller.dart';
import 'azkar_card.dart';

/// Category reader screen with inline `-` / `+` Arabic font scaling controls.
class AzkarReaderScreen extends ConsumerWidget {
  final AzkarCategory category;

  const AzkarReaderScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final strings = AppStrings(state.settings.isArabic);
    final entries = AzkarLibrary.byCategory(category);

    void adjustScale(double delta) {
      final next = (state.settings.fontScale + delta).clamp(0.75, 1.6);
      ref
          .read(appControllerProvider.notifier)
          .updateSettings(state.settings.copyWith(fontScale: next));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.categoryLabel(category)),
        actions: [
          IconButton(
            tooltip: 'Decrease text size',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () => adjustScale(-0.1),
          ),
          IconButton(
            tooltip: 'Increase text size',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () => adjustScale(0.1),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) => AzkarCard(entry: entries[index]),
      ),
    );
  }
}
