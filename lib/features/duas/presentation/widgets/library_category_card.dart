import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/done_badge.dart';
import 'package:ijaba/core/utils/localized_digits.dart';
import 'package:ijaba/features/duas/data/model/library_category.dart';
import 'package:ijaba/features/duas/presentation/library_categories.dart';
import 'package:ijaba/generated/locale_keys.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A Library shelf: its icon on a tinted tile, name, how many it holds, and
/// a chevron. A window's shelf finished today (from here or the window)
/// shows ✓ (Figma ٩, updated).
class LibraryCategoryCard extends StatelessWidget {
  const LibraryCategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
    this.doneToday = false,
    super.key,
  });

  final LibraryCategory category;
  final int count;
  final bool doneToday;

  /// Null when there's nothing to open (no saved duas yet).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final language = context.locale.languageCode;
    final tile = Container(
      width: 42.r,
      height: 42.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: category.tileColor(context.colors),
        borderRadius: BorderRadius.circular(11.r),
      ),
      child: category.icon(
        size: 22.r,
        color: category.iconColor(context.colors),
      ),
    );
    return Material(
      color: context.colors.paperSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: context.colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(17.w, 17.h, 16.w, 17.h),
          child: Row(
            children: [
              DoneBadge.onTile(tile: tile, size: 16, shown: doneToday),
              SizedBox(width: 13.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(category.titleKey),
                      style: context.textStyles.listCardTitle,
                    ),
                    SizedBox(height: 2.h),
                    // "٢٣ ذكرًا · أتممتها اليوم ✓".
                    Text.rich(
                      TextSpan(
                        style: context.textStyles.listCardCaption,
                        children: [
                          TextSpan(
                            text: context.plural(
                              category.countKey,
                              count,
                              args: [localizedDigits(count, language)],
                            ),
                          ),
                          if (doneToday) ...[
                            TextSpan(
                              text:
                                  ' · ${context.tr(LocaleKeys.home_done_today)} ',
                              style: TextStyle(color: context.colors.honey),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Icon(
                                LucideIcons.check300,
                                size: 11.r,
                                color: context.colors.honey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                LucideIcons.chevronRight300Dir,
                size: 22.r,
                color: context.colors.faint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
