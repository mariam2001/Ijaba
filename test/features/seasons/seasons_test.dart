import 'package:flutter_test/flutter_test.dart';
import 'package:ijaba/features/alerts/data/datasource/alert_planner.dart';
import 'package:ijaba/features/alerts/data/datasource/alert_text.dart';
import 'package:ijaba/features/home/data/reminders.dart';
import 'package:ijaba/features/progress/data/model/dua_week.dart';
import 'package:ijaba/features/progress/data/model/ramadan_month.dart';
import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/features/seasons/presentation/season_card.dart';
import 'package:ijaba/features/settings/presentation/widgets/season_sheets.dart';
import 'package:ijaba/features/windows/data/datasource/window_calculator.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

import '../../helpers/synthetic_day.dart';

/// Ramadan 1448 by Umm al-Qura: 29 days from 8 February 2027; Eid on 9
/// March; the Day of Arafah on 15 May.
void main() {
  const calendar = SeasonCalendar();

  group('the calendar', () {
    test('Ramadan 1448 begins on 8 February 2027, its eve the day before', () {
      final eve = calendar.seasonOf(DateTime(2027, 2, 7));
      expect(eve.fasting, isFalse);
      expect(eve.suhoorNight, isTrue);
      expect(eve.ramadan, isTrue);

      final first = calendar.seasonOf(DateTime(2027, 2, 8));
      expect(first.today, const HijriDay(1448, 9, 1, monthLength: 29));
      expect(first.fasting, isTrue);
      expect(first.today.monthLength, 29);
    });

    test('the last ten nights: the night of the 21st follows the 20th', () {
      final twentieth = calendar.seasonOf(DateTime(2027, 2, 27));
      expect(twentieth.today.day, 20);
      expect(twentieth.lastTenNight, 21);
      expect(calendar.seasonOf(DateTime(2027, 2, 26)).lastTenNight, isNull);
      // The last day of the fast: its night is Eid's eve.
      final last = calendar.seasonOf(DateTime(2027, 3, 8));
      expect(last.fasting, isTrue);
      expect(last.suhoorNight, isFalse);
      expect(last.lastTenNight, isNull);
    });

    test('Eid and Arafah', () {
      expect(calendar.seasonOf(DateTime(2027, 3, 9)).eid, isTrue);
      expect(calendar.seasonOf(DateTime(2027, 5, 15)).arafah, isTrue);
      expect(calendar.seasonOf(DateTime(2027, 5, 14)).arafah, isFalse);
    });

    test('a country a day behind Umm al-Qura begins a day later', () {
      const behind = SeasonCalendar(offsetDays: -1);
      expect(behind.seasonOf(DateTime(2027, 2, 8)).fasting, isFalse);
      expect(behind.seasonOf(DateTime(2027, 2, 9)).today.day, 1);
      expect(behind.dateOf(1448, 9, 1), DateTime(2027, 2, 9));
    });

    test('an ordinary day brings nothing', () {
      final day = calendar.seasonOf(DateTime(2026, 12, 24));
      expect(day.ramadan || day.eid || day.arafah, isFalse);
      expect(day.lastTenNight, isNull);
    });
  });

  group('the windows', () {
    const calculator = WindowCalculator();
    List<DuaWindowType> types(int y, int m, int d) => [
      for (final window in calculator.windowsFor(syntheticDay(y, m, d)))
        window.type,
    ];

    test('a day of Ramadan: before iftar, and suhoor before the next fast', () {
      final windows = calculator.windowsFor(syntheticDay(2027, 2, 8));
      final iftar = windows.singleWhere((w) => w.type == DuaWindowType.iftar);
      // 30 minutes before Maghrib (17:00 on the synthetic day), to Maghrib.
      expect(iftar.start, DateTime.utc(2027, 2, 8, 16, 30));
      expect(iftar.end, DateTime.utc(2027, 2, 8, 17));
      final suhoor = windows.singleWhere(
        (w) => w.type == DuaWindowType.suhoor,
      );
      expect(suhoor.start, DateTime.utc(2027, 2, 9, 4, 30));
      expect(suhoor.end, DateTime.utc(2027, 2, 9, 5));
      expect(types(2027, 2, 8), isNot(contains(DuaWindowType.qadrNight)));
    });

    test('the eve: suhoor only; a night of the last ten: Isha to Fajr', () {
      expect(types(2027, 2, 7), contains(DuaWindowType.suhoor));
      expect(types(2027, 2, 7), isNot(contains(DuaWindowType.iftar)));

      final night = calculator
          .windowsFor(syntheticDay(2027, 3, 3))
          .singleWhere((w) => w.type == DuaWindowType.qadrNight);
      expect(night.ramadanNight, 25);
      expect(night.start, DateTime.utc(2027, 3, 3, 18, 30));
      expect(night.end, DateTime.utc(2027, 3, 4, 5));
    });

    test('Arafah, Fajr to Maghrib; nothing seasonal on other days', () {
      final arafah = calculator
          .windowsFor(syntheticDay(2027, 5, 15))
          .singleWhere((w) => w.type == DuaWindowType.arafah);
      expect(arafah.start, DateTime.utc(2027, 5, 15, 5));
      expect(arafah.end, DateTime.utc(2027, 5, 15, 17));

      const seasonal = {
        DuaWindowType.iftar,
        DuaWindowType.suhoor,
        DuaWindowType.qadrNight,
        DuaWindowType.arafah,
      };
      expect(types(2026, 12, 24).toSet().intersection(seasonal), isEmpty);
    });

    test('Ramadan alerts are planned on their own', () {
      final alerts = const AlertPlanner().plan(
        days: [syntheticDay(2027, 3, 4)],
        enabled: {DuaWindowType.iftar, DuaWindowType.qadrNight},
        now: DateTime.utc(2027, 3, 4),
      );
      expect(alerts.map((a) => a.windows.single.type), [
        DuaWindowType.iftar,
        DuaWindowType.qadrNight,
      ]);
    });
  });

  test('the alerts name the night, and mark the odd ones', () {
    final text = AlertText(
      translate: (key, {namedArgs}) =>
          namedArgs == null ? key : '$key ${namedArgs['night']}',
      formatTime: (instant) => '${instant.hour}',
    );
    final alerts = const AlertPlanner().plan(
      days: [syntheticDay(2027, 3, 3), syntheticDay(2027, 3, 4)],
      enabled: {DuaWindowType.qadrNight},
      now: DateTime.utc(2027, 3, 3),
    );
    expect(
      text.title(alerts[0]),
      '${LocaleKeys.warm_alerts_qadr_odd_title} 25',
    );
    expect(text.title(alerts[1]), '${LocaleKeys.warm_alerts_qadr_title} 26');
    expect(text.body(alerts[0]), LocaleKeys.warm_alerts_qadr_body);
  });

  test('the reminders follow the season', () {
    expect(
      remindersFor(calendar.seasonOf(DateTime(2026, 12, 24))),
      same(generalReminders),
    );
    expect(
      remindersFor(calendar.seasonOf(DateTime(2027, 2, 10))),
      same(ramadanReminders),
    );
    expect(
      remindersFor(calendar.seasonOf(DateTime(2027, 3, 4))).first,
      lastTenReminders.first,
    );
    expect(
      remindersFor(calendar.seasonOf(DateTime(2027, 5, 15))).first,
      arafahReminders.first,
    );
  });

  test('the month: done, missed, today and the days to come', () {
    // The 10th of Ramadan: 17 February 2027.
    final month = RamadanMonth(
      season: calendar.seasonOf(DateTime(2027, 2, 17)),
      calendar: calendar,
      doneDays: {
        DateTime(2027, 2, 8),
        DateTime(2027, 2, 9),
        DateTime(2027, 2, 17),
      },
    );
    expect(month.length, 29);
    expect(month.marks.take(3), [DayMark.done, DayMark.done, DayMark.missed]);
    expect(month.marks[9], DayMark.todayDone);
    expect(month.marks[10], DayMark.future);
    expect(month.done, 3);
    expect(month.lastTen, isFalse);
  });

  group('the season cards', () {
    test("Ramadan's from its eve, the last ten's after, once each", () {
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2027, 2, 7)), {}),
        (SeasonCard.ramadan, 'ramadan-1448'),
      );
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2027, 2, 27)), {}),
        (SeasonCard.lastTen, 'lastTen-1448'),
      );
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2027, 2, 10)), {
          'ramadan-1448',
        }),
        isNull,
      );
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2026, 12, 24)), {}),
        isNull,
      );
    });

    test('Eid and Arafah', () {
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2027, 3, 9)), {})?.$1,
        SeasonCard.eid,
      );
      expect(
        SeasonCard.of(calendar.seasonOf(DateTime(2027, 5, 15)), {})?.$1,
        SeasonCard.arafah,
      );
    });
  });

  test("the developer's preview lands on the day asked for", () {
    final today = DateTime(2026, 12, 24);
    final shift = previewShift(today, month: 9, day: 1, offset: 0);
    expect(
      SeasonCalendar(offsetDays: shift).seasonOf(today).today,
      const HijriDay(1448, 9, 1, monthLength: 29),
    );
  });
}
