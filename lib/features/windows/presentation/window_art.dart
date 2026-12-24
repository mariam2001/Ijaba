import 'package:ijaba/core/components/app_icon.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';

/// Each window's line icon (rows, switches).
AppIcon windowIcon(DuaWindowType type) => switch (type) {
  DuaWindowType.lastThirdOfNight => AppIcon.lastThird,
  DuaWindowType.adhanToIqama => AppIcon.adhanIqama,
  DuaWindowType.afterPrayer => AppIcon.afterPrayer,
  DuaWindowType.fridayHour => AppIcon.fridayHour,
  DuaWindowType.morningAdhkar => AppIcon.morning,
  DuaWindowType.eveningAdhkar => AppIcon.evening,
  DuaWindowType.iftar => AppIcon.lantern,
  // Prayer beads: seeking forgiveness before dawn.
  DuaWindowType.suhoor => AppIcon.tasbih,
  // The Quran came down on Laylat al-Qadr (97:1).
  DuaWindowType.qadrNight => AppIcon.mushaf,
  DuaWindowType.arafah => AppIcon.duaHands,
};

/// Each window's illustration for the Home hero card: multicolour art drawn
/// for the green card, never tinted — an SVG, or for the seasons' windows a
/// Lottie animation (`WindowArtView` plays it once).
String windowIllustration(DuaWindowType type) {
  final animated = switch (type) {
    DuaWindowType.iftar ||
    DuaWindowType.suhoor ||
    DuaWindowType.qadrNight ||
    DuaWindowType.arafah => true,
    _ => false,
  };
  final name = switch (type) {
    DuaWindowType.lastThirdOfNight => 'last_third',
    DuaWindowType.adhanToIqama => 'adhan',
    DuaWindowType.afterPrayer => 'after_prayer',
    DuaWindowType.fridayHour => 'friday',
    DuaWindowType.morningAdhkar => 'morning',
    DuaWindowType.eveningAdhkar => 'evening',
    DuaWindowType.iftar => 'iftar',
    DuaWindowType.suhoor => 'suhoor',
    DuaWindowType.qadrNight => 'qadr',
    DuaWindowType.arafah => 'arafah',
  };
  return 'assets/illustrations/hero_$name.${animated ? 'json' : 'svg'}';
}
