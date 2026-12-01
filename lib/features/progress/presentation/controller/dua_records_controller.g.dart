// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dua_records_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The windows whose duas were finished, one record per window and day
/// (`CacheKey.duaRecords`, on the phone only; never shared, never
/// notified, never removed). Home's ✓ rows, the Library's shelves, the
/// week on Home and the count in Settings all read them, so they agree.

@ProviderFor(DuaRecords)
const duaRecordsProvider = DuaRecordsProvider._();

/// The windows whose duas were finished, one record per window and day
/// (`CacheKey.duaRecords`, on the phone only; never shared, never
/// notified, never removed). Home's ✓ rows, the Library's shelves, the
/// week on Home and the count in Settings all read them, so they agree.
final class DuaRecordsProvider
    extends $NotifierProvider<DuaRecords, List<DuaRecord>> {
  /// The windows whose duas were finished, one record per window and day
  /// (`CacheKey.duaRecords`, on the phone only; never shared, never
  /// notified, never removed). Home's ✓ rows, the Library's shelves, the
  /// week on Home and the count in Settings all read them, so they agree.
  const DuaRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'duaRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$duaRecordsHash();

  @$internal
  @override
  DuaRecords create() => DuaRecords();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<DuaRecord> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<DuaRecord>>(value),
    );
  }
}

String _$duaRecordsHash() => r'c1735c3c22bd9e684dd5a215db6a9f001ad30275';

/// The windows whose duas were finished, one record per window and day
/// (`CacheKey.duaRecords`, on the phone only; never shared, never
/// notified, never removed). Home's ✓ rows, the Library's shelves, the
/// week on Home and the count in Settings all read them, so they agree.

abstract class _$DuaRecords extends $Notifier<List<DuaRecord>> {
  List<DuaRecord> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<List<DuaRecord>, List<DuaRecord>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<DuaRecord>, List<DuaRecord>>,
              List<DuaRecord>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// The days with at least one window's duas finished: the week on Home
/// (Figma ١٨) and "أيامك مع إجابة" in Settings (١٩).

@ProviderFor(duaDays)
const duaDaysProvider = DuaDaysProvider._();

/// The days with at least one window's duas finished: the week on Home
/// (Figma ١٨) and "أيامك مع إجابة" in Settings (١٩).

final class DuaDaysProvider
    extends $FunctionalProvider<Set<DateTime>, Set<DateTime>, Set<DateTime>>
    with $Provider<Set<DateTime>> {
  /// The days with at least one window's duas finished: the week on Home
  /// (Figma ١٨) and "أيامك مع إجابة" in Settings (١٩).
  const DuaDaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'duaDaysProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$duaDaysHash();

  @$internal
  @override
  $ProviderElement<Set<DateTime>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<DateTime> create(Ref ref) {
    return duaDays(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<DateTime> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<DateTime>>(value),
    );
  }
}

String _$duaDaysHash() => r'4ad478ee5b05304ace380ee9f97012b917809ea2';
