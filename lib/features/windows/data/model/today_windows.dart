import 'package:ijaba/features/prayer_times/data/model/prayer_day.dart';
import 'package:ijaba/features/windows/data/datasource/window_calculator.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';

/// What the Home screen shows at a given moment.
class TodayWindows {
  const TodayWindows({
    required this.day,
    required this.windows,
    this.hero = const [],
  });

  /// From [days] (yesterday, today and tomorrow, in order): the hero card's
  /// windows, and the day [now] belongs to with its windows.
  factory TodayWindows.at(
    DateTime now, {
    required List<PrayerDay> days,
    WindowCalculator calculator = const WindowCalculator(),
  }) {
    // The hero: what's open now, else the next to open within 24 hours.
    final horizon = now.add(const Duration(hours: 24));
    final coming = [
      for (final day in days)
        for (final window in calculator.windowsFor(day))
          if (window.end.isAfter(now) && window.start.isBefore(horizon)) window,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final open = coming.where((window) => window.isOpenAt(now)).toList()
      ..sort(
        (a, b) => featurePriority
            .indexOf(a.type)
            .compareTo(featurePriority.indexOf(b.type)),
      );

    // The day: from its Fajr to the next, so the night — and its last
    // third — belongs to the day before it.
    final current = days.lastWhere(
      (day) => !now.isBefore(day.fajr),
      orElse: () => days.first,
    );
    return TodayWindows(
      day: DateTime(current.date.year, current.date.month, current.date.day),
      windows: calculator.windowsFor(current).toList()
        ..sort((a, b) => a.start.compareTo(b.start)),
      hero: open.isNotEmpty ? open : [?coming.firstOrNull],
    );
  }

  /// The order of the hero card's windows when several overlap: it opens
  /// on the first.
  static const featurePriority = [
    DuaWindowType.arafah,
    DuaWindowType.lastThirdOfNight,
    DuaWindowType.qadrNight,
    DuaWindowType.iftar,
    DuaWindowType.fridayHour,
    DuaWindowType.suhoor,
    DuaWindowType.adhanToIqama,
    DuaWindowType.afterPrayer,
    DuaWindowType.morningAdhkar,
    DuaWindowType.eveningAdhkar,
  ];

  /// The day it is for duas (a local date): the calendar day from Fajr on,
  /// the day before until then. Finished windows are recorded for it.
  final DateTime day;

  /// [day]'s windows, by start time — whether or not they alert. Home
  /// lists those finished or still to end.
  final List<DuaWindow> windows;

  /// What the hero card shows: the open windows by [featurePriority] (the
  /// reader swipes between them), or else the next one to open.
  final List<DuaWindow> hero;

  /// The window the hero card opens on.
  DuaWindow? get featured => hero.firstOrNull;

  /// Which of [day]'s [type] windows duas finished at [now] were for: the
  /// one open, else the last to have begun (finished late), else the next
  /// (early). It matters for the windows of every prayer.
  DuaWindow? instanceOf(DuaWindowType type, DateTime now) {
    final ofType = windows.where((window) => window.type == type);
    return ofType.where((window) => window.isOpenAt(now)).firstOrNull ??
        ofType.where((window) => !window.start.isAfter(now)).lastOrNull ??
        ofType.firstOrNull;
  }
}
