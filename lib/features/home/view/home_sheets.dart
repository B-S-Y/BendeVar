import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_radio.dart';
import '../../../core/widgets/community_icon_tile.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../auth/viewmodel/community_view_model.dart';
import '../viewmodel/home_view_model.dart';

/// Sıralama seçeneğinin etiketi (düğmede ve 2.12 sayfasında).
String sortLabel(AppLocalizations l, ListingSort s) => switch (s) {
  ListingSort.newest => l.sortNewest,
  ListingSort.dateSoon => l.sortDateSoon,
  ListingSort.freeFirst => l.sortFreeFirst,
  ListingSort.mostFavorited => l.sortMostFavorited,
};

Future<void> _showSheet(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(child: builder(ctx)),
      ),
    ),
  );
}

/// Alt sayfa başlığı: tutamaç + başlık + kapat.
class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        const SheetHandle(),
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.title2.copyWith(color: c.textPrimary),
              ),
            ),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: l.close,
              color: c.textPrimary,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------- 2.12 · Sırala ----------

Future<void> showSortSheet(BuildContext context) {
  final vm = context.read<HomeViewModel>();
  return _showSheet(context, (ctx) {
    final c = ctx.colors;
    final l = AppLocalizations.of(ctx);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(title: l.sortTitle),
        const SizedBox(height: AppSpacing.sm),
        for (final s in ListingSort.values)
          Semantics(
            selected: vm.sort == s,
            button: true,
            child: InkWell(
              key: Key('sort-${s.name}'),
              borderRadius: AppRadius.buttonSmallR,
              onTap: () {
                vm.setSort(s);
                Navigator.pop(ctx);
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.tapTarget,
                ),
                child: Row(
                  children: [
                    AppRadioDot(selected: vm.sort == s),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        sortLabel(l, s),
                        style:
                            (vm.sort == s
                                    ? AppTypography.bodyStrong
                                    : AppTypography.body)
                                .copyWith(color: c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  });
}

// ---------- 2.08 · Filtrele (yalnız kategori + ürün durumu) ----------

Future<void> showFilterSheet(BuildContext context) {
  final vm = context.read<HomeViewModel>();
  ListingCategory? category = vm.category;
  ListingCondition? condition = vm.condition;
  return _showSheet(
    context,
    (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final l = AppLocalizations.of(ctx);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetTitle(title: l.filterTitle),
            const SizedBox(height: AppSpacing.md),
            SectionLabel(l.rowCategory),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cat in ListingCategory.values)
                  CategoryChip(
                    label: Labels.category(l, cat),
                    selected: category == cat,
                    onTap: () => setState(
                      () => category = category == cat ? null : cat,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionLabel(l.rowCondition),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cond in ListingCondition.values)
                  CategoryChip(
                    label: Labels.condition(l, cond),
                    selected: condition == cond,
                    onTap: () => setState(
                      () => condition = condition == cond ? null : cond,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l.filterClear,
                    onPressed: () => setState(() {
                      category = null;
                      condition = null;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: PrimaryButton(
                    key: const Key('filter-apply'),
                    label: l.filterShowResults(
                      vm.previewCount(category, condition),
                    ),
                    onPressed: () {
                      vm.setFilters(category: category, condition: condition);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

// ---------- 2.04 · Topluluk seç ----------

Future<void> showCommunitySheet(BuildContext context) {
  final user = context.read<AuthViewModel>().user;
  final communities = context.read<CommunityViewModel>();
  if (user != null && !communities.loaded) communities.load(user);
  return _showSheet(context, (ctx) => const _CommunityList());
}

class _CommunityList extends StatelessWidget {
  const _CommunityList();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final mine = context.watch<CommunityViewModel>().mine;
    final school = context.read<AuthViewModel>().user?.community.name ?? '';

    Widget row({
      required String iconKey,
      required String name,
      String? info,
      required bool selected,
      required VoidCallback onTap,
    }) => Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.infoBg : c.card,
        borderRadius: AppRadius.cardR,
        child: InkWell(
          borderRadius: AppRadius.cardR,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                CommunityIconTile(iconKey: iconKey),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTypography.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (info != null)
                        Text(
                          info,
                          style: AppTypography.bodySmall.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    LucideIcons.check,
                    size: AppSizes.iconAppBar,
                    color: c.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    void choose(CommunityInfo? info) {
      if (info == null || info.isSchool) {
        vm.selectCommunity();
      } else {
        vm.selectCommunity(id: info.id, name: info.name);
      }
      Navigator.pop(context);
    }

    final rows = <Widget>[
      if (mine.isEmpty)
        row(
          iconKey: kDefaultCommunityIcon,
          name: school,
          selected: vm.communityId == null,
          onTap: () => choose(null),
        )
      else
        for (final info in mine)
          row(
            iconKey: info.iconKey,
            name: info.name,
            info: l.communityMembers(info.memberCount),
            selected: info.isSchool
                ? vm.communityId == null
                : vm.communityId == info.id,
            onTap: () => choose(info),
          ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(title: l.communitySelectTitle),
        Text(
          l.communitySelectBody,
          style: AppTypography.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final r in rows) ...[r, const SizedBox(height: AppSpacing.xs)],
      ],
    );
  }
}
