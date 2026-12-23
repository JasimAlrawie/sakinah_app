import 'package:hijri/hijri_calendar.dart';

/// Offline local Hijri date formatter using the `hijri` package.
class HijriHelper {
  HijriHelper._();

  static const List<String> _englishMonths = [
    'Muharram',
    'Safar',
    'Rabi\' al-Awwal',
    'Rabi\' al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  static const List<String> _arabicMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  /// Computes and formats the Hijri date for [date] in English or Arabic.
  static String format(DateTime date, {bool arabic = false}) {
    final hijri = HijriCalendar.fromDate(date);
    final monthIndex = (hijri.hMonth - 1).clamp(0, 11);
    if (arabic) {
      return '${hijri.hDay} ${_arabicMonths[monthIndex]} ${hijri.hYear} هـ';
    }
    return '${hijri.hDay} ${_englishMonths[monthIndex]} ${hijri.hYear} AH';
  }
}
