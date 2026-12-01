import 'package:ijaba/features/prayer_times/data/model/prayer.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';

/// One window's duas finished, on the day they count for: the ✓ on Home's
/// rows and the Library's shelves (Figma ١٦), the week's dots (١٨) and the
/// private count in Settings (١٩) all read these. Kept on the phone only,
/// one per window and day, never removed.
class DuaRecord {
  const DuaRecord({required this.day, this.window, this.prayer, this.at});

  factory DuaRecord.fromJson(Map<String, Object?> json) => DuaRecord(
    day: DateTime.parse(json['day']! as String),
    window: DuaWindowType.values.asNameMap()[json['window']],
    prayer: Prayer.values.asNameMap()[json['prayer']],
    at: switch (json['at']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
  );

  /// The window. Null for a day kept by the first versions, which saved
  /// only the date: it still lights its day and counts, but marks no row.
  final DuaWindowType? window;

  /// Which prayer's, for the windows that come with every prayer (adhan to
  /// iqama, after the prayer).
  final Prayer? prayer;

  /// The day it counts for, as a local date. The night belongs to the day
  /// before it: until Fajr it's still that day, so the last third finished
  /// at 3 am counts for the evening it began.
  final DateTime day;

  /// When it was finished (UTC). Null for the first versions' days.
  final DateTime? at;

  /// Whether this is [window]'s record for [day].
  bool isFor(DuaWindow window, DateTime day) =>
      this.window == window.type && prayer == window.prayer && this.day == day;

  Map<String, Object?> toJson() => {
    'day': formatDay(day),
    if (window case final window?) 'window': window.name,
    if (prayer case final prayer?) 'prayer': prayer.name,
    if (at case final at?) 'at': at.toUtc().toIso8601String(),
  };

  /// "2026-12-01".
  static String formatDay(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}
