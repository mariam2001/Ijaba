import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/app_icon.dart';
import 'package:ijaba/core/components/done_badge.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:ijaba/core/utils/localized_digits.dart';
import 'package:ijaba/features/progress/data/model/dua_record.dart';
import 'package:ijaba/features/windows/data/model/dua_window.dart';
import 'package:ijaba/features/windows/data/model/dua_window_type.dart';
import 'package:ijaba/features/windows/presentation/alert_timing.dart';
import 'package:ijaba/features/windows/presentation/window_art.dart';
import 'package:ijaba/features/windows/presentation/window_names.dart';
import 'package:ijaba/generated/locale_keys.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// One of "نوافذ اليوم" (Figma ١٦): a card with the window's icon on a
/// tile, its name and detail, and its start time. Finished today: a honey
/// tile with ✓ and "أتممتها اليوم ✓ الساعة ٦:٢٥ ص" — it still opens. Open
/// now: ruled in green. Gone by unfinished ("انتهت · ١١:٤٠", no red) or
/// silent (alert switched off on the Windows screen): faded. A tap opens the
/// window's duas.
class WindowRow extends StatelessWidget {
  const WindowRow({
    required this.window,
    required this.now,
    required this.alertOn,
    required this.leadTime,
    required this.onTap,
    this.done,
    super.key,
  });

  final DuaWindow window;
  final DateTime now;

  /// Whether this kind of window alerts.
  final bool alertOn;

  /// How long before the window its alert fires (from the alert planner).
  final Duration leadTime;

  final VoidCallback onTap;

  /// Today's record of its duas finished, if they were.
  final DuaRecord? done;

  @override
  Widget build(BuildContext context) {
    final language = context.locale.languageCode;
    final colors = context.colors;
    final open = window.isOpenAt(now);
    final finished = done != null;
    final ended = !window.end.isAfter(now);
    final faded = (ended || !alertOn) && !open && !finished;
    final ruled = open && !finished;
    final adhkar =
        window.type == DuaWindowType.morningAdhkar ||
        window.type == DuaWindowType.eveningAdhkar;
    final honey = finished || (adhkar && !faded);

    // Finishing a window turns its tile honey as the ✓ pops in.
    final duration = Motion.of(context, Motion.medium);
    final tile = AnimatedContainer(
      duration: duration,
      curve: Motion.curve,
      width: 42.r,
      height: 42.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: faded
            ? colors.paperWarm
            : honey
            ? colors.honeyPale
            : colors.greenPale,
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(
          end: faded
              ? colors.faint
              : honey
              ? colors.honey
              : colors.greenInk,
        ),
        duration: duration,
        builder: (context, color, _) =>
            AppIconView(windowIcon(window.type), size: 22.r, color: color!),
      ),
    );

    return Material(
      color: ruled ? colors.paperWarm : colors.paperSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: ruled
            ? BorderSide(color: colors.greenInk, width: 1.5)
            : BorderSide(color: colors.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(15.w, 13.h, 15.w, 13.h),
          child: Row(
            children: [
              DoneBadge.onTile(tile: tile, size: 18, shown: finished),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(windowNameKey(window.type)),
                      style: context.textStyles.listCardTitle.copyWith(
                        color: finished
                            ? colors.inkSoft
                            : faded
                            ? colors.faint
                            : colors.ink,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // The detail gives way to "أتممتها اليوم ✓ …".
                    AnimatedSwitcher(
                      duration: duration,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...previous, ?current],
                      ),
                      child: switch (done) {
                        final done? => _DoneLine(
                          key: const ValueKey('done'),
                          done: done,
                          language: language,
                        ),
                        null => Text(
                          _detail(
                            context,
                            language,
                            open: open,
                            ended: ended,
                          ),
                          key: const ValueKey('detail'),
                          style: context.textStyles.listCardCaption.copyWith(
                            color: open ? colors.greenInk : colors.muted,
                          ),
                        ),
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                DateFormat('h:mm', language).format(window.start.toLocal()),
                style: context.textStyles.listCardCaption.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "مفتوحة الآن · حتى ٤:٣٠", "الظهر · انتهت · ١١:٤٠", "الفجر · تنبيه
  /// قبل ٥ دقائق", "الفجر · صامت", "الجمعة · آخر ساعة قبل المغرب".
  String _detail(
    BuildContext context,
    String language, {
    required bool open,
    required bool ended,
  }) {
    if (ended) {
      return [
        if (window.prayer case final prayer?) context.tr(prayerNameKey(prayer)),
        context.tr(
          LocaleKeys.home_ended,
          namedArgs: {
            'time': DateFormat('h:mm', language).format(window.end.toLocal()),
          },
        ),
      ].join(' · ');
    }
    if (open) {
      return context.tr(
        LocaleKeys.home_open_ends,
        namedArgs: {
          'time': DateFormat('h:mm', language).format(window.end.toLocal()),
        },
      );
    }
    final prayer = window.prayer;
    final parts = [
      if (prayer != null) context.tr(prayerNameKey(prayer)),
      if (!alertOn)
        context.tr(LocaleKeys.home_silent)
      else
        switch (window.type) {
          DuaWindowType.afterPrayer => context.tr(
            LocaleKeys.alert_control_quiet_alert,
          ),
          DuaWindowType.fridayHour =>
            '${DateFormat.EEEE(language).format(window.start.toLocal())} · '
                '${context.tr(LocaleKeys.home_friday_hour_hint)}',
          DuaWindowType.morningAdhkar => context.tr(
            LocaleKeys.home_morning_adhkar_hint,
          ),
          DuaWindowType.eveningAdhkar => context.tr(
            LocaleKeys.home_evening_adhkar_hint,
          ),
          DuaWindowType.lastThirdOfNight ||
          DuaWindowType.adhanToIqama => alertTimingText(context, leadTime),
          DuaWindowType.iftar => context.tr(LocaleKeys.home_iftar_hint),
          DuaWindowType.suhoor => context.tr(LocaleKeys.home_suhoor_hint),
          DuaWindowType.qadrNight => qadrNightText(
            context,
            window.ramadanNight,
            language,
          ),
          DuaWindowType.arafah => context.tr(LocaleKeys.home_arafah_hint),
        },
    ];
    return parts.join(' · ');
  }
}

/// "أتممتها اليوم ✓ الساعة ٦:٢٥ ص", in honey. The ✓ is the Lucide check:
/// neither font has one.
class _DoneLine extends StatelessWidget {
  const _DoneLine({
    required this.done,
    required this.language,
    super.key,
  });

  final DuaRecord done;
  final String language;

  @override
  Widget build(BuildContext context) {
    final at = done.at;
    final style = context.textStyles.listCardCaption.copyWith(
      color: context.colors.honey,
      fontWeight: FontWeight.w400,
    );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '${context.tr(LocaleKeys.home_done_today)} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(
              LucideIcons.check300,
              size: 12.r,
              color: context.colors.honey,
            ),
          ),
          if (at != null)
            TextSpan(
              text:
                  ' ${context.tr(LocaleKeys.home_done_at, namedArgs: {'time': DateFormat('h:mm a', language).format(at.toLocal())})}',
            ),
        ],
      ),
    );
  }
}

/// "الليلة ٢٧ · ليلة وترية" — a night of the last ten, odd ones marked
/// (Laylat al-Qadr is sought in the odd nights, al-Bukhari 2017).
String qadrNightText(BuildContext context, int? night, String language) {
  if (night == null) return '';
  final text = context.tr(
    LocaleKeys.home_qadr_night,
    namedArgs: {'night': localizedDigits(night, language)},
  );
  return night.isOdd
      ? '$text · ${context.tr(LocaleKeys.home_odd_night)}'
      : text;
}
