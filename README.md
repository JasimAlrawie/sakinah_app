# Sakinah — Modern Islamic Tasbeeh, Azkar & Streak App

Offline-first Material 3 Flutter application featuring:

- **Strict Zero-State First Launch:** Every counter, daily total, streak, bookmark, custom preset, and calendar cell starts strictly at `0` / empty.
- **Home Dashboard:** Local Gregorian + Hijri date header over a subtle 8-pointed Islamic geometric lattice (`CustomPainter`), daily streak hero card, quick continue Tasbeeh card, 2×2 Azkar grid, and rotating featured Du'aa.
- **Tasbeeh Counter:** Smooth circular progress ring, full-screen tap option, light/heavy haptic feedback, optional click sound, preset targets (`33`, `99`, `100`, `Custom`, `∞`), custom dhikr create/edit/delete bottom sheet, undo (`-1`), and session-only reset.
- **Du'aa & Azkar Library:** Authentic static reference texts across 7 categories + Bookmarks, real-time search, per-item repetition counters with animated progress bars, Arabic font scaling, copy/share, and automatic daily reset on a new local calendar day.
- **Streak & Progress:** 3 zero-state metric cards, interactive monthly calendar with per-day breakdown, DST-safe pure `StreakEngine`, and lifetime breakdown by dhikr.
- **Settings:** System/Light/Dark themes (OLED-friendly midnight green-black), English/Arabic UI toggle with RTL support, reading preferences, feedback toggles, daily goal selector, Azkar-to-streak integration, and two-step destructive reset.

## GitHub Actions — Android APK (arm64-v8a)

The included workflow at `.github/workflows/build_android_arm64.yml` automatically:

1. Sets up Java 17 and Flutter (stable).
2. Ensures Gradle wrapper files exist (generating them safely if absent without overwriting your Android configs).
3. Runs `flutter pub get`, `flutter analyze --no-fatal-infos`, and `flutter test`.
4. Builds the release arm64 APK with:
   ```bash
   flutter build apk --release --target-platform android-arm64
   ```
5. Uploads `sakinah-arm64-v8a-release.apk` as a downloadable GitHub Actions artifact (`sakinah-android-arm64-apk`).

## Local Commands

```bash
flutter pub get
flutter test
flutter run
flutter build apk --release --target-platform android-arm64
```
