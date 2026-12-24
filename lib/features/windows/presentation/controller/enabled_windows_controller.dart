import 'dart:convert';

import 'package:ijaba/core/service/local/cache/simple_cache.dart';
import 'package:ijaba/core/utils/enums.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'enabled_windows_controller.g.dart';

/// Which windows alert, as switched on the Windows screen. Windows that are
/// off still show on Home, faded as silent. Saved with the windows the app
/// knew of at the time, so a window added in an update (Ramadan's, Arafah)
/// starts on, as for a new user, rather than looking switched off.
@Riverpod(keepAlive: true)
class EnabledWindowTypes extends _$EnabledWindowTypes {
  /// As in the design: everything on except after-prayer, which the
  /// handover keeps silent by default.
  static const defaults = {
    DuaWindowType.lastThirdOfNight,
    DuaWindowType.adhanToIqama,
    DuaWindowType.fridayHour,
    DuaWindowType.morningAdhkar,
    DuaWindowType.eveningAdhkar,
    DuaWindowType.iftar,
    DuaWindowType.suhoor,
    DuaWindowType.qadrNight,
    DuaWindowType.arafah,
  };

  /// The windows of the first versions, which saved only a list of those
  /// switched on.
  static const _firstVersions = {
    DuaWindowType.lastThirdOfNight,
    DuaWindowType.adhanToIqama,
    DuaWindowType.afterPrayer,
    DuaWindowType.fridayHour,
    DuaWindowType.morningAdhkar,
    DuaWindowType.eveningAdhkar,
  };

  @override
  Set<DuaWindowType> build() {
    final saved = ref.watch(SimpleCache.provider).read(CacheKey.enabledWindows);
    if (saved == null) return defaults;
    final byName = DuaWindowType.values.asNameMap();
    Set<DuaWindowType> named(List<Object?> names) => {
      for (final name in names.cast<String>()) ?byName[name],
    };
    final json = jsonDecode(saved);
    final (on, known) = switch (json) {
      final List<Object?> on => (named(on), _firstVersions),
      final Map<String, Object?> map => (
        named(map['on']! as List<Object?>),
        named(map['known']! as List<Object?>),
      ),
      _ => (defaults, DuaWindowType.values.toSet()),
    };
    return {...on, ...defaults.difference(known)};
  }

  /// Switches [types] on or off together (one switch covers both adhkar).
  Future<void> setEnabled(Set<DuaWindowType> types, {required bool on}) async {
    state = on ? {...state, ...types} : state.difference(types);
    await ref
        .read(SimpleCache.provider)
        .write(
          CacheKey.enabledWindows,
          jsonEncode({
            'on': [for (final type in state) type.name],
            'known': [for (final type in DuaWindowType.values) type.name],
          }),
        );
  }
}
