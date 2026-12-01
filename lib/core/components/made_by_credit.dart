import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ijaba/config/themes/app_colors.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

/// "صُنع بعناية بواسطة [ABS] ABSoluteDevs" (Figma ۰و): the team behind
/// Ijaba, at the foot of the splash and of Settings.
class MadeByCredit extends StatelessWidget {
  const MadeByCredit({this.onGreen = false, super.key});

  /// The reversed lockup, on the splash's green (fixed colours, like the
  /// splash).
  final bool onGreen;

  /// The ABS badge's black, from the publisher's mark.
  static const _black = Color(0xFF000000);

  @override
  Widget build(BuildContext context) {
    const day = AppColors.day;
    final colors = context.colors;
    // By night the light lockup on the dark paper: the reversed badge.
    final reversed = onGreen || colors.isNight;
    final badge = onGreen ? day.paper : (reversed ? colors.ink : _black);
    final badgeText = reversed ? _black : day.paper;
    final name = onGreen ? day.paper : colors.ink;
    final caption = onGreen
        ? day.greenPale.withValues(alpha: 0.7)
        : colors.muted;

    // Shrinks rather than overflowing with a large system font.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr(LocaleKeys.credit_made_by),
            style: context.textStyles.caption.copyWith(
              fontSize: 11.sp,
              color: caption,
            ),
          ),
          SizedBox(width: 8.w),
          // The publisher's lockup reads left to right in both languages.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22.r,
                  height: 22.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badge,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    'ABS',
                    style: context.textStyles.caption.copyWith(
                      fontSize: 7.sp,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      color: badgeText,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  'ABSoluteDevs',
                  style: context.textStyles.caption.copyWith(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: name,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
