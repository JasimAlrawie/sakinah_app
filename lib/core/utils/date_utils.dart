/// Pure date normalization helpers keyed by local calendar day (`YYYY-MM-DD`).
/// Using calendar arithmetic (`DateTime(y, m, d - 1)`) avoids DST 23h/25h bugs.
class LocalDateUtils {
  LocalDateUtils._();

  /// Returns a normalized local date key in `YYYY-MM-DD` format.
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `YYYY-MM-DD` key into a local midnight [DateTime].
  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date key format: $key');
    }
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  /// Returns a new [DateTime] representing the local calendar day offset by [days].
  /// Safe across DST transitions because it constructs a fresh local date tuple.
  static DateTime addCalendarDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  /// Strips the time portion from [date], returning local midnight.
  static DateTime stripTime(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Returns the number of whole calendar days from [start] to [end].
  /// Safe across DST transitions by using UTC midnights for the difference.
  static int calendarDaysBetween(DateTime start, DateTime end) {
    final a = DateTime.utc(start.year, start.month, start.day);
    final b = DateTime.utc(end.year, end.month, end.day);
    return b.difference(a).inDays;
  }
}
