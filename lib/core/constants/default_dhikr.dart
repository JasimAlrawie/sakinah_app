import '../../data/models/dhikr_item.dart';

/// Standard built-in dhikr labels.
/// Per the strict zero-state rule, every item starts with `currentSessionCount: 0`.
class DefaultDhikr {
  DefaultDhikr._();

  static List<DhikrItem> get items => const [
        DhikrItem(
          id: 'subhanallah',
          arabicText: 'سُبْحَانَ اللَّهِ',
          transliteration: 'SubhanAllah',
          translation: 'Glory be to Allah',
          targetCount: 33,
          currentSessionCount: 0,
        ),
        DhikrItem(
          id: 'alhamdulillah',
          arabicText: 'الْحَمْدُ لِلَّهِ',
          transliteration: 'Alhamdulillah',
          translation: 'All praise is due to Allah',
          targetCount: 33,
          currentSessionCount: 0,
        ),
        DhikrItem(
          id: 'allahu_akbar',
          arabicText: 'اللَّهُ أَكْبَرُ',
          transliteration: 'Allahu Akbar',
          translation: 'Allah is the Greatest',
          targetCount: 33,
          currentSessionCount: 0,
        ),
        DhikrItem(
          id: 'la_ilaha_illallah',
          arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ',
          transliteration: 'La ilaha illallah',
          translation: 'There is no deity worthy of worship except Allah',
          targetCount: 100,
          currentSessionCount: 0,
        ),
        DhikrItem(
          id: 'astaghfirullah',
          arabicText: 'أَسْتَغْفِرُ اللَّهَ',
          transliteration: 'Astaghfirullah',
          translation: 'I seek forgiveness from Allah',
          targetCount: 100,
          currentSessionCount: 0,
        ),
        DhikrItem(
          id: 'salawat',
          arabicText: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
          transliteration: 'Salawat',
          translation:
              'O Allah, send peace and blessings upon our Prophet Muhammad',
          targetCount: 100,
          currentSessionCount: 0,
        ),
      ];
}
