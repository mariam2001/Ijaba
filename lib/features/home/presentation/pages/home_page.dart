import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ijaba/config/routes/app_routes.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/error_view.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:ijaba/core/controllers/clock_controller.dart';
import 'package:ijaba/core/utils/localized_digits.dart';
import 'package:ijaba/features/alerts/data/datasource/alert_planner.dart';
import 'package:ijaba/features/home/data/reminders.dart';
import 'package:ijaba/features/home/presentation/controller/home_greeting_controller.dart';
import 'package:ijaba/features/home/presentation/controller/home_moments_controller.dart';
import 'package:ijaba/features/home/presentation/widgets/home_header.dart';
import 'package:ijaba/features/home/presentation/widgets/reminder_card.dart';
import 'package:ijaba/features/home/presentation/widgets/warm_cards.dart';
import 'package:ijaba/features/home/presentation/widgets/window_hero_card.dart';
import 'package:ijaba/features/home/presentation/widgets/window_row.dart';
import 'package:ijaba/features/progress/data/model/dua_record.dart';
import 'package:ijaba/features/progress/data/model/dua_week.dart';
import 'package:ijaba/features/progress/data/model/ramadan_month.dart';
import 'package:ijaba/features/progress/presentation/controller/dua_records_controller.dart';
import 'package:ijaba/features/progress/presentation/widgets/ramadan_tracker.dart';
import 'package:ijaba/features/progress/presentation/widgets/week_tracker.dart';
import 'package:ijaba/features/seasons/presentation/controller/seasons_controller.dart';
import 'package:ijaba/features/seasons/presentation/season_card.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/presentation/controller/enabled_windows_controller.dart';
import 'package:ijaba/features/windows/presentation/controller/today_windows_controller.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final today = ref.watch(todayWindowsProvider);
    final enabled = ref.watch(enabledWindowTypesProvider);
    const planner = AlertPlanner();
    final greeting = ref.watch(homeGreetingProvider);
    final welcome = ref.watch(welcomeCardProvider);
    final records = ref.watch(duaRecordsProvider);
    final language = context.locale.languageCode;
    // Ramadan, its last ten, Eid, Arafah: by the user's Hijri calendar.
    final season = ref.watch(seasonTodayProvider);
    final seasonCard = SeasonCard.of(
      season,
      ref.watch(dismissedSeasonCardsProvider),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(22.w, 27.h, 22.w, 24.h),
          children: [
            // The warm Home (Figma ١٦): greeting, a reminder, the
            // featured window, the etiquette, then the day's windows.
            Reveal(
              child: HomeHeader(now: now, greeting: greeting),
            ),
            SizedBox(height: 16.h),
            if (welcome) ...[
              Reveal(
                delay: const Duration(milliseconds: 40),
                child: WelcomeCardView(
                  onDismiss: ref.read(welcomeCardProvider.notifier).dismiss,
                ),
              ),
              SizedBox(height: 16.h),
            ],
            if (seasonCard case (final card, final id)) ...[
              Reveal(
                delay: const Duration(milliseconds: 40),
                child: NoticeCardView(
                  title: context.tr(card.titleKey),
                  body: context.tr(card.bodyKey),
                  onDismiss: () => ref
                      .read(dismissedSeasonCardsProvider.notifier)
                      .dismiss(id),
                ),
              ),
              SizedBox(height: 16.h),
            ],
            Reveal(
              delay: const Duration(milliseconds: 60),
              child: ReminderCard(
                start: ref.watch(reminderStartProvider),
                items: remindersFor(season),
              ),
            ),
            SizedBox(height: 16.h),
            // Figma ١٨: the week, lit by the days duas were finished — in
            // Ramadan, the month.
            Reveal(
              delay: const Duration(milliseconds: 85),
              // A day lit on the Dua screen pops in when Home shows again.
              child: PlayOnScreen(
                child: season.fasting
                    ? RamadanTracker(
                        month: RamadanMonth(
                          season: season,
                          calendar: ref.watch(seasonCalendarProvider),
                          doneDays: ref.watch(duaDaysProvider),
                        ),
                      )
                    : WeekTracker(
                        week: DuaWeek(now, ref.watch(duaDaysProvider)),
                      ),
              ),
            ),
            SizedBox(height: 16.h),
            // Recomputed on every clock tick: keep showing the last result.
            ...today.when(
              skipLoadingOnReload: true,
              loading: () => [
                SizedBox(height: 200.h),
                const Center(child: CircularProgressIndicator()),
              ],
              error: (error, _) => [ErrorView(error: error)],
              data: (today) {
                // The whole day's windows, each with its record (✓) if
                // finished.
                final rows = <(DuaWindow, DuaRecord?)>[
                  for (final window in today.windows)
                    (
                      window,
                      records
                          .where((record) => record.isFor(window, today.day))
                          .firstOrNull,
                    ),
                ];
                final finished = rows.where((row) => row.$2 != null).length;
                return [
                  if (today.hero.isNotEmpty)
                    Reveal(
                      delay: const Duration(milliseconds: 70),
                      child: WindowHeroCard(
                        windows: today.hero,
                        now: now,
                        onMakeDua: (window) =>
                            context.push(AppRoutes.duaFor(window.type.name)),
                      ),
                    ),
                  SizedBox(height: 16.h),
                  Reveal(
                    delay: const Duration(milliseconds: 110),
                    child: EtiquetteEntryCard(
                      onTap: () => context.push(AppRoutes.etiquette),
                    ),
                  ),
                  SizedBox(height: 26.h),
                  // Then the list, row after row.
                  Reveal(
                    delay: const Duration(milliseconds: 130),
                    child: PlayOnScreen(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr(LocaleKeys.home_today),
                              style: context.textStyles.sectionTitle,
                            ),
                          ),
                          // "أتممت ٣ من ٤ اليوم" once one is done (Figma ١٦);
                          // till then, the way to the alert switches.
                          AnimatedSwitcher(
                            duration: Motion.of(context, Motion.medium),
                            child: finished > 0
                                ? Text(
                                    key: ValueKey(finished),
                                    context.tr(
                                      LocaleKeys.home_done_count,
                                      namedArgs: {
                                        'done': localizedDigits(
                                          finished,
                                          language,
                                        ),
                                        'total': localizedDigits(
                                          rows.length,
                                          language,
                                        ),
                                      },
                                    ),
                                    style: context.textStyles.caption.copyWith(
                                      fontSize: 12.sp,
                                      color: context.colors.honey,
                                    ),
                                  )
                                // Its own node, so screen readers offer it as a
                                // button.
                                : Semantics(
                                    key: const ValueKey('edit'),
                                    container: true,
                                    button: true,
                                    child: GestureDetector(
                                      onTap: () =>
                                          context.go(AppRoutes.windows),
                                      child: Text(
                                        context.tr(LocaleKeys.home_edit),
                                        style: context.textStyles.caption
                                            .copyWith(
                                              fontSize: 12.sp,
                                              color: context.colors.greenInk,
                                            ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (rows.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.h),
                      child: Text(
                        context.tr(LocaleKeys.home_nothing_left),
                        textAlign: TextAlign.center,
                        style: context.textStyles.cardSubtitle,
                      ),
                    ),
                  ...Reveal.staggered(
                    start: const Duration(milliseconds: 170),
                    [
                      for (final (window, done) in rows)
                        Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          // Finished on the Dua screen: the ✓ pops in once
                          // Home shows again.
                          child: PlayOnScreen(
                            child: WindowRow(
                              window: window,
                              now: now,
                              done: done,
                              alertOn: enabled.contains(window.type),
                              leadTime: planner.leadTimeOf(window.type),
                              // Finished or not, it opens again.
                              onTap: () => context.push(
                                AppRoutes.duaFor(window.type.name),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}
