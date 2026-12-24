import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:ijaba/core/utils/localized_digits.dart';
import 'package:ijaba/features/progress/data/model/ramadan_month.dart';
import 'package:ijaba/features/progress/presentation/widgets/week_tracker.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// "رمضانك مع الدعاء": in Ramadan, the week's card becomes the month — ten
/// days to a row, the last ten named — with the week's marks (no design of
/// its own: the week's card, Figma ١٨). Private, like the week.
class RamadanTracker extends StatelessWidget {
  const RamadanTracker({required this.month, super.key});

  final RamadanMonth month;

  @override
  Widget build(BuildContext context) {
    final language = context.locale.languageCode;
    final colors = context.colors;
    Widget row(int from) => Row(
      children: [
        for (var day = from; day < from + 10; day++)
          Expanded(
            child: Center(
              child: day <= month.length
                  ? DayDot(mark: month.marks[day - 1], size: 22, star: 9)
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(19.w, 19.h, 19.w, 17.h),
      decoration: BoxDecoration(
        color: colors.paperSoft,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(LocaleKeys.ramadan_tracker_title),
                  style: context.textStyles.cardTitle.copyWith(
                    fontSize: 14.5.sp,
                  ),
                ),
              ),
              Text(
                context.tr(
                  LocaleKeys.ramadan_tracker_count,
                  namedArgs: {
                    'done': localizedDigits(month.done, language),
                    'total': localizedDigits(month.length, language),
                  },
                ),
                style: context.textStyles.chipValue.copyWith(
                  fontSize: 12.sp,
                  color: colors.honey,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          row(1),
          SizedBox(height: 10.h),
          row(11),
          SizedBox(height: 10.h),
          Text(
            context.tr(LocaleKeys.ramadan_tracker_last_ten),
            style: context.textStyles.caption.copyWith(
              fontSize: 10.sp,
              color: month.lastTen ? colors.honey : colors.muted,
            ),
          ),
          SizedBox(height: 6.h),
          row(21),
          SizedBox(height: 14.h),
          AnimatedSwitcher(
            duration: Motion.of(context, Motion.medium),
            child: Text(
              context.tr(
                month.lastTen
                    ? LocaleKeys.ramadan_tracker_line_last_ten
                    : LocaleKeys.ramadan_tracker_line,
              ),
              key: ValueKey(month.lastTen),
              textAlign: TextAlign.center,
              style: context.textStyles.body.copyWith(
                fontSize: 12.sp,
                height: 1.5,
                color: colors.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
