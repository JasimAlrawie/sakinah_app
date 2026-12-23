import '../../data/models/azkar_entry.dart';

/// Static authentic reference library of Du'aa and Azkar.
/// Completion counters are never stored here—every item starts strictly at `0 / N`.
class AzkarLibrary {
  AzkarLibrary._();

  static const List<AzkarEntry> entries = [
    // --- Morning Azkar ---
    AzkarEntry(
      id: 'morning_1',
      category: AzkarCategory.morning,
      titleEn: 'Ayat al-Kursi',
      titleAr: 'آية الكرسي',
      arabicText:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      transliteration:
          'Allahu la ilaha illa huwal-Hayyul-Qayyum. La ta\'khudhuhu sinatun wa la nawm...',
      translation:
          'Allah—there is no deity except Him, the Ever-Living, the Sustainer of all existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great.',
      reference: 'Surah Al-Baqarah 2:255',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'morning_2',
      category: AzkarCategory.morning,
      titleEn: 'Entering the Morning',
      titleAr: 'أصبحنا وأصبح الملك لله',
      arabicText:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration:
          'Asbahna wa asbahal-mulku lillah, walhamdu lillah, la ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu wa huwa \'ala kulli shay\'in qadir.',
      translation:
          'We have reached the morning and at this very time all sovereignty belongs to Allah, and all praise is for Allah. None has the right to be worshipped except Allah alone, without partner; to Him belongs all sovereignty and praise, and He is over all things omnipotent.',
      reference: 'Sahih Muslim',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'morning_3',
      category: AzkarCategory.morning,
      titleEn: 'Seeking Beneficial Knowledge',
      titleAr: 'سؤال العلم النافع',
      arabicText:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا.',
      transliteration:
          'Allahumma inni as\'aluka \'ilman nafi\'an, wa rizqan tayyiban, wa \'amalan mutaqabbalan.',
      translation:
          'O Allah, I ask You for beneficial knowledge, goodly provision, and acceptable deeds.',
      reference: 'Sunan Ibn Majah',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'morning_4',
      category: AzkarCategory.morning,
      titleEn: 'Contentment with Allah',
      titleAr: 'الرضا بالله رباً',
      arabicText:
          'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
      transliteration:
          'Raditu billahi rabban, wa bil-islami dinan, wa bi Muhammadin (sallallahu \'alayhi wa sallam) nabiyyan.',
      translation:
          'I am pleased with Allah as a Lord, with Islam as a religion, and with Muhammad (peace and blessings be upon him) as a Prophet.',
      reference: 'Sunan Abi Dawud',
      targetCount: 3,
    ),
    AzkarEntry(
      id: 'morning_5',
      category: AzkarCategory.morning,
      titleEn: 'Sufficiency in Allah',
      titleAr: 'حسبي الله لا إله إلا هو',
      arabicText:
          'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ ۖ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
      transliteration:
          'Hasbiyallahu la ilaha illa hu, \'alayhi tawakkaltu wa huwa Rabbul-\'Arshil-\'Azim.',
      translation:
          'Sufficient for me is Allah; there is no deity except Him. On Him I have relied, and He is the Lord of the Great Throne.',
      reference: 'Surah At-Tawbah 9:129',
      targetCount: 7,
    ),

    // --- Evening Azkar ---
    AzkarEntry(
      id: 'evening_1',
      category: AzkarCategory.evening,
      titleEn: 'Entering the Evening',
      titleAr: 'أمسينا وأمسى الملك لله',
      arabicText:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
      transliteration:
          'Amsayna wa amsal-mulku lillah, walhamdu lillah, la ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu wa huwa \'ala kulli shay\'in qadir.',
      translation:
          'We have reached the evening and at this very time all sovereignty belongs to Allah, and all praise is for Allah. None has the right to be worshipped except Allah alone, without partner; to Him belongs all sovereignty and praise, and He is over all things omnipotent.',
      reference: 'Sahih Muslim',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'evening_2',
      category: AzkarCategory.evening,
      titleEn: 'In the Name of Allah',
      titleAr: 'بسم الله الذي لا يضر مع اسمه شيء',
      arabicText:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\'asmihi shay\'un fil-ardi wa la fis-sama\'i wa huwas-Sami\'ul-\'Alim.',
      translation:
          'In the name of Allah, with whose name nothing is harmed on earth nor in the heavens, and He is the All-Hearing, the All-Knowing.',
      reference: 'Sunan Abi Dawud / At-Tirmidhi',
      targetCount: 3,
    ),
    AzkarEntry(
      id: 'evening_3',
      category: AzkarCategory.evening,
      titleEn: 'Well-being in Body and Soul',
      titleAr: 'اللهم عافني في بدني',
      arabicText:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.',
      transliteration:
          'Allahumma \'afini fi badani, Allahumma \'afini fi sam\'i, Allahumma \'afini fi basari, la ilaha illa ant.',
      translation:
          'O Allah, grant me health in my body. O Allah, grant me health in my hearing. O Allah, grant me health in my sight. None has the right to be worshipped except You.',
      reference: 'Sunan Abi Dawud',
      targetCount: 3,
    ),

    // --- After Prayer ---
    AzkarEntry(
      id: 'after_prayer_1',
      category: AzkarCategory.afterPrayer,
      titleEn: 'Seeking Forgiveness After Salam',
      titleAr: 'الاستغفار بعد السلام',
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ (ثَلَاثًا) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
      transliteration:
          'Astaghfirullah (3x). Allahumma antas-Salamu wa minkas-Salam, tabarakta ya Dhal-Jalali wal-Ikram.',
      translation:
          'I seek the forgiveness of Allah (three times). O Allah, You are Peace and from You comes peace. Blessed are You, O Possessor of majesty and honor.',
      reference: 'Sahih Muslim',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'after_prayer_2',
      category: AzkarCategory.afterPrayer,
      titleEn: 'SubhanAllah (33×)',
      titleAr: 'سبحان الله',
      arabicText: 'سُبْحَانَ اللَّهِ.',
      transliteration: 'SubhanAllah.',
      translation: 'Glory be to Allah.',
      reference: 'Sahih Muslim',
      targetCount: 33,
    ),
    AzkarEntry(
      id: 'after_prayer_3',
      category: AzkarCategory.afterPrayer,
      titleEn: 'Alhamdulillah (33×)',
      titleAr: 'الحمد لله',
      arabicText: 'الْحَمْدُ لِلَّهِ.',
      transliteration: 'Alhamdulillah.',
      translation: 'All praise is due to Allah.',
      reference: 'Sahih Muslim',
      targetCount: 33,
    ),
    AzkarEntry(
      id: 'after_prayer_4',
      category: AzkarCategory.afterPrayer,
      titleEn: 'Allahu Akbar (33×)',
      titleAr: 'الله أكبر',
      arabicText: 'اللَّهُ أَكْبَرُ.',
      transliteration: 'Allahu Akbar.',
      translation: 'Allah is the Greatest.',
      reference: 'Sahih Muslim',
      targetCount: 33,
    ),

    // --- Sleep & Waking ---
    AzkarEntry(
      id: 'sleep_1',
      category: AzkarCategory.sleepAndWaking,
      titleEn: 'Before Sleeping',
      titleAr: 'دعاء النوم',
      arabicText: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
      transliteration: 'Bismika Allahumma amutu wa ahya.',
      translation: 'In Your name, O Allah, I die and I live.',
      reference: 'Sahih al-Bukhari',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'sleep_2',
      category: AzkarCategory.sleepAndWaking,
      titleEn: 'Upon Waking Up',
      titleAr: 'دعاء الاستيقاظ',
      arabicText:
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
      transliteration:
          'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilayhin-nushur.',
      translation:
          'All praise is for Allah who gave us life after having taken it from us, and unto Him is the resurrection.',
      reference: 'Sahih al-Bukhari',
      targetCount: 1,
    ),

    // --- Forgiveness (Istighfar) ---
    AzkarEntry(
      id: 'istighfar_1',
      category: AzkarCategory.forgiveness,
      titleEn: 'Sayyid al-Istighfar',
      titleAr: 'سيد الاستغفار',
      arabicText:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      transliteration:
          'Allahumma anta Rabbi la ilaha illa ant, khalaqtani wa ana \'abduk, wa ana \'ala \'ahdika wa wa\'dika mastata\'t, a\'udhu bika min sharri ma sana\'t, abu\'u laka bini\'matika \'alayya, wa abu\'u bidhanbi faghfir li fa\'innahu la yaghfirudh-dhunuba illa ant.',
      translation:
          'O Allah, You are my Lord; none has the right to be worshipped except You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for verily none can forgive sins except You.',
      reference: 'Sahih al-Bukhari',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'istighfar_2',
      category: AzkarCategory.forgiveness,
      titleEn: 'Seeking Forgiveness & Repentance',
      titleAr: 'أستغفر الله العظيم وأتوب إليه',
      arabicText:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.',
      transliteration: 'Astaghfirullaha al-\'Azim wa atubu ilayh.',
      translation:
          'I seek the forgiveness of Allah the Almighty and repent to Him.',
      reference: 'Sahih al-Bukhari',
      targetCount: 100,
    ),

    // --- Protection & Travel ---
    AzkarEntry(
      id: 'protection_1',
      category: AzkarCategory.protectionAndTravel,
      titleEn: 'Refuge in Perfect Words',
      titleAr: 'أعوذ بكلمات الله التامات',
      arabicText:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
      transliteration:
          'A\'udhu bikalimatillahit-tammati min sharri ma khalaq.',
      translation:
          'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      reference: 'Sahih Muslim',
      targetCount: 3,
    ),
    AzkarEntry(
      id: 'protection_2',
      category: AzkarCategory.protectionAndTravel,
      titleEn: 'Du\'aa for Traveling',
      titleAr: 'دعاء السفر',
      arabicText:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَىٰ رَبِّنَا لَمُنقَلِبُونَ.',
      transliteration:
          'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila Rabbina lamunqalibun.',
      translation:
          'Glory be to Him who has subjected this to us, and we could never have had it by our efforts. And verily, to our Lord we indeed are to return.',
      reference: 'Surah Az-Zukhruf 43:13–14',
      targetCount: 1,
    ),

    // --- General / Prophetic Du'aas ---
    AzkarEntry(
      id: 'prophetic_1',
      category: AzkarCategory.propheticDuaas,
      titleEn: 'Good in This World & Hereafter',
      titleAr: 'ربنا آتنا في الدنيا حسنة',
      arabicText:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ.',
      transliteration:
          'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina \'adhaban-nar.',
      translation:
          'Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
      reference: 'Surah Al-Baqarah 2:201',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'prophetic_2',
      category: AzkarCategory.propheticDuaas,
      titleEn: 'Steadfastness of the Heart',
      titleAr: 'يا مقلب القلوب',
      arabicText:
          'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ.',
      transliteration: 'Ya Muqallibal-qulub, thabbit qalbi \'ala dinik.',
      translation: 'O Turner of the hearts, keep my heart firm upon Your religion.',
      reference: 'Jami\' at-Tirmidhi',
      targetCount: 1,
    ),
    AzkarEntry(
      id: 'prophetic_3',
      category: AzkarCategory.propheticDuaas,
      titleEn: 'Ease in Affairs',
      titleAr: 'رب اشرح لي صدري',
      arabicText:
          'رَبِّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي.',
      transliteration: 'Rabbishrah li sadri, wa yassir li amri.',
      translation: 'My Lord, expand for me my breast, and ease for me my task.',
      reference: 'Surah Ta-Ha 20:25–26',
      targetCount: 1,
    ),
  ];

  static List<AzkarEntry> byCategory(AzkarCategory category) {
    return entries.where((e) => e.category == category).toList(growable: false);
  }

  /// Deterministically cycles through authentic Du'aas by local day of year.
  static AzkarEntry featuredForDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final index = dayOfYear.abs() % entries.length;
    return entries[index];
  }
}
