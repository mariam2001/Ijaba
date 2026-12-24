// Renders app screens at the Figma frame size (390 × 844, 1x) with the real
// fonts, to build/design_check/<name>.png, for side-by-side comparison with
// the design exports. Not part of the normal test run:
//
//   flutter test tool/design_check/design_check_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ijaba/app.dart';
import 'package:ijaba/config/routes/app_routes.dart';
import 'package:ijaba/config/routes/routes.dart';
import 'package:ijaba/core/controllers/clock_controller.dart';
import 'package:ijaba/core/service/local/cache/simple_cache.dart';
import 'package:ijaba/core/utils/enums.dart';
import 'package:ijaba/features/alerts/data/datasource/notification_service.dart';
import 'package:ijaba/features/duas/data/datasource/dua_catalog.dart';
import 'package:ijaba/features/duas/data/model/library_category.dart';
import 'package:ijaba/features/duas/presentation/completion.dart';
import 'package:ijaba/features/duas/presentation/controller/dua_catalog_controller.dart';
import 'package:ijaba/features/duas/presentation/dua_selection.dart';
import 'package:ijaba/features/duas/presentation/widgets/tasbih_counter.dart';
import 'package:ijaba/features/location/data/datasource/city_directory.dart';
import 'package:ijaba/features/location/data/datasource/location_service.dart';
import 'package:ijaba/features/location/data/model/saved_location.dart';
import 'package:ijaba/features/onboarding/data/datasource/device_power_settings.dart';
import 'package:ijaba/features/onboarding/presentation/pages/splash_page.dart';
import 'package:ijaba/features/prayer_times/data/model/geo_point.dart';
import 'package:ijaba/features/prayer_times/data/model/prayer.dart';
import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/features/seasons/presentation/controller/seasons_controller.dart';
import 'package:ijaba/features/settings/presentation/widgets/season_sheets.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/data/model/today_windows.dart';
import 'package:ijaba/features/windows/presentation/controller/today_windows_controller.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/helpers/fakes.dart';

Future<void> _secondDuaCountedTwice(WidgetTester tester) async {
  await tester.tap(find.byType(FilledButton).last);
  await tester.pumpAndSettle();
  for (var i = 0; i < 2; i++) {
    await tester.tap(find.byType(TasbihCounter));
    await tester.pumpAndSettle();
  }
}

/// Two duas the user might write, for the My duas renders.
final _sampleCustomDuas = jsonEncode([
  {
    'id': 'mine-1',
    'text': 'اللهم اشفِ أمي شفاءً لا يغادر سقمًا، وارزقها الصحة والعافية',
    'windows': [
      'lastThirdOfNight',
      'adhanToIqama',
      'afterPrayer',
      'fridayHour',
    ],
  },
  {
    'id': 'mine-2',
    'text': 'اللهم اهدِ أبنائي واجعلهم قرة عين لنا',
    'windows': ['lastThirdOfNight'],
  },
]);

/// Scrolls the page to its foot.
Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
  await tester.pumpAndSettle();
}

/// Steps [n] duas on with the Next button.
Future<void> Function(WidgetTester) _nextTimes(int n) => (tester) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
  }
};

/// Opens a Settings sheet by its row; [nudges] taps the first "+" (Fajr's).
Future<void> Function(WidgetTester) _openSheet(String row, {int nudges = 0}) =>
    (tester) async {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      for (var i = 0; i < nudges; i++) {
        await tester.tap(find.byTooltip('+').first);
        await tester.pumpAndSettle();
      }
    };

Future<MemoryCache> _cacheInAlexandria() async {
  final city = testCityDirectory().nearest(
    const GeoPoint(latitude: 31.2001, longitude: 29.9187),
  )!;
  final cache = MemoryCache();
  await cache.write(
    CacheKey.location,
    jsonEncode(SavedLocation.ofCity(city).toJson()),
  );
  return cache;
}

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> assets) async {
    final loader = FontLoader(name);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await family('ReadexPro', [
    for (final weight in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/ReadexPro-$weight.ttf',
  ]);
  await family('Amiri', [
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ]);
  await family('packages/lucide_icons_flutter/Lucide300', [
    'packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf',
  ]);
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
    'material_fonts/MaterialIcons-Regular.otf',
  );
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
  await iconLoader.load();
}

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    await _loadFonts();
  });

  // The states the Figma frames show: Oppo phone, steps 1–2 granted, GPS
  // already allowed and in Alexandria; Home on Friday at 03:12; the Dua
  // screen on the second of seven duas, counted twice.
  final screens = {
    '1_splash': (AppRoutes.splash, 'ar', null),
    '2_language': (AppRoutes.language, 'ar', null),
    '3_welcome': (AppRoutes.welcome, 'ar', null),
    '4_location': (AppRoutes.location, 'ar', null),
    '5_permissions': (AppRoutes.permissions, 'ar', null),
    '6_home': (AppRoutes.home, 'ar', null),
    '11_home_en': (AppRoutes.home, 'en', null),
    '7_windows': (AppRoutes.windows, 'ar', null),
    '12_windows_en': (AppRoutes.windows, 'en', null),
    '8_dua': ('/dua/lastThirdOfNight', 'ar', _secondDuaCountedTwice),
    '13_dua_en': ('/dua/lastThirdOfNight', 'en', _secondDuaCountedTwice),
    '9_library': (AppRoutes.duas, 'ar', null),
    '10_settings': (AppRoutes.settings, 'ar', null),
    // The sheets have no design yet; rendered to check them by eye.
    '14_adjust_sheet': (
      AppRoutes.settings,
      'ar',
      _openSheet('تعديل أوقات الأذان', nudges: 2),
    ),
    '15_iqama_sheet': (
      AppRoutes.settings,
      'ar',
      _openSheet('الإقامة والصلاة', nudges: 1),
    ),
    // The alert-free shelves (no design): the first dua before sleep, and
    // the longest one, Al 'Imran 190–200 on waking.
    '16_sleep_shelf': ('${AppRoutes.library}/sleep', 'ar', null),
    '17_waking_quran': ('${AppRoutes.library}/waking', 'en', _nextTimes(3)),
    // The user's own duas (no design): the list, the editor, and one on
    // the Dua screen.
    '18_my_duas': (AppRoutes.myDuas, 'ar', null),
    '19_my_dua_editor': (AppRoutes.myDuaEdit('mine-1'), 'ar', null),
    '20_my_dua_screen': (
      AppRoutes.libraryCategory(LibraryCategory.mine.name),
      'ar',
      null,
    ),
    // Figma ١٤–١٧: the completion screen (as after the last third's seven
    // duas, the fourth night this month), the etiquette page, Home with
    // the end-of-onboarding welcome, and My duas empty. (Home itself, ٦/١١,
    // is the warm Home of ١٦.)
    '21_completion': (AppRoutes.completion, 'ar', null),
    '22_etiquette': (AppRoutes.etiquette, 'ar', null),
    '23_home_welcome': (AppRoutes.home, 'ar', null),
    '24_my_duas_empty': (AppRoutes.myDuas, 'ar', null),
    // No design: two windows open at once (the Friday hour and evening
    // adhkar, that Friday at 17:30), the hero card's dots.
    '25_home_two_open': (AppRoutes.home, 'ar', null),
    // Frame ١٦ (updated): today's windows, three finished; and the foot of
    // Settings with the ABSoluteDevs credit (frame ۰و).
    '26_home_rows': (AppRoutes.home, 'ar', _scrollToEnd),
    '27_home_rows_en': (AppRoutes.home, 'en', _scrollToEnd),
    '28_settings_foot': (AppRoutes.settings, 'ar', _scrollToEnd),
    // No design: Home on the night of the 27th of Ramadan (the calendar
    // moved so the design's Thursday is the 26th) — the last ten's card, the
    // month, Ramadan's windows.
    '29_home_ramadan': (AppRoutes.home, 'ar', null),
    '30_home_ramadan_rows': (AppRoutes.home, 'ar', _scrollToEnd),
    '31_home_ramadan_en': (AppRoutes.home, 'en', null),
    // Before iftar on that day: the designer's Lottie art on the hero card.
    '32_home_ramadan_iftar': (AppRoutes.home, 'ar', null),
  };

  // The night palette, for every screen but the splash (fixed colours):
  // "night/<name>".
  screens.addAll({
    for (final MapEntry(:key, :value) in {...screens}.entries)
      if (key != '1_splash') 'night/$key': value,
  });

  for (final MapEntry(key: name, value: (path, language, prepare))
      in screens.entries) {
    testWidgets('render $name', (tester) async {
      Future<MemoryCache> cache() async {
        // Settings shows the saved location; onboarding finds it.
        final cache = path == AppRoutes.settings
            ? await _cacheInAlexandria()
            : MemoryCache();
        if (name.startsWith('night/')) {
          await cache.write(CacheKey.themeMode, 'dark');
        }
        // Figma ١٨–١٩: Home mid-week (Saturday, Sunday, Tuesday and
        // Wednesday done; the design's moment is that Friday), and 42 days
        // since 2 October 2026 in Settings.
        if (path == AppRoutes.home) {
          await cache.write(
            CacheKey.duaDays,
            '["2028-09-02","2028-09-03","2028-09-05","2028-09-06"]',
          );
        }
        // Frame ١٦: three of Thursday's windows finished — on Home's rows
        // and the Library's shelves.
        if (path == AppRoutes.home || path == AppRoutes.duas) {
          await cache.write(CacheKey.duaRecords, designDuaRecords());
        }
        if (path == AppRoutes.settings) {
          await cache.write(
            CacheKey.duaDays,
            jsonEncode([
              for (var i = 0; i < 42; i++)
                DateTime(2026, 10, 2 + i).toIso8601String().substring(0, 10),
            ]),
          );
        }
        if (name.endsWith('23_home_welcome')) {
          await cache.write(CacheKey.welcomePending, 'true');
        }
        if (!name.endsWith('_empty') &&
            (path.startsWith(AppRoutes.myDuas) ||
                path.endsWith('/${LibraryCategory.mine.name}'))) {
          await cache.write(CacheKey.customDuas, _sampleCustomDuas);
        }
        return cache;
      }

      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1
        ..padding = FakeViewPadding.zero;
      addTearDown(tester.view.reset);

      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            overrides: [
              SimpleCache.provider.overrideWithValue(await cache()),
              NotificationService.provider.overrideWithValue(
                FakeNotifications(),
              ),
              DevicePowerSettings.provider.overrideWithValue(FakeOppoPhone()),
              LocationService.provider.overrideWithValue(
                FakeGpsInAlexandria(),
              ),
              cityDirectoryProvider.overrideWith(
                (ref) async => testCityDirectory(),
              ),
              clockProvider.overrideWith(
                (ref) => Stream.value(
                  name.endsWith('25_home_two_open')
                      ? DateTime(2028, 9, 8, 17, 30)
                      : name.endsWith('32_home_ramadan_iftar')
                      ? DateTime(2028, 9, 7, 17, 50)
                      : designNow,
                ),
              ),
              // The Dua frames show "2 of 7"; elsewhere, the real duas,
              // with the user's own added after them.
              if (path.startsWith('${AppRoutes.dua}/'))
                duaCatalogProvider.overrideWith(
                  (ref) async => designDuaCatalog(),
                )
              else
                bundledDuaCatalogProvider.overrideWith(
                  (ref) async => testDuaCatalog(),
                ),
              todayWindowsProvider.overrideWith(
                (ref) async => name.endsWith('25_home_two_open')
                    ? _twoOpen()
                    : name.endsWith('32_home_ramadan_iftar')
                    ? _ramadanIftar()
                    : name.contains('ramadan')
                    ? _ramadanNight()
                    : designTodayWindows(),
              ),
              if (name.contains('ramadan'))
                seasonCalendarProvider.overrideWithValue(
                  SeasonCalendar(
                    offsetDays: previewShift(
                      DateTime(2028, 9, 7),
                      month: 9,
                      day: 26,
                      offset: 0,
                    ),
                  ),
                ),
              routerProvider.overrideWithValue(
                GoRouter(
                  initialLocation: path,
                  initialExtra: path == AppRoutes.completion
                      ? (
                          completion: Completion.of(
                            const WindowDuas(DuaWindowType.lastThirdOfNight),
                            7,
                          )!,
                          nth: 4,
                        )
                      : null,
                  routes: appRoutes,
                ),
              ),
            ],
            child: App(translations: TestTranslations()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      // The chosen language is remembered across renders, so always set it.
      final context = tester.element(find.byType(Scaffold).first);
      if (context.locale.languageCode != language) {
        await context.setLocale(Locale(language));
      }
      // Async state (permission checks, GPS → city) settles over a few frames.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      // Let entry animations (lists arrive one by one) finish — but not on
      // the splash, which moves on by itself.
      if (path != AppRoutes.splash) {
        await tester.pump(const Duration(seconds: 1));
      }
      await prepare?.call(tester);

      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/design_check/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });

      // Let the splash timer fire harmlessly after unmounting.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(SplashPage.duration);
    });
  }
}

/// That Friday at 17:30: the Friday hour and evening adhkar both open.
TodayWindows _twoOpen() {
  DateTime at(int hour, int minute) =>
      DateTime(2028, 9, 8, hour, minute).toUtc();
  final friday = DuaWindow(
    type: DuaWindowType.fridayHour,
    start: at(17, 6),
    end: at(18, 6),
  );
  final evening = DuaWindow(
    type: DuaWindowType.eveningAdhkar,
    start: at(15, 30),
    end: at(18, 6),
  );
  return TodayWindows(
    day: DateTime(2028, 9, 8),
    windows: [evening, friday],
    hero: [friday, evening],
  );
}

/// That Thursday as the 26th of Ramadan, at 03:12 on its night — the 27th:
/// before iftar and after Dhuhr finished, the night and its last third
/// open, suhoor to come.
TodayWindows _ramadanNight() {
  DateTime at(int day, int hour, int minute) =>
      DateTime(2028, 9, day, hour, minute).toUtc();
  final night = DuaWindow(
    type: DuaWindowType.qadrNight,
    start: at(7, 19, 30),
    end: at(8, 4, 30),
    ramadanNight: 27,
  );
  final lastThird = DuaWindow(
    type: DuaWindowType.lastThirdOfNight,
    start: at(8, 2, 4),
    end: at(8, 4, 30),
  );
  return TodayWindows(
    day: DateTime(2028, 9, 7),
    hero: [lastThird, night],
    windows: [
      DuaWindow(
        type: DuaWindowType.afterPrayer,
        start: at(7, 11, 50),
        end: at(7, 12, 10),
        prayer: Prayer.dhuhr,
      ),
      DuaWindow(
        type: DuaWindowType.iftar,
        start: at(7, 17, 36),
        end: at(7, 18, 6),
      ),
      night,
      lastThird,
      DuaWindow(
        type: DuaWindowType.suhoor,
        start: at(8, 4, 0),
        end: at(8, 4, 30),
      ),
    ],
  );
}

/// That Thursday as the 26th of Ramadan, at 17:50: before iftar is open.
TodayWindows _ramadanIftar() {
  final night = _ramadanNight();
  final iftar = night.windows.singleWhere(
    (window) => window.type == DuaWindowType.iftar,
  );
  return TodayWindows(day: night.day, windows: night.windows, hero: [iftar]);
}
