import 'package:flutter/painting.dart';
import 'package:ijaba/config/themes/app_colors.dart';
import 'package:ijaba/core/components/app_icon.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/presentation/window_art.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// The switches on the Windows screen, in order. Morning and evening adhkar
/// share one, as in the design. The design's sixth switch, "when it rains",
/// is left out of v1: it would need a weather service to know the location.
enum AlertToggle {
  lastThird(LocaleKeys.windows_last_third, {DuaWindowType.lastThirdOfNight}),
  adhanToIqama(LocaleKeys.windows_adhan_to_iqama, {
    DuaWindowType.adhanToIqama,
  }),
  afterPrayer(LocaleKeys.alert_control_after_prayers, {
    DuaWindowType.afterPrayer,
  }),
  fridayHour(LocaleKeys.alert_control_friday_hour, {DuaWindowType.fridayHour}),
  adhkar(LocaleKeys.alert_control_adhkar, {
    DuaWindowType.morningAdhkar,
    DuaWindowType.eveningAdhkar,
  }),
  // The seasons: they alert only on their days.
  ramadan(LocaleKeys.alert_control_ramadan, {
    DuaWindowType.iftar,
    DuaWindowType.suhoor,
    DuaWindowType.qadrNight,
  }),
  arafah(LocaleKeys.alert_control_arafah, {DuaWindowType.arafah})
  ;

  const AlertToggle(this.titleKey, this.types);

  final String titleKey;

  /// The windows this switch turns on or off.
  final Set<DuaWindowType> types;

  bool isOnIn(Set<DuaWindowType> enabled) => enabled.containsAll(types);

  /// Its first window's icon (the adhkar switch shows the morning one).
  AppIcon get icon => windowIcon(types.first);

  /// Honey for the adhkar and Ramadan's lantern, green otherwise.
  bool get _honey => this == adhkar || this == ramadan;

  Color tileColor(AppColors colors) =>
      _honey ? colors.honeyPale : colors.greenPale;

  Color iconColor(AppColors colors) => _honey ? colors.honey : colors.greenInk;
}
