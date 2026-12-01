import 'dart:async';
import 'dart:convert';

import 'package:ijaba/core/service/local/cache/base_cache.dart';
import 'package:ijaba/core/service/local/cache/simple_cache.dart';
import 'package:ijaba/core/utils/enums.dart';
import 'package:ijaba/features/progress/data/model/dua_record.dart';
import 'package:ijaba/features/progress/data/model/dua_week.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/data/model/today_windows.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dua_records_controller.g.dart';

/// The windows whose duas were finished, one record per window and day
/// (`CacheKey.duaRecords`, on the phone only; never shared, never
/// notified, never removed). Home's ✓ rows, the Library's shelves, the
/// week on Home and the count in Settings all read them, so they agree.
@Riverpod(keepAlive: true)
class DuaRecords extends _$DuaRecords {
  @override
  List<DuaRecord> build() {
    final cache = ref.watch(SimpleCache.provider);
    final saved = cache.read(CacheKey.duaRecords);
    final records = [
      if (saved != null)
        for (final json in jsonDecode(saved) as List)
          DuaRecord.fromJson(json as Map<String, Object?>),
    ];

    // Earlier versions kept only dates — per window (`completions`), then
    // per day (`duaDays`). They become days without a window, so the
    // count never goes down.
    final oldDays = cache.read(CacheKey.duaDays);
    final oldWindows = cache.read(CacheKey.completions);
    if (oldDays != null || oldWindows != null) {
      final days = <DateTime>{
        if (oldDays != null)
          for (final day in jsonDecode(oldDays) as List)
            DateTime.parse(day as String),
        if (oldWindows != null)
          for (final dates in (jsonDecode(oldWindows) as Map).values)
            for (final day in dates as List) DateTime.parse(day as String),
      }.difference({for (final record in records) record.day});
      records
        ..addAll([for (final day in days) DuaRecord(day: day)])
        ..sort((a, b) => a.day.compareTo(b.day));
      unawaited(
        _write(cache, records).then((_) async {
          await cache.delete(CacheKey.duaDays);
          await cache.delete(CacheKey.completions);
        }),
      );
    }
    return records;
  }

  /// Records [window]'s duas finished at [now] — once per window and day —
  /// and returns which day of that day's week (from Saturday) it is:
  /// "يومك الرابع هذا الأسبوع". [today] (Home's windows) says which day
  /// it counts for and, for the windows of every prayer, which prayer's;
  /// without it (no location yet), the calendar day.
  Future<int> finish(
    DuaWindowType window, {
    required DateTime now,
    TodayWindows? today,
  }) async {
    final local = now.toLocal();
    final day = today?.day ?? DateTime(local.year, local.month, local.day);
    final prayer = today?.instanceOf(window, now)?.prayer;
    final known = state.any(
      (record) =>
          record.window == window &&
          record.prayer == prayer &&
          record.day == day,
    );
    if (!known) {
      state = [
        ...state,
        DuaRecord(day: day, window: window, prayer: prayer, at: now.toUtc()),
      ];
      await _write(ref.read(SimpleCache.provider), state);
    }
    return DuaWeek(day, {for (final record in state) record.day}).done;
  }

  static Future<void> _write(BaseCache cache, List<DuaRecord> records) =>
      cache.write(
        CacheKey.duaRecords,
        jsonEncode([for (final record in records) record.toJson()]),
      );
}

/// The days with at least one window's duas finished: the week on Home
/// (Figma ١٨) and "أيامك مع إجابة" in Settings (١٩).
@Riverpod(keepAlive: true)
Set<DateTime> duaDays(Ref ref) => {
  for (final record in ref.watch(duaRecordsProvider)) record.day,
};
