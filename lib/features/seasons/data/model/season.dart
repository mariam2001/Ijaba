import 'package:hijri/hijri_calendar.dart';

/// A day of the Hijri calendar (Umm al-Qura, as the `hijri` package has it).
class HijriDay {
  const HijriDay(this.year, this.month, this.day, {required this.monthLength});

  static const ramadan = 9;
  static const shawwal = 10;
  static const dhulHijjah = 12;

  final int year;
  final int month;
  final int day;

  /// 29 or 30.
  final int monthLength;

  @override
  bool operator ==(Object other) =>
      other is HijriDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day';
}

/// What the Hijri calendar brings to a dua day — a day from its Fajr to the
/// next, so its night (after Maghrib) is the eve of [tomorrow], as nights
/// are counted in Islam: the night of the 21st follows the 20th's Maghrib.
class SeasonDay {
  const SeasonDay({required this.today, required this.tomorrow});

  final HijriDay today;
  final HijriDay tomorrow;

  /// A day of Ramadan: "قبيل الإفطار" before its Maghrib.
  bool get fasting => today.month == HijriDay.ramadan;

  /// Its night comes before a day of fasting: suhoor, before the next Fajr.
  bool get suhoorNight => tomorrow.month == HijriDay.ramadan;

  /// Ramadan's features are on (from the eve of its first day).
  bool get ramadan => fasting || suhoorNight;

  /// Its night is one of the last ten (the nights of the 21st onwards): the
  /// night's number, else null.
  int? get lastTenNight =>
      tomorrow.month == HijriDay.ramadan && tomorrow.day >= 21
      ? tomorrow.day
      : null;

  /// The first days of Eid al-Fitr.
  bool get eid => today.month == HijriDay.shawwal && today.day <= 3;

  /// The Day of Arafah, 9 Dhul Hijjah.
  bool get arafah => today.month == HijriDay.dhulHijjah && today.day == 9;
}

/// Calendar days to Hijri ones, by Umm al-Qura moved by [offsetDays]: many
/// countries begin a month a day before or after it, so the user can set
/// the difference (Settings, "التاريخ الهجري"). Pure.
class SeasonCalendar {
  const SeasonCalendar({this.offsetDays = 0});

  final int offsetDays;

  /// [day]'s date (the time is ignored) in the Hijri calendar.
  HijriDay hijriOf(DateTime day) {
    // Noon, clear of any daylight-saving edge at midnight.
    final hijri = HijriCalendar.fromDate(
      DateTime(day.year, day.month, day.day + offsetDays, 12),
    );
    return HijriDay(
      hijri.hYear,
      hijri.hMonth,
      hijri.hDay,
      monthLength: hijri.lengthOfMonth,
    );
  }

  /// The season of the dua day [day] (a local date).
  SeasonDay seasonOf(DateTime day) => SeasonDay(
    today: hijriOf(day),
    tomorrow: hijriOf(DateTime(day.year, day.month, day.day + 1)),
  );

  /// The local date that is [day] of [month] [year] in the Hijri calendar.
  DateTime dateOf(int year, int month, int day) {
    final gregorian = HijriCalendar().hijriToGregorian(year, month, day);
    return DateTime(
      gregorian.year,
      gregorian.month,
      gregorian.day - offsetDays,
    );
  }
}
