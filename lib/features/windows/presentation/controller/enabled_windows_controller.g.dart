// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enabled_windows_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which windows alert, as switched on the Windows screen. Windows that are
/// off still show on Home, faded as silent. Saved with the windows the app
/// knew of at the time, so a window added in an update (Ramadan's, Arafah)
/// starts on, as for a new user, rather than looking switched off.

@ProviderFor(EnabledWindowTypes)
const enabledWindowTypesProvider = EnabledWindowTypesProvider._();

/// Which windows alert, as switched on the Windows screen. Windows that are
/// off still show on Home, faded as silent. Saved with the windows the app
/// knew of at the time, so a window added in an update (Ramadan's, Arafah)
/// starts on, as for a new user, rather than looking switched off.
final class EnabledWindowTypesProvider
    extends $NotifierProvider<EnabledWindowTypes, Set<DuaWindowType>> {
  /// Which windows alert, as switched on the Windows screen. Windows that are
  /// off still show on Home, faded as silent. Saved with the windows the app
  /// knew of at the time, so a window added in an update (Ramadan's, Arafah)
  /// starts on, as for a new user, rather than looking switched off.
  const EnabledWindowTypesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'enabledWindowTypesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$enabledWindowTypesHash();

  @$internal
  @override
  EnabledWindowTypes create() => EnabledWindowTypes();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<DuaWindowType> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<DuaWindowType>>(value),
    );
  }
}

String _$enabledWindowTypesHash() =>
    r'84795d26bf9e73e02dbf61313367dc9b39862da4';

/// Which windows alert, as switched on the Windows screen. Windows that are
/// off still show on Home, faded as silent. Saved with the windows the app
/// knew of at the time, so a window added in an update (Ramadan's, Arafah)
/// starts on, as for a new user, rather than looking switched off.

abstract class _$EnabledWindowTypes extends $Notifier<Set<DuaWindowType>> {
  Set<DuaWindowType> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<Set<DuaWindowType>, Set<DuaWindowType>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<DuaWindowType>, Set<DuaWindowType>>,
              Set<DuaWindowType>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
