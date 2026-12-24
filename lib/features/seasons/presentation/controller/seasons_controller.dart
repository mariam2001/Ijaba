import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ijaba/core/controllers/clock_controller.dart';
import 'package:ijaba/core/service/local/cache/simple_cache.dart';
import 'package:ijaba/core/utils/enums.dart';
import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/features/windows/presentation/controller/today_windows_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'seasons_controller.g.dart';

/// Days to move the Hijri calendar by (Settings, "التاريخ الهجري"), for a
/// country that begins its months a day before or after Umm al-Qura.
@Riverpod(keepAlive: true)
class HijriOffset extends _$HijriOffset {
  static const range = (min: -2, max: 2);

  @override
  int build() =>
      int.tryParse(
        ref.watch(SimpleCache.provider).read(CacheKey.hijriOffset) ?? '',
      ) ??
      0;

  Future<void> nudge(int delta) async {
    state = (state + delta).clamp(range.min, range.max);
    await ref.read(SimpleCache.provider).write(CacheKey.hijriOffset, '$state');
  }
}

/// Debug builds only (Settings, "معاينة المواسم"): days to move the calendar
/// by, on top of the user's, to see a season before it comes. Never saved.
@Riverpod(keepAlive: true)
class SeasonPreview extends _$SeasonPreview {
  @override
  int build() => 0;

  void set(int days) => state = days;
}

/// The Hijri calendar as this user counts it.
@Riverpod(keepAlive: true)
SeasonCalendar seasonCalendar(Ref ref) => SeasonCalendar(
  offsetDays:
      ref.watch(hijriOffsetProvider) +
      (kDebugMode ? ref.watch(seasonPreviewProvider) : 0),
);

/// The season of the day it is for duas — Home's day, from Fajr to Fajr —
/// or the calendar day without a location.
@riverpod
SeasonDay seasonToday(Ref ref) {
  final now = ref.watch(clockProvider).value ?? DateTime.now();
  final day =
      ref.watch(todayWindowsProvider).value?.day ??
      DateTime(now.year, now.month, now.day);
  return ref.watch(seasonCalendarProvider).seasonOf(day);
}

/// The season cards (Ramadan, the last ten, Eid, Arafah) dismissed, by id
/// ("ramadan-1448"), so each shows once a year (`CacheKey.seasonCards`).
@Riverpod(keepAlive: true)
class DismissedSeasonCards extends _$DismissedSeasonCards {
  @override
  Set<String> build() {
    final saved = ref.watch(SimpleCache.provider).read(CacheKey.seasonCards);
    return saved == null ? {} : {...(jsonDecode(saved) as List).cast<String>()};
  }

  Future<void> dismiss(String id) async {
    state = {...state, id};
    await ref
        .read(SimpleCache.provider)
        .write(CacheKey.seasonCards, jsonEncode([...state]));
  }
}
