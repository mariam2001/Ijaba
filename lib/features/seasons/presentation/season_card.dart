import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// The seasons' one-time greetings on Home, each shown through its days
/// until tapped away, once a year.
enum SeasonCard {
  ramadan(LocaleKeys.season_ramadan_title, LocaleKeys.season_ramadan_body),
  lastTen(LocaleKeys.season_last_ten_title, LocaleKeys.season_last_ten_body),
  eid(LocaleKeys.season_eid_title, LocaleKeys.season_eid_body),
  arafah(LocaleKeys.season_arafah_title, LocaleKeys.season_arafah_body)
  ;

  const SeasonCard(this.titleKey, this.bodyKey);

  final String titleKey;
  final String bodyKey;

  /// "ramadan-1448": what dismissing it saves.
  String idIn(int hijriYear) => '$name-$hijriYear';

  /// The card [season]'s day brings that isn't [dismissed], if any: the last
  /// ten's over Ramadan's once they begin.
  static (SeasonCard, String)? of(SeasonDay season, Set<String> dismissed) {
    final card = season.lastTenNight != null
        ? lastTen
        : season.ramadan
        ? ramadan
        : season.eid
        ? eid
        : season.arafah
        ? arafah
        : null;
    if (card == null) return null;
    // Ramadan's eve is still Sha'ban: the card belongs to the month ahead.
    final year = season.ramadan ? season.tomorrow.year : season.today.year;
    final id = card.idIn(year);
    return dismissed.contains(id) ? null : (card, id);
  }
}
