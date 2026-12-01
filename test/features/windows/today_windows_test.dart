import 'package:flutter_test/flutter_test.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/data/model/today_windows.dart';

import '../../helpers/synthetic_day.dart';

void main() {
  // Synthetic days: Fajr 05:00, sunrise 06:30, Dhuhr 12:00, Asr 15:00,
  // Maghrib 17:00, Isha 18:30; last third 01:00–05:00 the next morning.
  final days = [
    syntheticDay(2026, 10, 22),
    syntheticDay(2026, 10, 23), // a Friday
    syntheticDay(2026, 10, 24),
  ];

  TodayWindows at(DateTime now) => TodayWindows.at(now, days: days);

  test("yesterday's last third is open after midnight and featured", () {
    final today = at(DateTime.utc(2026, 10, 23, 2));

    expect(today.featured?.type, DuaWindowType.lastThirdOfNight);
    expect(today.featured?.end, DateTime.utc(2026, 10, 23, 5));
    // Until Fajr it is still the 22nd: the night ends its day.
    expect(today.day, DateTime(2026, 10, 22));
    expect(today.windows.last, today.featured);
  });

  test("lists the day's windows, from its Fajr, by start time", () {
    final today = at(DateTime.utc(2026, 10, 23, 7));
    final starts = today.windows.map((window) => window.start).toList();

    expect(today.day, DateTime(2026, 10, 23));
    expect(starts, orderedEquals([...starts]..sort()));
    // From Fajr's adhan to the last third, which ends at the next Fajr.
    expect(starts.first, DateTime.utc(2026, 10, 23, 5));
    expect(today.windows.last.type, DuaWindowType.lastThirdOfNight);
    expect(today.windows.last.end, DateTime.utc(2026, 10, 24, 5));
  });

  test('overlapping windows: the Friday hour outranks evening adhkar', () {
    // 16:30 Friday: evening adhkar (15:00–17:00) and the Friday hour
    // (16:00–17:00) are both open.
    final today = at(DateTime.utc(2026, 10, 23, 16, 30));
    expect(today.featured?.type, DuaWindowType.fridayHour);
    // The hero card has both, to swipe between.
    expect(today.hero.map((window) => window.type), [
      DuaWindowType.fridayHour,
      DuaWindowType.eveningAdhkar,
    ]);
  });

  test('with nothing open, the next window is featured', () {
    // 07:00: morning adhkar ended at sunrise; next is after Dhuhr at 12:25.
    final today = at(DateTime.utc(2026, 10, 23, 7));

    expect(today.featured?.type, DuaWindowType.afterPrayer);
    expect(today.featured?.start, DateTime.utc(2026, 10, 23, 12, 25));
    expect(today.hero, hasLength(1));
  });
}
