import '../../data/models/azkar_entry.dart';

/// Lightweight bilingual UI strings helper (English / Arabic).
class AppStrings {
  final bool ar;
  const AppStrings(this.ar);

  String get appName => ar ? 'سكينة' : 'Sakinah';
  String get greeting => ar ? 'السلام عليكم' : 'As-salamu alaykum';

  // Navigation
  String get navHome => ar ? 'الرئيسية' : 'Home';
  String get navTasbeeh => ar ? 'التسبيح' : 'Tasbeeh';
  String get navAzkar => ar ? 'الأذكار' : 'Azkar';
  String get navStreak => ar ? 'السلسلة' : 'Streak';

  // Home
  String get dailyStreak => ar ? 'السلسلة اليومية' : 'Daily Streak';
  String get daysUnit => ar ? 'يوم' : 'days';
  String get dayUnit => ar ? 'يوم' : 'day';
  String daysLabel(int n) =>
      ar ? '$n يوم' : '$n ${n == 1 ? dayUnit : daysUnit}';
  String get zeroStreakMessage => ar
      ? 'ابدأ أول ذكر لك اليوم لتنطلق سلسلتك.'
      : 'Start your first dhikr today to begin your streak.';
  String get activePendingMessage => ar
      ? 'سلسلتك نشطة — حافظ عليها اليوم.'
      : 'Active — keep it going today.';
  String get goalMetToday => ar
      ? 'بارك الله فيك، أتممت هدفك اليوم!'
      : 'Daily goal completed today.';
  String get todayGoal => ar ? 'هدف اليوم' : 'Today\'s Goal';
  String get continueTasbeeh => ar ? 'متابعة التسبيح' : 'Continue Tasbeeh';
  String get tapToCount => ar ? 'اضغط للتسبيح' : 'Tap to continue';
  String get azkarCategories => ar ? 'أقسام الأذكار' : 'Azkar Categories';
  String get featuredDuaa => ar ? 'دعاء اليوم' : 'Featured Du\'aa';

  // Tasbeeh
  String get tasbeehTitle => ar ? 'المسبحة' : 'Tasbeeh';
  String get newDhikr => ar ? 'جديد +' : '+ New';
  String get target => ar ? 'الهدف' : 'Target';
  String get custom => ar ? 'مخصص' : 'Custom';
  String get undo => ar ? 'تراجع' : 'Undo';
  String get reset => ar ? 'إعادة' : 'Reset';
  String ofTarget(int? targetCount) => targetCount == null
      ? '∞'
      : (ar ? 'من $targetCount' : 'of $targetCount');
  String get tapAnywhereHint =>
      ar ? 'اضغط في أي مكان للعد' : 'Tap anywhere below to count';
  String get resetSessionTitle =>
      ar ? 'إعادة تعيين الجلسة؟' : 'Reset current session?';
  String get resetSessionBody => ar
      ? 'سيتم تصفير عداد الجلسة الحالية فقط دون مسح إجمالي اليوم أو السجل الكلي.'
      : 'This resets the current session counter to 0 without wiping today\'s count or your lifetime history.';
  String get cancel => ar ? 'إلغاء' : 'Cancel';
  String get confirm => ar ? 'تأكيد' : 'Confirm';
  String get save => ar ? 'حفظ' : 'Save';
  String get delete => ar ? 'حذف' : 'Delete';
  String get nextDhikr => ar ? 'الذكر التالي' : 'Next Dhikr';
  String get milestoneReached =>
      ar ? 'تم إتمام الهدف!' : 'Target reached!';

  // Azkar
  String get azkarTitle => ar ? 'الدعاء والأذكار' : 'Du\'aa & Azkar';
  String get searchAzkar =>
      ar ? 'ابحث في الأذكار والأدعية...' : 'Search Arabic, transliteration, meaning...';
  String get bookmarksTab => ar ? 'المحفوظات' : 'Bookmarks';
  String get allTab => ar ? 'الكل' : 'All';
  String get noBookmarksTitle =>
      ar ? 'لا توجد محفوظات بعد' : 'No bookmarks yet';
  String get noBookmarksBody => ar
      ? 'اضغط على أيقونة الحفظ على أي دعاء أو ذكر لإضافته هنا.'
      : 'Tap the bookmark icon on any Du\'aa or Zikr to save it for quick access.';
  String get noSearchResults =>
      ar ? 'لا توجد نتائج مطابقة.' : 'No matching entries found.';
  String get copied => ar ? 'تم النسخ إلى الحافظة' : 'Copied to clipboard';

  String categoryLabel(AzkarCategory category) {
    switch (category) {
      case AzkarCategory.morning:
        return ar ? 'أذكار الصباح' : 'Morning Azkar';
      case AzkarCategory.evening:
        return ar ? 'أذكار المساء' : 'Evening Azkar';
      case AzkarCategory.afterPrayer:
        return ar ? 'أذكار بعد الصلاة' : 'After Prayer';
      case AzkarCategory.sleepAndWaking:
        return ar ? 'النوم والاستيقاظ' : 'Sleep & Waking';
      case AzkarCategory.forgiveness:
        return ar ? 'الاستغفار' : 'Forgiveness';
      case AzkarCategory.protectionAndTravel:
        return ar ? 'الحفظ والسفر' : 'Protection & Travel';
      case AzkarCategory.propheticDuaas:
        return ar ? 'أدعية نبوية' : 'Prophetic Du\'aas';
    }
  }

  // Streak
  String get streakTitle => ar ? 'السلسلة والتقدم' : 'Streak & Progress';
  String get currentStreak => ar ? 'السلسلة الحالية' : 'Current Streak';
  String get longestStreak => ar ? 'أطول سلسلة' : 'Longest Streak';
  String get totalDhikr => ar ? 'إجمالي الأذكار' : 'Total Dhikr';
  String get activityCalendar => ar ? 'سجل النشاط' : 'Activity Calendar';
  String get noActivityRecorded =>
      ar ? 'لا يوجد نشاط مسجل في هذا اليوم.' : 'No activity recorded for this day.';
  String get breakdownByDhikr => ar ? 'التفصيل حسب الذكر' : 'Breakdown by Dhikr';
  String get noBreakdownYet => ar
      ? 'ابدأ التسبيح ليظهر تفصيل أذكارك هنا.'
      : 'Begin reciting dhikr to see your lifetime breakdown here.';
  String get azkarCompleted => ar ? 'الأذكار المكتملة' : 'Azkar repetitions';

  // Settings
  String get settingsTitle => ar ? 'الإعدادات' : 'Settings';
  String get appearance => ar ? 'المظهر' : 'Appearance';
  String get themeSystem => ar ? 'تلقائي' : 'System';
  String get themeLight => ar ? 'فاتح' : 'Light';
  String get themeDark => ar ? 'داكن' : 'Dark';
  String get language => ar ? 'اللغة' : 'Language';
  String get readingPreferences => ar ? 'تفضيلات القراءة' : 'Reading Preferences';
  String get arabicFontSize => ar ? 'حجم الخط العربي' : 'Arabic Font Size';
  String get showTransliteration =>
      ar ? 'إظهار النطق اللاتيني' : 'Show Transliteration';
  String get showTranslation => ar ? 'إظهار الترجمة' : 'Show Translation';
  String get tasbeehFeedback => ar ? 'تفاعل المسبحة' : 'Tasbeeh Feedback';
  String get haptics => ar ? 'الاهتزاز (Haptics)' : 'Haptic Feedback';
  String get soundEffects => ar ? 'المؤثرات الصوتية' : 'Sound Effect';
  String get fullScreenTap =>
      ar ? 'منطقة الضغط لكامل الشاشة' : 'Full-Screen Tap Area';
  String get streakAndGoal => ar ? 'السلسلة والهدف اليومي' : 'Streak & Goal';
  String get dailyGoal => ar ? 'الهدف اليومي للذكر' : 'Daily Dhikr Goal';
  String get countAzkarTowardStreak => ar
      ? 'احتساب الأذكار ضمن السلسلة اليومية'
      : 'Count Azkar toward Daily Streak';
  String get dataManagement => ar ? 'إدارة البيانات' : 'Data Management';
  String get resetAllProgress =>
      ar ? 'مسح جميع البيانات والتقدم' : 'Reset All Progress';
  String get resetAllSubtitle => ar
      ? 'إعادة تعيين العدادات والسلسلة والمحفوظات إلى الصفر.'
      : 'Resets every count, log, bookmark, and streak back to 0.';
  String get resetStep1Title =>
      ar ? 'هل تريد إعادة تعيين كل شيء؟' : 'Reset all progress?';
  String get resetStep1Body => ar
      ? 'سيؤدي هذا إلى حذف جميع أذكارك وسجلات الأيام والمحفوظات والأذكار المخصصة.'
      : 'This will erase all dhikr totals, calendar logs, bookmarks, and custom dhikr items.';
  String get resetStep2Title =>
      ar ? 'تأكيد نهائي' : 'Final Confirmation';
  String get resetStep2Body => ar
      ? 'لا يمكن التراجع عن هذا الإجراء. هل أنت متأكد؟'
      : 'This action cannot be undone. Are you sure you want to reset everything to zero?';
  String get resetConfirmed =>
      ar ? 'تمت إعادة تعيين جميع البيانات إلى الصفر.' : 'All progress has been reset to zero.';
}
