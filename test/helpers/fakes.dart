import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ijaba/core/service/local/cache/base_cache.dart';
import 'package:ijaba/core/utils/enums.dart';
import 'package:ijaba/core/utils/typedef.dart';
import 'package:ijaba/features/alerts/data/datasource/notification_service.dart';
import 'package:ijaba/features/duas/data/datasource/dua_catalog.dart';
import 'package:ijaba/features/duas/data/model/dua.dart';
import 'package:ijaba/features/location/data/datasource/city_directory.dart';
import 'package:ijaba/features/location/data/datasource/location_service.dart';
import 'package:ijaba/features/onboarding/data/datasource/device_power_settings.dart';
import 'package:ijaba/features/prayer_times/data/model/geo_point.dart';
import 'package:ijaba/features/prayer_times/data/model/prayer.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/data/model/today_windows.dart';

class MemoryCache implements BaseCache {
  final _values = <CacheKey, String>{};

  @override
  String? read(CacheKey key) => _values[key];

  @override
  Future<void> write(CacheKey key, String value) async => _values[key] = value;

  @override
  Future<void> delete(CacheKey key) async => _values.remove(key);

  @override
  Future<void> clear() async => _values.clear();
}

/// Both permissions granted; records what gets scheduled. [launchedWith]
/// plays an alert tap that launched the app; [tap] one while it runs.
class FakeNotifications extends Fake implements NotificationService {
  FakeNotifications({this.launchedWith});

  final String? launchedWith;
  final scheduled = <({int id, String title, bool quiet})>[];
  final _taps = StreamController<String?>.broadcast();

  void tap(String? payload) => _taps.add(payload);

  @override
  Stream<String?> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async => launchedWith;

  @override
  Future<bool> notificationsEnabled() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> ensureChannels({
    required String name,
    required String quietName,
  }) async {}

  @override
  Future<void> cancelWindowAlerts() async => scheduled.clear();

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    required AndroidScheduleMode mode,
    bool quiet = false,
    String? payload,
  }) async => scheduled.add((id: id, title: title, quiet: quiet));
}

class FakeOppoPhone extends Fake implements DevicePowerSettings {
  @override
  Future<String?> brand() async => 'Oppo';
}

/// Location access already granted, positioned in Alexandria.
class FakeGpsInAlexandria extends Fake implements LocationService {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<GeoPoint> currentPosition() async =>
      const GeoPoint(latitude: 31.2001, longitude: 29.9187);
}

/// The real translation files, read once and served from memory, so widget
/// tests don't depend on asset loading.
class TestTranslations extends AssetLoader {
  TestTranslations()
    : _byLanguage = {
        for (final language in const ['ar', 'en'])
          language:
              jsonDecode(
                    File(
                      'assets/translations/$language.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>,
      };

  final Map<String, Map<String, dynamic>> _byLanguage;

  @override
  // A plain Future: easy_localization combines loaders with Future.wait,
  // which mishandles SynchronousFuture.
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      _byLanguage[locale.languageCode];
}

/// The bundled city list, read from disk instead of the asset bundle.
CityDirectory testCityDirectory() => CityDirectory.fromJson(
  jsonDecode(File('assets/data/cities.json').readAsStringSync()) as Json,
);

/// The bundled duas, read from disk instead of the asset bundle.
DuaCatalog testDuaCatalog() => DuaCatalog.fromJson(
  jsonDecode(File('assets/data/duas.json').readAsStringSync()) as Json,
);

/// Seven duas for the last third with the design's dua second, as the Dua
/// design shows "2 of 7", counted to 3 as in its sample. The others are
/// dummies, not content.
DuaCatalog designDuaCatalog() {
  final real = testDuaCatalog().duas
      .singleWhere((dua) => dua.id == 'afw')
      .copyWith(repeat: 3);
  Dua dummy(int n) => Dua(
    id: 'test-$n',
    arabic: 'دعاء تجريبي $n',
    transliteration: 'Test dua $n',
    meaning: {'ar': 'دعاء تجريبي $n', 'en': 'Test dua $n'},
    windows: const [DuaWindowType.lastThirdOfNight],
  );
  return DuaCatalog([
    dummy(1),
    real,
    for (var n = 3; n <= 7; n++) dummy(n),
  ]);
}

/// Home as the Figma frames show it: Friday 03:12 (18 Rabi al-Akhir), the
/// last third open. Local wall-clock times, like the design. Until Fajr it
/// is still Thursday's night, so the rows are Thursday's (Figma ١٦): the
/// day's windows, with [designDuaRecords] finishing three of them.
final designNow = DateTime(2028, 9, 8, 3, 12);

TodayWindows designTodayWindows() {
  DateTime at(int day, int hour, int minute) =>
      DateTime(2028, 9, day, hour, minute).toUtc();
  final lastThird = DuaWindow(
    type: DuaWindowType.lastThirdOfNight,
    start: at(8, 2, 4),
    end: at(8, 4, 30),
  );
  return TodayWindows(
    day: DateTime(2028, 9, 7),
    hero: [lastThird],
    windows: [
      DuaWindow(
        type: DuaWindowType.morningAdhkar,
        start: at(7, 6, 10),
        end: at(7, 7, 30),
      ),
      DuaWindow(
        type: DuaWindowType.adhanToIqama,
        start: at(7, 11, 30),
        end: at(7, 11, 40),
        prayer: Prayer.dhuhr,
      ),
      DuaWindow(
        type: DuaWindowType.afterPrayer,
        start: at(7, 11, 50),
        end: at(7, 12, 10),
        prayer: Prayer.dhuhr,
      ),
      DuaWindow(
        type: DuaWindowType.eveningAdhkar,
        start: at(7, 14, 45),
        end: at(7, 18, 6),
      ),
      DuaWindow(
        type: DuaWindowType.adhanToIqama,
        start: at(7, 18, 6),
        end: at(7, 18, 16),
        prayer: Prayer.maghrib,
      ),
      lastThird,
    ],
  );
}

/// Frame ١٦'s three finished windows that Thursday: morning adhkar at
/// 6:25, after Dhuhr at 12:05, evening adhkar at 3:10 — as saved.
String designDuaRecords() {
  String at(int hour, int minute) =>
      DateTime(2028, 9, 7, hour, minute).toUtc().toIso8601String();
  return jsonEncode([
    {'day': '2028-09-07', 'window': 'morningAdhkar', 'at': at(6, 25)},
    {
      'day': '2028-09-07',
      'window': 'afterPrayer',
      'prayer': 'dhuhr',
      'at': at(12, 5),
    },
    {'day': '2028-09-07', 'window': 'eveningAdhkar', 'at': at(15, 10)},
  ]);
}
