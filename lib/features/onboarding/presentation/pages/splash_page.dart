import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ijaba/config/routes/app_routes.dart';
import 'package:ijaba/config/themes/app_colors.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/branch_ornament.dart';
import 'package:ijaba/core/components/ijaba_mark.dart';
import 'package:ijaba/core/components/made_by_credit.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:ijaba/features/alerts/presentation/controller/launch_link_controller.dart';
import 'package:ijaba/features/onboarding/presentation/controller/onboarding_controller.dart';
import 'package:ijaba/generated/locale_keys.g.dart';

class SplashPage extends HookConsumerWidget {
  const SplashPage({super.key});

  static const duration = Duration(milliseconds: 1800);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start looking for a launching alert tap right away.
    ref.watch(launchLinkProvider);
    useEffect(() {
      var active = true;
      Future<void> leave() async {
        await Future<void>.delayed(duration);
        if (!active) return;
        // Launched by tapping an alert: straight to its window's duas. A slow
        // first start may still be finding out, so wait a moment for it.
        var link = ref.read(pendingAlertLinkProvider);
        if (link == null) {
          try {
            link = await ref
                .read(launchLinkProvider.future)
                .timeout(const Duration(seconds: 3), onTimeout: () => null);
          } on Object {
            link = null;
          }
        }
        if (!active || !context.mounted) return;
        link ??= ref.read(pendingAlertLinkProvider);
        final onboarded = ref.read(onboardingControllerProvider);
        context.go(!onboarded ? AppRoutes.language : link ?? AppRoutes.home);
      }

      unawaited(leave());
      return () => active = false;
    }, const []);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.day.green,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            // Free space is split in the Figma frame's proportions, so the
            // layout matches it at 390 × 844 and compresses on short phones.
            child: Column(
              children: [
                const Spacer(flex: 255),
                // The mark rises in, then the name, the branch and the
                // verse, one after another.
                Reveal(
                  child: IjabaMark(width: 68.r, color: AppColors.day.paper),
                ),
                SizedBox(height: 27.h),
                Reveal(
                  delay: const Duration(milliseconds: 140),
                  child: Text(
                    context.tr(LocaleKeys.app_name),
                    style: context.textStyles.wordmark.copyWith(
                      color: AppColors.day.paper,
                    ),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 200),
                  child: Text(
                    context.tr(LocaleKeys.app_latin_name),
                    style: context.textStyles.subtitle.copyWith(
                      fontSize: 12.sp,
                      letterSpacing: 3.8.sp,
                      color: AppColors.day.greenPale,
                    ),
                  ),
                ),
                SizedBox(height: 25.h),
                Reveal(
                  delay: const Duration(milliseconds: 300),
                  offset: Offset.zero,
                  child: BranchOrnament(
                    width: 146.r,
                    color: AppColors.day.greenPale.withValues(alpha: 0.45),
                  ),
                ),
                const Spacer(flex: 276),
                Reveal(
                  delay: const Duration(milliseconds: 420),
                  offset: Offset.zero,
                  child: Text(
                    context.tr(LocaleKeys.splash_verse),
                    textAlign: TextAlign.center,
                    style: context.textStyles.dua.copyWith(
                      fontSize: 17.sp,
                      color: AppColors.day.greenPale,
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                // Figma ۰و: who makes Ijaba, last to arrive.
                const Reveal(
                  delay: Duration(milliseconds: 520),
                  offset: Offset.zero,
                  child: MadeByCredit(onGreen: true),
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
