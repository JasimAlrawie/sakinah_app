import 'package:flutter/foundation.dart';

/// Records all dhikr and Azkar activity for a single local calendar day (`YYYY-MM-DD`).
@immutable
class DailyLog {
  final String dateKey;
  final int totalCount;
  final Map<String, int> breakdownByDhikr;
  final int azkarCompletedCount;

  const DailyLog({
    required this.dateKey,
    this.totalCount = 0,
    this.breakdownByDhikr = const {},
    this.azkarCompletedCount = 0,
  });

  DailyLog copyWith({
    String? dateKey,
    int? totalCount,
    Map<String, int>? breakdownByDhikr,
    int? azkarCompletedCount,
  }) {
    return DailyLog(
      dateKey: dateKey ?? this.dateKey,
      totalCount: totalCount ?? this.totalCount,
      breakdownByDhikr: breakdownByDhikr ?? this.breakdownByDhikr,
      azkarCompletedCount: azkarCompletedCount ?? this.azkarCompletedCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'totalCount': totalCount,
        'breakdownByDhikr': breakdownByDhikr,
        'azkarCompletedCount': azkarCompletedCount,
      };

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    final rawBreakdown =
        json['breakdownByDhikr'] as Map<String, dynamic>? ?? const {};
    return DailyLog(
      dateKey: json['dateKey'] as String,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
      breakdownByDhikr:
          rawBreakdown.map((k, v) => MapEntry(k, (v as num).toInt())),
      azkarCompletedCount: (json['azkarCompletedCount'] as num?)?.toInt() ?? 0,
    );
  }
}
