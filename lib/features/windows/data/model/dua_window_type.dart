/// The kinds of window the app alerts for.
enum DuaWindowType {
  /// From two-thirds of the way from Maghrib to the next Fajr, until Fajr.
  lastThirdOfNight,

  /// From the adhan until the iqama — Fajr and Maghrib only.
  adhanToIqama,

  /// Right after each obligatory prayer.
  afterPrayer,

  /// Friday's hour of response: the last hour before Maghrib.
  fridayHour,

  /// Fajr until sunrise.
  morningAdhkar,

  /// Asr until Maghrib.
  eveningAdhkar,

  // The seasons' windows (`SeasonDay`): built only on their days.

  /// Ramadan: the last stretch of the fast before Maghrib (the fasting
  /// person's dua), ending with the iftar dua.
  iftar,

  /// Ramadan: before the Fajr that begins a fast — suhoor, and seeking
  /// forgiveness before dawn.
  suhoor,

  /// The last ten nights of Ramadan, from Isha to Fajr: seeking Laylat
  /// al-Qadr.
  qadrNight,

  /// The Day of Arafah (9 Dhul Hijjah), Fajr to Maghrib.
  arafah,
}
