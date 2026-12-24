import 'package:ijaba/features/progress/data/model/dua_week.dart';
import 'package:ijaba/features/seasons/data/model/season.dart';

/// Ramadan's days with dua (Home's month view in Ramadan, in place of the
/// week): one mark per day of the month, from the same days as the week —
/// those with at least one window's duas finished. Pure.
class RamadanMonth {
  RamadanMonth({
    required SeasonDay season,
    required SeasonCalendar calendar,
    required Set<DateTime> doneDays,
  }) : length = season.today.monthLength,
       today = season.today.day {
    final year = season.today.year;
    marks = [
      for (var day = 1; day <= length; day++)
        _mark(
          day,
          doneDays.contains(calendar.dateOf(year, HijriDay.ramadan, day)),
        ),
    ];
  }

  /// 29 or 30.
  final int length;

  /// Today's day of Ramadan.
  final int today;

  /// The 1st first.
  late final List<DayMark> marks;

  int get done => marks
      .where((mark) => mark == DayMark.done || mark == DayMark.todayDone)
      .length;

  /// From the 21st: the last ten.
  bool get lastTen => today >= 21;

  DayMark _mark(int day, bool done) => switch ((day.compareTo(today), done)) {
    (0, true) => DayMark.todayDone,
    (0, false) => DayMark.today,
    (< 0, true) || (> 0, true) => DayMark.done,
    (< 0, false) => DayMark.missed,
    _ => DayMark.future,
  };
}
