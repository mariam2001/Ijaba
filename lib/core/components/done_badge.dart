import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ijaba/config/themes/app_colors.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The ✓ on the corner of a finished window's tile (Figma ١٦): a honey
/// disc in a ring of the recessed paper. Place it with [onTile]; it pops in
/// when the window is finished.
class DoneBadge extends StatelessWidget {
  const DoneBadge({required this.size, super.key});

  /// Home's rows use 18, the Library's shelves 16.
  final double size;

  /// [tile] with the badge over its top end corner, [size] / 3 outside it,
  /// while [shown].
  static Widget onTile({
    required Widget tile,
    required double size,
    required bool shown,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      tile,
      PositionedDirectional(
        top: -(size / 3).r,
        end: -(size / 3).r,
        child: PopIn(
          shown: shown,
          child: DoneBadge(size: size),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Container(
    width: size.r,
    height: size.r,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.colors.honey,
      border: Border.all(color: context.colors.paperWarm, width: 2),
    ),
    // White on honey in both themes, like the week's stars.
    child: Icon(
      LucideIcons.check300,
      size: (size * 0.55).r,
      color: AppColors.day.paperSoft,
    ),
  );
}
