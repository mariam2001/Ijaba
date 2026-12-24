// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seasons_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Days to move the Hijri calendar by (Settings, "التاريخ الهجري"), for a
/// country that begins its months a day before or after Umm al-Qura.

@ProviderFor(HijriOffset)
const hijriOffsetProvider = HijriOffsetProvider._();

/// Days to move the Hijri calendar by (Settings, "التاريخ الهجري"), for a
/// country that begins its months a day before or after Umm al-Qura.
final class HijriOffsetProvider extends $NotifierProvider<HijriOffset, int> {
  /// Days to move the Hijri calendar by (Settings, "التاريخ الهجري"), for a
  /// country that begins its months a day before or after Umm al-Qura.
  const HijriOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hijriOffsetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hijriOffsetHash();

  @$internal
  @override
  HijriOffset create() => HijriOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$hijriOffsetHash() => r'f4808922366ea93926e67770680599069d2b8092';

/// Days to move the Hijri calendar by (Settings, "التاريخ الهجري"), for a
/// country that begins its months a day before or after Umm al-Qura.

abstract class _$HijriOffset extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// Debug builds only (Settings, "معاينة المواسم"): days to move the calendar
/// by, on top of the user's, to see a season before it comes. Never saved.

@ProviderFor(SeasonPreview)
const seasonPreviewProvider = SeasonPreviewProvider._();

/// Debug builds only (Settings, "معاينة المواسم"): days to move the calendar
/// by, on top of the user's, to see a season before it comes. Never saved.
final class SeasonPreviewProvider
    extends $NotifierProvider<SeasonPreview, int> {
  /// Debug builds only (Settings, "معاينة المواسم"): days to move the calendar
  /// by, on top of the user's, to see a season before it comes. Never saved.
  const SeasonPreviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seasonPreviewProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seasonPreviewHash();

  @$internal
  @override
  SeasonPreview create() => SeasonPreview();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$seasonPreviewHash() => r'44e6e18368bb0f35c4d42ef96d823ae6535dc330';

/// Debug builds only (Settings, "معاينة المواسم"): days to move the calendar
/// by, on top of the user's, to see a season before it comes. Never saved.

abstract class _$SeasonPreview extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// The Hijri calendar as this user counts it.

@ProviderFor(seasonCalendar)
const seasonCalendarProvider = SeasonCalendarProvider._();

/// The Hijri calendar as this user counts it.

final class SeasonCalendarProvider
    extends $FunctionalProvider<SeasonCalendar, SeasonCalendar, SeasonCalendar>
    with $Provider<SeasonCalendar> {
  /// The Hijri calendar as this user counts it.
  const SeasonCalendarProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seasonCalendarProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seasonCalendarHash();

  @$internal
  @override
  $ProviderElement<SeasonCalendar> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeasonCalendar create(Ref ref) {
    return seasonCalendar(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeasonCalendar value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeasonCalendar>(value),
    );
  }
}

String _$seasonCalendarHash() => r'f5db459b58f6fee620eedbd45916415fe5b20d1c';

/// The season of the day it is for duas — Home's day, from Fajr to Fajr —
/// or the calendar day without a location.

@ProviderFor(seasonToday)
const seasonTodayProvider = SeasonTodayProvider._();

/// The season of the day it is for duas — Home's day, from Fajr to Fajr —
/// or the calendar day without a location.

final class SeasonTodayProvider
    extends $FunctionalProvider<SeasonDay, SeasonDay, SeasonDay>
    with $Provider<SeasonDay> {
  /// The season of the day it is for duas — Home's day, from Fajr to Fajr —
  /// or the calendar day without a location.
  const SeasonTodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seasonTodayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seasonTodayHash();

  @$internal
  @override
  $ProviderElement<SeasonDay> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeasonDay create(Ref ref) {
    return seasonToday(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeasonDay value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeasonDay>(value),
    );
  }
}

String _$seasonTodayHash() => r'e98fb8035e7ed7f2dfde18fa1ce413b0c02f8ece';

/// The season cards (Ramadan, the last ten, Eid, Arafah) dismissed, by id
/// ("ramadan-1448"), so each shows once a year (`CacheKey.seasonCards`).

@ProviderFor(DismissedSeasonCards)
const dismissedSeasonCardsProvider = DismissedSeasonCardsProvider._();

/// The season cards (Ramadan, the last ten, Eid, Arafah) dismissed, by id
/// ("ramadan-1448"), so each shows once a year (`CacheKey.seasonCards`).
final class DismissedSeasonCardsProvider
    extends $NotifierProvider<DismissedSeasonCards, Set<String>> {
  /// The season cards (Ramadan, the last ten, Eid, Arafah) dismissed, by id
  /// ("ramadan-1448"), so each shows once a year (`CacheKey.seasonCards`).
  const DismissedSeasonCardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dismissedSeasonCardsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dismissedSeasonCardsHash();

  @$internal
  @override
  DismissedSeasonCards create() => DismissedSeasonCards();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$dismissedSeasonCardsHash() =>
    r'6d5a22aa46731612fb9ffff68f4dfd72b65ee303';

/// The season cards (Ramadan, the last ten, Eid, Arafah) dismissed, by id
/// ("ramadan-1448"), so each shows once a year (`CacheKey.seasonCards`).

abstract class _$DismissedSeasonCards extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
