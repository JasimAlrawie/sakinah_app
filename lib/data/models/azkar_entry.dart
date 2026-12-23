import 'package:flutter/foundation.dart';

enum AzkarCategory {
  morning,
  evening,
  afterPrayer,
  sleepAndWaking,
  forgiveness,
  protectionAndTravel,
  propheticDuaas,
}

/// Static authentic Du'aa or Zikr reference entry.
/// User completion counts are stored separately so entries never carry mock state.
@immutable
class AzkarEntry {
  final String id;
  final AzkarCategory category;
  final String titleEn;
  final String titleAr;
  final String arabicText;
  final String transliteration;
  final String translation;
  final String reference;
  final int targetCount;

  const AzkarEntry({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleAr,
    required this.arabicText,
    required this.transliteration,
    required this.translation,
    required this.reference,
    this.targetCount = 1,
  });
}

/// Daily per-item Azkar repetition progress that auto-resets on a new local day.
@immutable
class AzkarProgress {
  final String dateKey;
  final Map<String, int> counts;

  const AzkarProgress({
    required this.dateKey,
    this.counts = const {},
  });

  int countFor(String entryId) => counts[entryId] ?? 0;

  AzkarProgress copyWith({
    String? dateKey,
    Map<String, int>? counts,
  }) {
    return AzkarProgress(
      dateKey: dateKey ?? this.dateKey,
      counts: counts ?? this.counts,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'counts': counts,
      };

  factory AzkarProgress.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['counts'] as Map<String, dynamic>? ?? const {};
    return AzkarProgress(
      dateKey: json['dateKey'] as String? ?? '',
      counts: rawCounts.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}
