import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ijaba/config/routes/app_routes.dart';
import 'package:ijaba/config/themes/app_theme_context.dart';
import 'package:ijaba/core/components/error_view.dart';
import 'package:ijaba/core/components/motion.dart';
import 'package:ijaba/features/duas/data/model/dua.dart';
import 'package:ijaba/features/duas/data/model/library_category.dart';
import 'package:ijaba/features/duas/presentation/controller/dua_catalog_controller.dart';
import 'package:ijaba/features/duas/presentation/controller/saved_duas_controller.dart';
import 'package:ijaba/features/duas/presentation/widgets/dua_search_result.dart';
import 'package:ijaba/features/duas/presentation/widgets/library_category_card.dart';
import 'package:ijaba/features/progress/presentation/controller/dua_records_controller.dart';
import 'package:ijaba/features/windows/presentation/controller/today_windows_controller.dart';
import 'package:ijaba/generated/locale_keys.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The Duas tab: search, and the shelves — morning, evening, last third,
/// ma'thur, saved. A shelf opens in the Dua screen, one dua at a time.
class LibraryPage extends HookConsumerWidget {
  const LibraryPage({this.searchRequest, super.key});

  /// Set (to a new value each time) when opened to search, from Home: the
  /// search field takes the focus.
  final String? searchRequest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = useTextEditingController();
    final searchFocus = useFocusNode();
    useEffect(() {
      if (searchRequest != null) searchFocus.requestFocus();
      return null;
    }, [searchRequest]);
    final query = useValueListenable(search).text.trim();
    final catalog = ref.watch(duaCatalogProvider);
    final saved = ref.watch(savedDuasProvider);
    // A window's shelf shows ✓ once its duas are finished today — the day
    // as on Home (the night belongs to the day before).
    final records = ref.watch(duaRecordsProvider);
    final now = DateTime.now();
    final day =
        ref.watch(todayWindowsProvider).value?.day ??
        DateTime(now.year, now.month, now.day);
    bool doneToday(LibraryCategory category) => records.any(
      (record) =>
          record.window != null &&
          record.window == category.window &&
          record.prayer == null &&
          record.day == day,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(22.w, 32.h, 22.w, 24.h),
          children: [
            Text(
              context.tr(LocaleKeys.library_title),
              style: context.textStyles.screenTitleFor(context.locale),
            ),
            SizedBox(height: 14.h),
            _SearchField(controller: search, focusNode: searchFocus),
            SizedBox(height: 22.h),
            ...catalog.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (error, _) => [ErrorView(error: error)],
              data: (catalog) => query.isEmpty
                  ? Reveal.staggered([
                      for (final category in LibraryCategory.values)
                        _Spaced(
                          // A shelf finished on the Dua screen gets its ✓
                          // once the Library shows again.
                          PlayOnScreen(
                            child: LibraryCategoryCard(
                              category: category,
                              count: category.of(catalog, saved).length,
                              doneToday: doneToday(category),
                              // "My duas" opens its list (add, edit, read),
                              // even empty; the others their Dua screen.
                              onTap: category == LibraryCategory.mine
                                  ? () => context.push(AppRoutes.myDuas)
                                  : category.of(catalog, saved).isEmpty
                                  ? null
                                  : () => context.push(
                                      AppRoutes.libraryCategory(category.name),
                                    ),
                            ),
                          ),
                        ),
                    ])
                  : _results(context, catalog.search(query)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, List<Dua> found) {
    if (found.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.only(top: 24.h),
          child: Text(
            context.tr(LocaleKeys.library_no_results),
            textAlign: TextAlign.center,
            style: context.textStyles.subtitle,
          ),
        ),
      ];
    }
    return [
      for (final dua in found)
        _Spaced(
          DuaSearchResult(
            dua: dua,
            onTap: () => context.push(AppRoutes.libraryDua(dua.id)),
          ),
        ),
    ];
  }
}

class _Spaced extends StatelessWidget {
  const _Spaced(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: child,
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.focusNode});

  final TextEditingController controller;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13.r),
      borderSide: BorderSide(color: context.colors.line),
    );
    return SizedBox(
      height: 44.h,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        style: context.textStyles.searchInput,
        cursorColor: context.colors.greenInk,
        decoration: InputDecoration(
          hintText: context.tr(LocaleKeys.library_search_hint),
          hintStyle: context.textStyles.searchInput.copyWith(
            fontSize: 12.sp,
            color: context.colors.faint,
          ),
          prefixIcon: Icon(
            LucideIcons.search300,
            size: 18.r,
            color: context.colors.faint,
          ),
          filled: true,
          fillColor: context.colors.paperSoft,
          contentPadding: EdgeInsets.zero,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: context.colors.greenMid),
          ),
        ),
      ),
    );
  }
}
