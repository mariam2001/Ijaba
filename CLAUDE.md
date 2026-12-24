# Ijaba — project context

Dua reminder app: alerts at the times dua is most likely accepted, plus athkar
and prayer reminders. **The spec is `docs/HANDOVER.md` — read it first.** (Its
`assets/` folder lives in `branding/` here.) Follows
`~/.claude/flutter-architecture-blueprint.md`, except where this file differs.

## Non-negotiables (from the handover)
- **Never invent or guess hadith references / dua sources.** Use a visible
  placeholder ("[verify attribution before release]"); Mariam verifies.
- **Don't invent design tokens.** Colours come from the designer (the day
  palette from the handover and exports, the night one from
  `ijaba-assets/ASSETS.md`); ask rather than approximate.
- Notification reliability on Mariam's **Oppo (ColorOS)** is the #1 risk:
  prove alarms fire there (screen off, overnight) before polishing UI.
- Transliteration: simple, no academic diacritics (`fa'fu anni`, not `ʿafuwwun`).
- Mariam is a Java/Spring developer; briefly explain non-obvious Flutter choices.

## Local-first: no backend in v1
- Prayer times are computed on-device, duas/athkar ship as bundled JSON, and
  settings live in `SimpleCache`. Location never leaves the device — this is a
  product promise; don't add anything that sends it to a server.
- So the blueprint's HTTP stack (`DioConsumer`, `GenericCrudRepository`,
  pagination mixin, auth interceptor, `SecureCache`) is intentionally absent,
  and pattern 1 (paginated list) doesn't apply. If an external API is added
  later (e.g. Open-Meteo for a rain alert), add Dio + `GenericCrudRepository`
  then.

## Structure & conventions
- No buyer/seller roles: features are flat — `lib/features/<feature>/{data,presentation}`.
- Local repositories still return `Either<Failure, T>`; wrap their work in
  `guard()` (`lib/core/error/guard.dart`).
- `SimpleCache` reads are synchronous (preloaded in `main()`); add new keys to
  `CacheKey` in `lib/core/utils/enums.dart`.
- **Arabic (RTL) is the default locale**, English second. Use directional
  layout (`EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`),
  never left/right, unless something must not mirror.
- Strings live in `assets/translations/{ar,en}.json`. In widgets use
  `context.tr(LocaleKeys.x)` so text rebuilds on locale change. Plurals use
  real CLDR rules (`ignorePluralRules: false` in `App`): Arabic needs
  one/two/few/many/other ("٥ دقائق" but "١٥ دقيقة").
- Theme: `AppColors` is a `ThemeExtension` with a `day` and a `night`
  palette (the 14 tokens of ASSETS.md's table; its paperSoft/paperWarm
  pairing by role — raised #FFFDF6↔#1E2E26, recessed #EDE7D6↔#101A15 — wins
  over the Figma night-palette frame, which names those two the other way
  round). Widgets read `context.colors` / `context.textStyles`
  (`app_theme_context.dart`) so they follow the theme — never a static
  colour, except `AppColors.day` where a colour must not change: the hero
  card's contents, the splash (brand green, like the native launch screen),
  a notification's accent. Mappings, not new tokens: `greenInk` (green as
  text/icon: greenMid by night, where green is too faint), `onGreen` (text on
  green buttons: the day's paper by night), `isNight`. By night the Dua
  screen's context title and Next button are honey, as in the night Dua
  design. Light mode was checked pixel-identical when night mode came in.
  Sizes in `AppTextStyles` were measured from the exports. Readex Pro for UI
  text (every style names its font — buttons don't inherit the theme's);
  Amiri for dua text and Arabic titles only (`screenTitleFor(locale)` switches
  Latin titles to Readex). ScreenUtil design size is the Figma frame, 390 × 844.
  Icons are Lucide (`lucide_icons_flutter`, the `…300` variants = 1.5 stroke),
  matching the design's glyphs — no Material icons. The app's own glyphs
  (one per window, dua hands, saved, …) are the handover's SVGs in
  `assets/icons/` via `AppIcon`/`AppIconView` (flutter_svg, tinted with a
  colour filter); `window_art.dart` maps each window to its icon and its
  hero illustration (`assets/illustrations/`). Readex styles fall back to
  Amiri for glyphs Readex lacks (ﷺ).
- Onboarding: `features/onboarding` (Splash → Language → Welcome → Location
  → Permissions; router redirects Home until `OnboardingController` is done).
  Location: `features/location` — GPS (coarse) labelled with the nearest city
  from the bundled `assets/data/cities.json` (Natural Earth, public domain,
  built by `tool/generate_cities.py`), so no geocoding API sees the location.
- `IjabaMark` and `BranchOrnament` are the Figma vectors (Splash frame,
  nodes 9:4 and 9:11; raw exports in `branding/figma/`), tinted. The mark is
  built as an SVG string so its strokes keep their weight at every size, as
  Figma draws it (6.5 / 4.5 design px); the ornament is
  `assets/brand/branch_ornament.svg`. (`branding/ijaba_logo.svg` is the app
  icon's logo — a different mark; the handover's small `ic_ijaba_mark` is in
  `AppIcon`, for About and empty states.) Still without a design: the city
  picker, the "pending" permission-step style, the Settings sheets.
- Figma file `M4dkx6D7umzVYdTWbP9GDt` (page "Ijaba — v2"); the Starter plan
  allows few MCP reads a month (December 2026 ran out after 6), so prefer
  the PNG exports and pull vectors only when needed.
- Prayer times: `features/prayer_times` (`PrayerTimesCalculator`, wraps
  `adhan_dart`; all times are UTC instants). Windows: `features/windows`
  (`WindowCalculator`). Timings with no fixed Islamic value (iqama delay per
  prayer, prayer length, after-prayer window) are `WindowConfig`, adjustable
  in Settings (`WindowConfigController`, `CacheKey.windowConfig`; ranges
  there) and read through `windowConfigProvider` by Home and the alerts.
- Always give adhan_dart a noon-UTC date (its "next day" is +24h, which breaks
  on DST-end days); its polar-circle resolution doesn't work, so the
  calculator throws `CalculationFailure` instead of returning bad times.
- Alerts: `features/alerts`. `AlertPlanner` (pure) → `NotificationService`
  (flutter_local_notifications) via `AlertsRepository`. Alarms are scheduled
  at absolute UTC instants (DST/time-zone safe), 7 days ahead, re-planned on
  app start, resume (throttled 30 min) and language change. Window-alert ids
  are minutes-since-epoch (≥ 1000); ids < 1000 are test alerts. Heads-ups
  come early by `AlertPlanner.leadTimes` (last third 15 min; adhan→iqama
  5 min, from the Home design), and Home's rows show the same lead times.
- Main tabs: `StatefulShellRoute` in `routes.dart` with `MainShell` +
  `AppTabBar` (Home · Duas · Windows · Settings). The shell sets no
  status-bar style of its own (`_StatusBar` in app.dart follows the theme).
- Motion (`core/components/motion.dart`): things move when they change and
  keep still at rest — no looping animations — and nothing moves with the
  phone's "remove animations" on (`Motion.reduced`/`Motion.of`). `Reveal`
  fades and lifts a widget in once, after a delay built into the animation
  (no timers); `Reveal.staggered` for lists (Home rows, Library shelves,
  Windows rows, Settings, My duas, every onboarding screen through
  `OnboardingLayout`). Pages fade and rise in
  (`SoftRisePageTransitionsBuilder`, Android); tabs fade on switching
  (`_TabFade`, never remounting the shell); the splash builds up mark →
  name → branch → verse; the hero card cross-fades when the featured window
  changes and its bar fills from empty; on the Dua screen the next dua
  slides in from the reading direction's end (the previous from its
  start), the tasbih counter presses in, rolls its figure and sends a halo
  out at the target (one per dua: `key: ValueKey(dua.id)`), and the
  bookmark pops. A finished window's ✓ (`PopIn`, a delay built in) pops
  on its Home row and Library shelf as the tile turns honey, and its day in
  the week: Flutter pauses a covered page's animations, so `PlayOnScreen`
  holds those parts' last look while the Dua screen covers them and they
  animate on the way back. Reset turns its arrow back a full circle as the
  count rolls down. At rest every screen was checked pixel-identical to
  before (again 2026-12-01). No stock animation assets: they'd clash with the designer's
  illustrations.
- Windows tab (alert control): `WindowsPage` with one `AlertToggle` per
  switch — morning and evening adhkar share one; the design's "when it
  rains" is left out of v1 (it would need a weather service to see the
  location). Switches only control alerts: they're saved by
  `EnabledWindowTypes` (`CacheKey.enabledWindows`; default all on except
  after-prayer), and Home still lists switched-off windows, faded as
  silent. A change re-plans the alarms through `_AlertScheduler`;
  `AlertsController` queues a forced run asked for mid-run, so the last
  change always lands. `AppSwitch` is drawn to the design (44 × 26) and,
  like the design, doesn't mirror in Arabic. Each row starts with the
  window's icon on a small tile (honey for adhkar, green otherwise). Only
  the switch shows a row is off — Mariam's call over the design's muted
  row, which looked unusable.
- Warm Home (Figma ١٦, page "Ijaba — v2"): `HomeHeader` is a greeting for
  the time of day (`homeGreetingProvider`, `HomeGreeting.at`: the last
  third first, then Friday from Fajr to Maghrib, then by today's prayers;
  by the clock without a location) with the Gregorian date and the app
  logo (`IjabaLogo`, `assets/brand/ijaba_logo*.svg`; no search — the
  design dropped it). Below: the end-of-onboarding welcome (`WelcomeCard`,
  once, flagged by `OnboardingController.complete` via
  `CacheKey.welcomePending`), the reminder card (`ReminderCard`, verses in
  `home/data/reminders.dart`, the next one each app start —
  `reminderStartProvider`, `CacheKey.reminderIndex` — swipe for others),
  the hero card, the etiquette entry card, then the day's windows. The
  frame's hero has the corner illustration; Mariam's row layout stays.
- آداب الدعاء (Figma ١٥): `EtiquettePage` (`/etiquette`), items in
  `features/etiquette/data/etiquette.dart` (strings `etiquette.<id>_*`),
  sources in docs/DUA_SOURCES.md; signed off 2026-11-20
  (`etiquetteVerified` — while false, the design's "المصادر تُراجَع قبل
  النشر" shows).
- Completion (Figma ١٤): on a window's or shelf's last dua "Next" reads
  "تمّ" and opens `CompletionPage` (`/done`, `CompletionArgs` as extra);
  closing it closes the Dua screen too. `Completion.of(selection)` says what
  was finished; `ordinal()` (`core/utils/ordinal.dart`, Arabic words to 31,
  by gender) names the day;
  the chip is "يومك الرابع هذا الأسبوع" (the week's days, as on Home), shown
  only when a window's duas were finished (other shelves light no day). The share
  line opens Android's share sheet (`android_intent_plus`) with the Play
  link. A count reaching its target (repeat > 1) shows the
  "اكتمل التسبيح" toast over the dua (Figma ١٧).
- Finished windows (Figma ١٦ updated, ١٨–١٩, `features/progress`):
  `DuaRecords` (`CacheKey.duaRecords`) keeps one `DuaRecord` per window
  and day — the window, which prayer's (adhan→iqama and after-prayer come
  with each prayer: the one open, else the last begun, else the next —
  `TodayWindows.instanceOf`), the day, the time — written when a window's
  duas are finished (from Home, an alert, or the morning/evening/last-third
  shelf; `LibraryCategory.window`). On the phone only, never shared or
  notified, only ever added. The day is `TodayWindows.day`: from Fajr to the
  next Fajr, so the night (and its last third, finished at 3 am) belongs to
  the day before; the calendar day without a location. Home's ✓ rows, the
  Library's ✓ shelves, the week (`duaDaysProvider`, the records' days) and
  the count in Settings all read them. Earlier versions' dates (`duaDays`,
  first-version `completions`) were folded in as window-less records (they
  light their day, mark no row). `DuaWeek` (pure) lays out Saturday→Friday
  (by the calendar day):
  done (honey with the logo's star, `LogoStar` — Friday's bigger), today
  (green ring), missed (quiet sand, no red), future (dashed); the line is
  the hadith mid-week, "أسبوع كامل…" at 7/7, "أسبوع جديد…" on Saturday.
  `WeekTracker` sits on Home under the reminder; a day lighting up pops in.
  `DaysCard` ("أيامك مع إجابة": the total, since the first day, "بينك
  وبين الله — لا يراه أحد غيرك 🤍") is in Settings above "التطبيق" only,
  once there's a day. No all-time streak.
- Warm notification wording (Figma ١٧, `AlertText`): the last third
  ("يقترب" for the 15-minute heads-up, "بدأ" at its start), the Friday
  hour and morning adhkar, when an alert is for that window alone; others
  keep "name · time". My duas' empty state is the frame's card.
- Home: `features/home`. `todayWindowsProvider` (windows open now or starting
  in the next 24 h, from yesterday/today/tomorrow's prayer days) is recomputed
  on each `clockProvider` tick (20 s). The hero card shows
  `TodayWindows.hero`: every open window, highest `featurePriority` first,
  else the next one ("up next" state is ours — the design only shows "open
  now"; it gets the "التالية" badge and an empty progress bar). When several
  are open at once (Mariam's idea; no design) the reader swipes between
  them like the reminder card, with `CardDots` under the button; a swiped-to
  window stays until it closes. Ready for windows to come (rain). The window's illustration sits at the end of the
  text (left in Arabic), centred on the block from the badge down to the
  countdown — Mariam's call over the handover's corner placement, which
  looked stuck to the top. It's drawn at its full 160 × 120, reaching into
  the card's end padding (`OverflowBox`) so the title keeps two lines, and
  fades out at its foot (`ShaderMask`). The progress bar and button run full
  width below.
  The card colour and Amiri title stay as in the design. "نوافذ اليوم" lists
  the whole day's windows (`TodayWindows.windows`; Mariam's call — not just
  those left); one gone by unfinished is faded with "الظهر · انتهت · ١١:٤٠" (no red,
  like a silent one); rows are cards (Figma ١٦ updated, `WindowRow`): icon on a
  tile, finished → honey tile with `DoneBadge` and "أتممتها اليوم ✓ الساعة
  ٦:٢٥ ص" (the ✓ is Lucide's: neither font has one), open → ruled in green
  on the recessed paper, silent → faded. The header's end reads "أتممت ٣ من ٤
  اليوم" (of the day's windows) once one is done, else the "تعديل" link to the
  Windows tab. A tap opens the window's Dua screen, finished or not (ours —
  the design's rows aren't buttons). The Hijri date is Umm al-Qura by
  civil date (package `hijri`; month names come from l10n). "Make dua now"
  opens the Dua screen for the featured window; search opens the Library
  (Duas tab) with its search field focused (`AppRoutes.librarySearch()`, a
  fresh `?search=` value each time so a repeat tap focuses again).
- Dua screen: `features/duas`, outside the tab shell; opened alone (a
  tapped alert), Back goes Home. It steps through a `DuaSelection`: a
  window's duas (`/dua/<DuaWindowType name>` — Home, alerts), a Library
  shelf (`/library/<LibraryCategory name>`) or one search hit
  (`/library/dua/<id>`); the list is fixed for the visit. One dua at a time with
  Previous/Next, a tasbih counter (per dua, kept when going back) and a
  bookmark (`SavedDuas`, `CacheKey.savedDuas`). Reaching any count, 1
  included, shows "اكتمل التسبيح"; a tap past it shows it again and moves on
  as Next would (Mariam's). A reset button sits apart from the ring at the
  row's end, shown once there's a count. Follows the theme like
  every screen (Mariam's call; the design is a night screen).
  Content is `assets/data/duas.json` (`DuaCatalog`): `arabic`,
  `transliteration`, `meaning`/`source` by language code, `url` (where to
  check it), `verified`, `repeat`, and either `windows` (its alert windows'
  Dua screens) or `occasions` (`DuaOccasion` waking/sleep: alert-free,
  Library shelves only — never shown for a window; a window with no tagged
  duas falls back to all window duas). File order is display order. Long
  duas scroll, fading at the edges, each starting at its top.
- Library (Duas tab): `LibraryPage` — search (`DuaCatalog.search`, via
  `searchable()` in `core/utils/search_text.dart`, shared with the city
  search: harakat- and hamza-insensitive, over Arabic, transliteration and
  meanings; a text kept in two places, like Ayat al-Kursi, is listed
  once) and eight shelves (`LibraryCategory`): morning, evening, last third
  follow `windows`; before sleep and on waking (Mariam's, no design; after
  the evening's) follow `occasions`; "ma'thur" is the duas flagged
  `general: true`; "my duas" (`mine`) the user's own; saved is the
  bookmarks (an empty shelf can't be opened — except my duas, which opens
  its list).
  The morning, evening and last-third shelves show ✓ ("· أتممتها اليوم ✓"
  and a `DoneBadge`) once their window is finished today (Figma ٩ updated).
  The tiles hold the shelf's icon (the export has plain tiles; the
  handover's icons came later; waking uses Lucide's sun, since the
  handover's sunrise is the morning's); search results have no design
  and borrow the card style. Arabic only in the export; English mirrors it.
- My duas (Mariam's idea; no design — the Library's card style, an
  `AppBar`-based `PageBar` with a Lucide back chevron): `CustomDua` (text +
  windows, default the four dua windows, not the adhkar) saved by
  `CustomDuas` (`CacheKey.customDuas`, on the phone only). `MyDuasPage`
  (`/my-duas`: list, add, "read them" → `/library/mine`) and
  `CustomDuaEditorPage` (`/my-duas/new`, `/my-duas/edit/<id>`: text,
  windows, delete). `duaCatalogProvider` (presentation) is the bundled
  catalog (`bundledDuaCatalogProvider`, the asset) plus the user's duas as
  `Dua(mine: true)` after them — so a window's Dua screen, alerts, search
  and the Library include them. On the Dua screen they show "من أدعيتك"
  instead of a source and a pencil (edit) instead of the bookmark; text
  with no Arabic letters runs left-to-right. Tests that need them override
  `bundledDuaCatalogProvider`; overriding `duaCatalogProvider` leaves them
  out. Not in v1: reminders per dua, sharing, backup.
- Seasons (`features/seasons`; Ramadan and Arafah ship dormant and switch
  themselves on by the Hijri date — Mariam's "Ramadan dua buddy"):
  `SeasonCalendar` (Umm al-Qura via `hijri`, moved by the user's
  `HijriOffset` ±2 days — Settings "التاريخ الهجري", `CacheKey.hijriOffset`;
  Ramadan 1448 = 8 Feb–8 Mar 2027, Arafah 15 May) gives each dua day a
  `SeasonDay` (its night is the eve of the next Hijri day: the night of the
  21st follows the 20th's Maghrib). `WindowCalculator` adds, on their days:
  `iftar` (the last `WindowConfig.iftarLead` before Maghrib, default 30 min;
  framed as the fasting person's dua — the "at iftar" narrations are weak),
  `suhoor` (`suhoorLead` before the Fajr that begins a fast), `qadrNight`
  (the last ten: Isha→Fajr, `DuaWindow.ramadanNight`, odd nights marked),
  `arafah` (Fajr→Maghrib) — Settings "أوقات رمضان" sets the two leads.
  They flow through Home's rows, the hero (`featurePriority`), records,
  alerts (warm wording, Windows tab switches "رمضان" and "يوم عرفة"), the
  custom-dua editor's choices. `EnabledWindowTypes` now saves
  `{on, known}` so a window added in an update starts on (the old list
  format reads as the first versions' six). In Ramadan Home's week becomes
  `RamadanTracker` (`RamadanMonth`, same records, ten days a row, the last
  ten named; no design — the week's card); `SeasonCard`s (Ramadan from its
  eve, the last ten, Eid 1–3 Shawwal, Arafah) show once a year on Home in
  the welcome card's look (`NoticeCardView`; dismissed ids in
  `CacheKey.seasonCards`); the reminder card takes `remindersFor(season)`
  (the year's now include three hadith on dua's virtue). Etiquette gained
  "أكثِر من الدعاء في الرخاء" and "اغتنم دعوة الصائم" (12 items, plural
  forms in "١٢ أدبًا"). Icons: iftar the lantern, suhoor the tasbih,
  qadrNight the mushaf (97:1), arafah the dua hands. Their hero art is
  Mariam's Lottie animations (`hero_iftar/suhoor/qadr/arafah.json`, 160 ×
  120, the illustrations' palette; package `lottie`): `WindowArtView` plays
  one once when the card shows its window and rests on the still frame
  (each is a seamless 5 s loop whose last frame is its first — "still"
  marker at 0), still with "remove animations" on. Debug builds only: Settings' "معاينة المواسم" moves the
  calendar (`SeasonPreview`, not saved) to day 1, night 27, Eid or Arafah.
- The dua list (71, researched with Mariam's go-ahead) and how it was
  made — sources, grading bar, exclusions, the source checks — is in
  `docs/DUA_SOURCES.md`. The base 50 are `verified` (Mariam's sign-off after
  the 2026-11-14 check, which dropped one whose grading al-Albani
  retracted); the 18 waking/sleep adhkar (Hisn al-Muslim 1–4, 99–111)
  after the 2026-11-18 checks; the 3 for Ramadan and Arafah after the
  2026-12-24 checks (sunnah.com now blocks scripts: text and gradings from
  the hadith-api mirror of the same collections). All 71 are `verified`.
  When adding duas: cut the Arabic from the source (sunnah.com primary page,
  official Hisn al-Muslim text, Quran API) rather than retyping it; only
  well-authenticated narrations; cite the reference you checked, with its
  link. A new dua starts `verified: false` (the app flags its source) until
  its source is checked and Mariam signs off; check gradings for later
  retractions too (al-Albani revised some). Arabic-mode meanings exist only where written (Arabic mode hides an
  empty one); long duas (> 120 chars) render smaller.
- Alert taps: each alert's payload is its window names (`AlertPayload`); a
  tap opens the Dua screen of the one Home would feature. While the app
  runs, `_AlertTapHandler` (app.dart) pushes it over the current screen. A
  tap that launched the app is followed by the **splash** when it moves on
  (`launchLinkProvider`, or `PendingAlertLink` if the plugin reported it as
  a live tap during the splash) — navigating any earlier loses to GoRouter's
  initial route and the splash timer. Verified on the emulator, warm and
  cold.
- Settings tab: `SettingsPage` — rows (`SettingsSection`/`SettingsRow`) open
  bottom sheets (`showOptionSheet`/`showAppSheet` in core/components; no
  design for them yet; they open on the root navigator so they cover the
  tab bar). Prayer settings (method — all adhan_dart methods but "other";
  Asr madhab; per-prayer adhan adjustment ±30 min, whose sheet shows today's
  calculated time → adjusted time) are saved by
  `PrayerSettingsController` (`CacheKey.prayerSettings`);
  `prayerSettingsProvider` reads it. "Iqama & prayer" (`IqamaSheet`) edits
  `WindowConfig`; both sheets use `StepperRow`. Signed minutes are wrapped in
  LTR isolate marks (`signedMinutes`) so "+٢" keeps its sign first in
  Arabic. Location re-uses onboarding's GPS
  detection and city picker. Location and settings changes re-plan the
  alerts. Alert tone and vibration open Android's settings for the alert
  channel (a channel's sound and vibration can't be changed by the app once
  created, and we have no sound files — the Windows tab says "بالنغمة التي
  تختارها"; a chime may come in an update). Night mode: `ThemePreference` —
  follow the phone (default), automatic after Maghrib (night from Maghrib
  until sunrise; the design's label), always light, always dark — saved by
  `ThemeController` (`features/settings`, `CacheKey.themeMode`);
  `themeModeProvider` turns it into a `ThemeMode`, re-checking after-Maghrib
  on each clock tick and following the phone until a location exists.
  `_StatusBar` (app.dart) sets the status-bar icons for the theme.
- Release (v1.0.0, 2026-11-20): signed with the upload key in
  `C:\Users\LENOVO\ijaba-release\` (outside the repo; `android/key.properties`,
  gitignored, points to it — without it release builds fall back to the
  debug key). Ship the app bundle (`flutter build appbundle`); absolutedevs
  uploads it (Play App Signing). R8 keeps `com.dexterous.**`
  (`android/app/proguard-rules.pro`) so saved alerts survive updates.
  `android:allowBackup="false"`: the saved location must never leave the
  phone, not even in a Google backup. Privacy policy: `docs/PRIVACY_POLICY.md`
  (needs hosting and a contact email). The developer alert-test page is gone.
- ABSoluteDevs credit (Figma ۰و): `MadeByCredit` — "صُنع بعناية بواسطة"
  and the ABS lockup (black badge, from their mark; reads left to right in
  both languages) — at the foot of the splash (reversed, fixed colours) and
  of Settings (reversed by night).
- The phone's navigation bar is hidden while the app is open; a swipe up
  shows it for a moment (`MainActivity`, re-applied after Flutter's
  `onPostResume` and on regaining focus). Done natively because
  `SystemChrome` can't hide only that bar with swipe-to-reveal. Checked on
  the Oppo (3-button navigation).
- Android's window behind Flutter is `@color/paper`, night-paper in
  `values-night/colors.xml`; the launch screen is brand green in both.
- App icons are native Android vector drawables (`res/drawable/ic_launcher_foreground.xml`,
  `ic_stat_ijaba.xml` for notifications); legacy PNGs cover API 24–25.

## Testing
- Widget tests pump `App(translations: TestTranslations())` with the fakes in
  `test/helpers/fakes.dart` (asset loading is unreliable in widget tests).
  Never use `SynchronousFuture` in an easy_localization `AssetLoader` — it
  combines loaders with `Future.wait`, which mishandles it (keys show raw).
- `test/features/onboarding/onboarding_screens_test.dart` lays out every
  onboarding screen on small/design/large phones and fails on overflow;
  `test/features/home/home_page_test.dart`,
  `test/features/windows/windows_page_test.dart` and
  `test/features/duas/dua_page_test.dart` do the same for Home, Windows and
  the Dua screen in both languages (the Dua tests use `designDuaCatalog()`:
  the real dua among dummies, as "2 of 7"). easy_localization remembers `setLocale` across tests in a file,
  so tests set the language they need every time.
- Design fidelity: `flutter test tool/design_check/design_check_test.dart`
  renders the screens at 390 × 844 to `build/design_check/` for comparison
  with the Figma PNG exports (the Figma MCP Starter plan allows only 20
  reads a month, so exports are the working path). Home renders the
  design's moment (Friday 03:12, `designTodayWindows()` in the fakes). The
  Settings sheets, the sleep/waking shelves' Dua screens and My duas (no
  design) are rendered too, to check by eye, and frames ١٤–١٧'s screens
  (completion, etiquette, Home with the welcome, My duas empty) — Home
  mid-week and Settings' 42 days are seeded like frames ١٨–١٩; entry animations get a
  second to finish (not on the splash, which moves on); and every
  screen but the splash again in the night palette, to
  `build/design_check/night/` (the night Dua frame is the one to compare).
  Home's moment is Thursday's night, with `designDuaRecords()` finishing
  three windows (frame ١٦ updated); 26–28 scroll to Home's rows (ar/en) and
  Settings' foot; 29–31 are Home on the night of the 27th of Ramadan (the
  calendar moved so that Thursday is the 26th); 32 is before iftar, with
  the iftar animation on the hero card.

- Play Store assets: `flutter test tool/store_assets/store_assets_test.dart`
  renders the screenshots (Arabic and English, 1080 × 1920, real duas) and
  the 1024 × 500 feature graphic (the splash's composition, laid out wide)
  to `build/store_assets/`; flatten the PNGs (no alpha) before uploading.

## Commands
- Codegen: `dart run build_runner build` (build_runner 2.15+ ignores
  `--delete-conflicting-outputs`).
- Locale keys, after editing translations:
  `dart run easy_localization:generate -S assets/translations -s en.json -f keys -O lib/generated -o locale_keys.g.dart`
- Add dependencies by editing `pubspec.yaml` then `flutter pub get`: on Windows
  `flutter pub add` goes through `flutter.bat`, which strips `^` from version
  constraints (from PowerShell and Git Bash alike).
