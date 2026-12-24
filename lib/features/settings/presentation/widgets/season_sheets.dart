import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/utils/localized_digits.dart';
import 'package:ijaba/features/seasons/data/model/season.dart';
import 'package:ijaba/features/seasons/presentation/controller/seasons_controller.dart';
import 'package:ijaba/features/settings/presentation/widgets/adjustment_sheet.dart';
import 'package:ijaba/features/settings/presentation/widgets/stepper_row.dart';
import 'package:ijaba/features/windows/presentation/controller/window_config_controller.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// "١٥ رجب ١٤٤٨".
String hijriDateText(BuildContext context, HijriDay day) {
  final language = context.locale.languageCode;
  final month = context.tr('hijri_months.m${day.month}');
  return '${localizedDigits(day.day, language)} $month '
      '${localizedDigits(day.year, language)}';
}

/// "التاريخ الهجري": days to move Umm al-Qura by, for a country that begins
/// its months a day before or after it, with today's date as it then reads.
/// Ramadan's and Arafah's windows follow (and the alerts are re-planned).
class HijriSheet extends ConsumerWidget {
  const HijriSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offset = ref.watch(hijriOffsetProvider);
    final controller = ref.read(hijriOffsetProvider.notifier);
    final today = ref.watch(seasonTodayProvider).today;
    const range = HijriOffset.range;
    final language = context.locale.languageCode;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 22.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr(LocaleKeys.settings_hijri_hint),
            style: context.textStyles.listCardCaption,
          ),
          SizedBox(height: 12.h),
          StepperRow(
            label: context.tr(LocaleKeys.settings_hijri_adjust),
            caption: Text(
              context.tr(
                LocaleKeys.settings_hijri_today,
                namedArgs: {'date': hijriDateText(context, today)},
              ),
              style: context.textStyles.listCardCaption,
            ),
            value: offset == 0
                ? context.tr(LocaleKeys.settings_hijri_umm_al_qura)
                : signedMinutes(offset, language),
            onMinus: offset > range.min ? () => controller.nudge(-1) : null,
            onPlus: offset < range.max ? () => controller.nudge(1) : null,
          ),
        ],
      ),
    );
  }
}

/// "أوقات رمضان": how long before Maghrib "قبيل الإفطار" opens, and before
/// Fajr the suhoor window — neither has a fixed value.
class RamadanTimesSheet extends ConsumerWidget {
  const RamadanTimesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(windowConfigProvider);
    final controller = ref.read(windowConfigControllerProvider.notifier);
    final language = context.locale.languageCode;
    const iftar = WindowConfigController.iftarRange;
    const suhoor = WindowConfigController.suhoorRange;
    VoidCallback? step(
      Duration current,
      ({int min, int max}) range,
      int delta,
      Future<void> Function(int delta) nudge,
    ) {
      final next = current.inMinutes + delta;
      return next < range.min || next > range.max ? null : () => nudge(delta);
    }

    Widget row(
      String label,
      String caption,
      Duration value,
      ({int min, int max}) range,
      Future<void> Function(int delta) nudge,
    ) => StepperRow(
      label: context.tr(label),
      caption: Text(
        context.tr(caption),
        style: context.textStyles.listCardCaption,
      ),
      value: localizedDigits(value.inMinutes, language),
      onMinus: step(value, range, -5, nudge),
      onPlus: step(value, range, 5, nudge),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 22.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr(LocaleKeys.settings_ramadan_times_hint),
            style: context.textStyles.listCardCaption,
          ),
          SizedBox(height: 12.h),
          row(
            LocaleKeys.settings_iftar_lead,
            LocaleKeys.settings_iftar_lead_caption,
            config.iftarLead,
            iftar,
            controller.nudgeIftarLead,
          ),
          row(
            LocaleKeys.settings_suhoor_lead,
            LocaleKeys.settings_suhoor_lead_caption,
            config.suhoorLead,
            suhoor,
            controller.nudgeSuhoorLead,
          ),
        ],
      ),
    );
  }
}

/// Debug builds only: the days of the seasons to preview, each as the
/// number of days to move the calendar so today becomes that day.
List<({String label, ({int month, int day})? target})> seasonPreviews = [
  (label: LocaleKeys.settings_preview_off, target: null),
  (label: LocaleKeys.settings_preview_ramadan, target: (month: 9, day: 1)),
  // The 26th's day: its night is the 27th, an odd one of the last ten.
  (label: LocaleKeys.settings_preview_night27, target: (month: 9, day: 26)),
  (label: LocaleKeys.settings_preview_eid, target: (month: 10, day: 1)),
  (label: LocaleKeys.settings_preview_arafah, target: (month: 12, day: 9)),
];

/// The preview shift that makes [today] (a local date) the coming [month]
/// [day], given the user's own [offset].
int previewShift(
  DateTime today, {
  required int month,
  required int day,
  required int offset,
}) {
  const calendar = SeasonCalendar();
  final now = calendar.hijriOf(today);
  var year = now.year;
  if (month < now.month || (month == now.month && day < now.day)) year++;
  final target = calendar.dateOf(year, month, day);
  return target.difference(today).inDays - offset;
}
