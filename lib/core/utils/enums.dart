/// Keys for `SimpleCache`; the enum name is the stored key.
enum CacheKey {
  themeMode,
  alarmMode,
  location,
  onboardingDone,
  enabledWindows,
  savedDuas,
  prayerSettings,
  windowConfig,
  customDuas,
  reminderIndex,
  welcomePending,
  // Earlier versions kept only dates — per window (`completions`), then
  // per day (`duaDays`): folded into duaRecords, then removed.
  completions,
  duaDays,
  duaRecords,
  hijriOffset,
  seasonCards,
}
