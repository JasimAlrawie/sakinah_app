import 'package:flutter/material.dart';

/// User preferences persisted locally via SharedPreferences.
@immutable
class AppSettings {
  final ThemeMode themeMode;
  final double fontScale;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool fullScreenTapEnabled;
  final bool showTransliteration;
  final bool showTranslation;
  final int dailyGoal;
  final bool countAzkarTowardStreak;
  final String localeCode; // 'en' or 'ar'

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.fontScale = 1.0,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.fullScreenTapEnabled = true,
    this.showTransliteration = true,
    this.showTranslation = true,
    this.dailyGoal = 100,
    this.countAzkarTowardStreak = true,
    this.localeCode = 'en',
  });

  bool get isArabic => localeCode == 'ar';

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontScale,
    bool? hapticsEnabled,
    bool? soundEnabled,
    bool? fullScreenTapEnabled,
    bool? showTransliteration,
    bool? showTranslation,
    int? dailyGoal,
    bool? countAzkarTowardStreak,
    String? localeCode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      fontScale: fontScale ?? this.fontScale,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      fullScreenTapEnabled: fullScreenTapEnabled ?? this.fullScreenTapEnabled,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTranslation: showTranslation ?? this.showTranslation,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      countAzkarTowardStreak:
          countAzkarTowardStreak ?? this.countAzkarTowardStreak,
      localeCode: localeCode ?? this.localeCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'theme': themeMode.name,
        'fontScale': fontScale,
        'hapticsEnabled': hapticsEnabled,
        'soundEnabled': soundEnabled,
        'fullScreenTapEnabled': fullScreenTapEnabled,
        'showTransliteration': showTransliteration,
        'showTranslation': showTranslation,
        'dailyGoal': dailyGoal,
        'countAzkarTowardStreak': countAzkarTowardStreak,
        'localeCode': localeCode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeStr = json['theme'] as String? ?? 'system';
    final themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == themeStr,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: themeMode,
      fontScale: ((json['fontScale'] as num?)?.toDouble() ?? 1.0).clamp(0.75, 1.6),
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      fullScreenTapEnabled: json['fullScreenTapEnabled'] as bool? ?? true,
      showTransliteration: json['showTransliteration'] as bool? ?? true,
      showTranslation: json['showTranslation'] as bool? ?? true,
      dailyGoal: ((json['dailyGoal'] as num?)?.toInt() ?? 100).clamp(1, 100000),
      countAzkarTowardStreak: json['countAzkarTowardStreak'] as bool? ?? true,
      localeCode: json['localeCode'] as String? ?? 'en',
    );
  }
}
