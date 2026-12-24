import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// A verse or hadith for Home's reminder card. Verses are cut from the
/// Quran text (api.alquran.cloud, "quran-simple"), ending at a pause mark;
/// hadith from the collections' text (sunnah.com's, as the hadith-api
/// mirror serves it). Sources and gradings: docs/DUA_SOURCES.md.
class Reminder {
  const Reminder({
    required this.arabic,
    required this.sourceKey,
    required this.meaningKey,
  });

  final String arabic;
  final String sourceKey;

  /// English only: Arabic mode shows the verse alone.
  final String meaningKey;
}

/// The year's: the card shows one, a different one each time the app opens
/// (the design's "يتجدّد كلما فتحت التطبيق"); the first is the design's.
const generalReminders = [
  Reminder(
    // Al-Baqarah 2:186, to the first pause.
    arabic: 'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ',
    sourceKey: LocaleKeys.reminders_near_source,
    meaningKey: LocaleKeys.reminders_near_meaning,
  ),
  Reminder(
    // Ghafir 40:60, to the first pause.
    arabic: 'وَقَالَ رَبُّكُمُ ادْعُونِي أَسْتَجِبْ لَكُمْ',
    sourceKey: LocaleKeys.reminders_call_source,
    meaningKey: LocaleKeys.reminders_call_meaning,
  ),
  Reminder(
    // Al-A'raf 7:55, to the first pause.
    arabic: 'ادْعُوا رَبَّكُمْ تَضَرُّعًا وَخُفْيَةً',
    sourceKey: LocaleKeys.reminders_humbly_source,
    meaningKey: LocaleKeys.reminders_humbly_meaning,
  ),

  Reminder(
    // Tirmidhi 3372, Abu Dawud 1479.
    arabic: 'الدُّعَاءُ هُوَ الْعِبَادَةُ',
    sourceKey: LocaleKeys.reminders_worship_source,
    meaningKey: LocaleKeys.reminders_worship_meaning,
  ),
  Reminder(
    // Tirmidhi 3382.
    arabic:
        'مَنْ سَرَّهُ أَنْ يَسْتَجِيبَ اللَّهُ لَهُ عِنْدَ الشَّدَائِدِ وَالْكُرَبِ فَلْيُكْثِرِ الدُّعَاءَ فِي الرَّخَاءِ',
    sourceKey: LocaleKeys.reminders_ease_source,
    meaningKey: LocaleKeys.reminders_ease_meaning,
  ),
  Reminder(
    // Tirmidhi 2139, to the first clause.
    arabic: 'لاَ يَرُدُّ الْقَضَاءَ إِلاَّ الدُّعَاءُ',
    sourceKey: LocaleKeys.reminders_decree_source,
    meaningKey: LocaleKeys.reminders_decree_meaning,
  ),
];

/// In Ramadan (from its eve).
const ramadanReminders = [
  Reminder(
    // Al-Baqarah 2:185, to the first pause.
    arabic:
        'شَهْرُ رَمَضَانَ الَّذِي أُنْزِلَ فِيهِ الْقُرْآنُ هُدًى لِلنَّاسِ وَبَيِّنَاتٍ مِنَ الْهُدَىٰ وَالْفُرْقَانِ',
    sourceKey: LocaleKeys.reminders_month_source,
    meaningKey: LocaleKeys.reminders_month_meaning,
  ),
  Reminder(
    // Al-Baqarah 2:186, to the second pause: right after the fasting verses.
    arabic:
        'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
    sourceKey: LocaleKeys.reminders_near_full_source,
    meaningKey: LocaleKeys.reminders_near_full_meaning,
  ),
  Reminder(
    // Al-Bayhaqi; Sahih al-Jami' 3032.
    arabic:
        'ثلاثُ دَعواتٍ لا تُرَدُّ: دعوةُ الوالِدِ لِولدِهِ، ودعوةُ الصائِمِ، ودعوةُ المسافِرِ',
    sourceKey: LocaleKeys.reminders_fasting_source,
    meaningKey: LocaleKeys.reminders_fasting_meaning,
  ),
  Reminder(
    // Bukhari 1899.
    arabic:
        'إِذَا دَخَلَ شَهْرُ رَمَضَانَ فُتِّحَتْ أَبْوَابُ السَّمَاءِ، وَغُلِّقَتْ أَبْوَابُ جَهَنَّمَ، وَسُلْسِلَتِ الشَّيَاطِينُ',
    sourceKey: LocaleKeys.reminders_gates_source,
    meaningKey: LocaleKeys.reminders_gates_meaning,
  ),
  Reminder(
    // Bukhari 1923.
    arabic: 'تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً',
    sourceKey: LocaleKeys.reminders_suhoor_source,
    meaningKey: LocaleKeys.reminders_suhoor_meaning,
  ),
  Reminder(
    // Adh-Dhariyat 51:18.
    arabic: 'وَبِالْأَسْحَارِ هُمْ يَسْتَغْفِرُونَ',
    sourceKey: LocaleKeys.reminders_sahar_source,
    meaningKey: LocaleKeys.reminders_sahar_meaning,
  ),
  Reminder(
    // Bukhari 1901, second clause (its opening «وَ» dropped).
    arabic:
        'مَنْ صَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
    sourceKey: LocaleKeys.reminders_forgiven_source,
    meaningKey: LocaleKeys.reminders_forgiven_meaning,
  ),
];

/// In the last ten nights, before the rest of Ramadan's (the odd-nights
/// hadith last: it is the season card's).
const lastTenReminders = [
  Reminder(
    // Bukhari 1901, first clause.
    arabic:
        'مَنْ قَامَ لَيْلَةَ الْقَدْرِ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
    sourceKey: LocaleKeys.reminders_qiyam_source,
    meaningKey: LocaleKeys.reminders_qiyam_meaning,
  ),
  Reminder(
    // Al-Qadr 97:3.
    arabic: 'لَيْلَةُ الْقَدْرِ خَيْرٌ مِنْ أَلْفِ شَهْرٍ',
    sourceKey: LocaleKeys.reminders_qadr_source,
    meaningKey: LocaleKeys.reminders_qadr_meaning,
  ),
  Reminder(
    // Bukhari 2017.
    arabic:
        'تَحَرَّوْا لَيْلَةَ الْقَدْرِ فِي الْوِتْرِ مِنَ الْعَشْرِ الأَوَاخِرِ مِنْ رَمَضَانَ',
    sourceKey: LocaleKeys.reminders_odd_source,
    meaningKey: LocaleKeys.reminders_odd_meaning,
  ),
];

/// On the Day of Arafah, before the year's.
const arafahReminders = [
  Reminder(
    // Tirmidhi 3585, to the first clause.
    arabic: 'خَيْرُ الدُّعَاءِ دُعَاءُ يَوْمِ عَرَفَةَ',
    sourceKey: LocaleKeys.reminders_arafah_source,
    meaningKey: LocaleKeys.reminders_arafah_meaning,
  ),
];

/// The reminders for [season]'s day.
List<Reminder> remindersFor(SeasonDay season) {
  if (season.lastTenNight != null) {
    return const [...lastTenReminders, ...ramadanReminders];
  }
  if (season.ramadan) return ramadanReminders;
  if (season.arafah) return const [...arafahReminders, ...generalReminders];
  return generalReminders;
}
