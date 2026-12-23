import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/azkar_library.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../data/models/azkar_entry.dart';
import '../../providers/app_controller.dart';
import 'azkar_card.dart';

class AzkarScreen extends ConsumerStatefulWidget {
  const AzkarScreen({super.key});

  @override
  ConsumerState<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends ConsumerState<AzkarScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  AzkarCategory? _selectedCategory;
  bool _showBookmarksOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(AzkarCategory category) {
    switch (category) {
      case AzkarCategory.morning:
        return Icons.wb_sunny_outlined;
      case AzkarCategory.evening:
        return Icons.nights_stay_outlined;
      case AzkarCategory.afterPrayer:
        return Icons.mosque_outlined;
      case AzkarCategory.sleepAndWaking:
        return Icons.bedtime_outlined;
      case AzkarCategory.forgiveness:
        return Icons.favorite_border_rounded;
      case AzkarCategory.protectionAndTravel:
        return Icons.shield_outlined;
      case AzkarCategory.propheticDuaas:
        return Icons.menu_book_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final strings = AppStrings(state.settings.isArabic);

    final filtered = AzkarLibrary.entries.where((entry) {
      if (_showBookmarksOnly && !state.bookmarks.contains(entry.id)) {
        return false;
      }
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final catName = strings.categoryLabel(entry.category).toLowerCase();
        return entry.arabicText.contains(q) ||
            entry.titleEn.toLowerCase().contains(q) ||
            entry.titleAr.contains(q) ||
            entry.transliteration.toLowerCase().contains(q) ||
            entry.translation.toLowerCase().contains(q) ||
            catName.contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.azkarTitle),
        actions: [
          IconButton(
            tooltip: 'Decrease text size',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () {
              final next = (state.settings.fontScale - 0.1).clamp(0.75, 1.6);
              ref
                  .read(appControllerProvider.notifier)
                  .updateSettings(state.settings.copyWith(fontScale: next));
            },
          ),
          IconButton(
            tooltip: 'Increase text size',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () {
              final next = (state.settings.fontScale + 0.1).clamp(0.75, 1.6);
              ref
                  .read(appControllerProvider.notifier)
                  .updateSettings(state.settings.copyWith(fontScale: next));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: strings.searchAzkar,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Category & Bookmarks Filter Strip
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(strings.allTab),
                    selected: !_showBookmarksOnly && _selectedCategory == null,
                    onSelected: (_) => setState(() {
                      _showBookmarksOnly = false;
                      _selectedCategory = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: const Icon(Icons.bookmark_rounded, size: 16),
                    label: Text(
                      '${strings.bookmarksTab} (${state.bookmarks.length})',
                    ),
                    selected: _showBookmarksOnly,
                    onSelected: (_) => setState(() {
                      _showBookmarksOnly = true;
                      _selectedCategory = null;
                    }),
                  ),
                ),
                ...AzkarCategory.values.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(_categoryIcon(category), size: 16),
                      label: Text(strings.categoryLabel(category)),
                      selected:
                          !_showBookmarksOnly && _selectedCategory == category,
                      onSelected: (_) => setState(() {
                        _showBookmarksOnly = false;
                        _selectedCategory = category;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Results List
          Expanded(
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: EmptyStateView(
                        icon: _showBookmarksOnly
                            ? Icons.bookmark_border_rounded
                            : Icons.search_off_rounded,
                        title: _showBookmarksOnly
                            ? strings.noBookmarksTitle
                            : strings.noSearchResults,
                        message: _showBookmarksOnly
                            ? strings.noBookmarksBody
                            : strings.searchAzkar,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) =>
                        AzkarCard(entry: filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
