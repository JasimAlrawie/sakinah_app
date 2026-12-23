import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/default_dhikr.dart';
import '../../core/utils/date_utils.dart';
import '../models/app_settings.dart';
import '../models/app_state.dart';
import '../models/azkar_entry.dart';
import '../models/daily_log.dart';
import '../models/dhikr_item.dart';

/// Offline local persistence backed by SharedPreferences.
/// Enforces the strict zero-state rule on first launch.
class LocalStorageRepository {
  static const _kSettings = 'sakinah_settings_v1';
  static const _kDhikrItems = 'sakinah_dhikr_items_v1';
  static const _kActiveDhikrId = 'sakinah_active_dhikr_id_v1';
  static const _kDailyLogs = 'sakinah_daily_logs_v1';
  static const _kAzkarProgress = 'sakinah_azkar_progress_v1';
  static const _kBookmarks = 'sakinah_bookmarks_v1';

  final SharedPreferences _prefs;

  LocalStorageRepository(this._prefs);

  /// Builds the initial application state, strictly starting all counts,
  /// logs, streaks, and bookmarks at zero/empty when no saved data exists.
  AppState loadInitialState(DateTime now) {
    final todayKey = LocalDateUtils.dateKey(now);

    // Settings
    AppSettings settings = const AppSettings();
    final settingsRaw = _prefs.getString(_kSettings);
    if (settingsRaw != null) {
      try {
        settings = AppSettings.fromJson(
          jsonDecode(settingsRaw) as Map<String, dynamic>,
        );
      } catch (_) {
        settings = const AppSettings();
      }
    }

    // Dhikr items (built-in standard labels at 0; zero custom presets on fresh install)
    List<DhikrItem> dhikrItems = DefaultDhikr.items;
    final itemsRaw = _prefs.getString(_kDhikrItems);
    if (itemsRaw != null) {
      try {
        final decoded = jsonDecode(itemsRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          dhikrItems = decoded
              .map((e) => DhikrItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {
        dhikrItems = DefaultDhikr.items;
      }
    }

    // Active dhikr selection
    final savedActiveId = _prefs.getString(_kActiveDhikrId);
    final activeDhikrId = dhikrItems.any((e) => e.id == savedActiveId)
        ? savedActiveId!
        : dhikrItems.first.id;

    // Daily logs (strictly empty {} on fresh install)
    final dailyLogs = <String, DailyLog>{};
    final logsRaw = _prefs.getString(_kDailyLogs);
    if (logsRaw != null) {
      try {
        final decoded = jsonDecode(logsRaw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          dailyLogs[key] = DailyLog.fromJson(value as Map<String, dynamic>);
        });
      } catch (_) {
        // Leave empty on corruption rather than fabricating data.
      }
    }

    // Azkar progress (auto-resets if saved date != local today)
    AzkarProgress azkarProgress = AzkarProgress(dateKey: todayKey);
    final azkarRaw = _prefs.getString(_kAzkarProgress);
    if (azkarRaw != null) {
      try {
        final parsed = AzkarProgress.fromJson(
          jsonDecode(azkarRaw) as Map<String, dynamic>,
        );
        if (parsed.dateKey == todayKey) {
          azkarProgress = parsed;
        }
      } catch (_) {
        azkarProgress = AzkarProgress(dateKey: todayKey);
      }
    }

    // Bookmarks (strictly empty Set on fresh install)
    final bookmarksList = _prefs.getStringList(_kBookmarks) ?? const [];
    final bookmarks = bookmarksList.toSet();

    return AppState(
      settings: settings,
      dhikrItems: dhikrItems,
      activeDhikrId: activeDhikrId,
      dailyLogs: dailyLogs,
      azkarProgress: azkarProgress,
      bookmarks: bookmarks,
      currentTabIndex: 0,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_kSettings, jsonEncode(settings.toJson()));
  }

  Future<void> saveDhikrItems(List<DhikrItem> items) async {
    await _prefs.setString(
      _kDhikrItems,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveActiveDhikrId(String id) async {
    await _prefs.setString(_kActiveDhikrId, id);
  }

  Future<void> saveDailyLogs(Map<String, DailyLog> logs) async {
    final encoded = logs.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs.setString(_kDailyLogs, jsonEncode(encoded));
  }

  Future<void> saveAzkarProgress(AzkarProgress progress) async {
    await _prefs.setString(_kAzkarProgress, jsonEncode(progress.toJson()));
  }

  Future<void> saveBookmarks(Set<String> bookmarks) async {
    await _prefs.setStringList(_kBookmarks, bookmarks.toList());
  }

  Future<void> clearAllUserProgress() async {
    await _prefs.remove(_kDhikrItems);
    await _prefs.remove(_kActiveDhikrId);
    await _prefs.remove(_kDailyLogs);
    await _prefs.remove(_kAzkarProgress);
    await _prefs.remove(_kBookmarks);
  }
}
