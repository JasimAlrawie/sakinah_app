import 'package:flutter/foundation.dart';

/// Immutable model representing a selectable dhikr item in the Tasbeeh counter.
/// Strictly starts with `currentSessionCount = 0`.
@immutable
class DhikrItem {
  final String id;
  final String arabicText;
  final String? transliteration;
  final String? translation;
  final int? targetCount; // null represents infinity (free count)
  final int currentSessionCount;
  final bool isCustom;

  const DhikrItem({
    required this.id,
    required this.arabicText,
    this.transliteration,
    this.translation,
    this.targetCount = 33,
    this.currentSessionCount = 0,
    this.isCustom = false,
  });

  String displayLabel({bool arabic = false}) {
    if (arabic) return arabicText;
    if (transliteration != null && transliteration!.trim().isNotEmpty) {
      return transliteration!;
    }
    return arabicText;
  }

  DhikrItem copyWith({
    String? id,
    String? arabicText,
    String? transliteration,
    String? translation,
    int? targetCount,
    bool clearTargetCount = false,
    int? currentSessionCount,
    bool? isCustom,
  }) {
    return DhikrItem(
      id: id ?? this.id,
      arabicText: arabicText ?? this.arabicText,
      transliteration: transliteration ?? this.transliteration,
      translation: translation ?? this.translation,
      targetCount: clearTargetCount ? null : (targetCount ?? this.targetCount),
      currentSessionCount: currentSessionCount ?? this.currentSessionCount,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'arabicText': arabicText,
        'transliteration': transliteration,
        'translation': translation,
        'targetCount': targetCount,
        'currentSessionCount': currentSessionCount,
        'isCustom': isCustom,
      };

  factory DhikrItem.fromJson(Map<String, dynamic> json) {
    return DhikrItem(
      id: json['id'] as String,
      arabicText: json['arabicText'] as String,
      transliteration: json['transliteration'] as String?,
      translation: json['translation'] as String?,
      targetCount: (json['targetCount'] as num?)?.toInt(),
      currentSessionCount: (json['currentSessionCount'] as num?)?.toInt() ?? 0,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }
}
