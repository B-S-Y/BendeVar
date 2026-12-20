import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/back_to_top.dart';
import '../../../core/widgets/listing_card.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/home_view_model.dart';
import 'home_header.dart';
import 'listing_actions.dart';

/// 2.01 · Ana Sayfa. Kategori çipi yok; kategori ve sıralama yalnız
/// Filtrele'den (2.08). Arama ve filtre üst çubukta ikon (bkz. [HomeHeader]).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final items = vm.visible;
    final isIlan = vm.kind == ListingKind.ilan;

    return Column(
      children: [
        const HomeHeader(searchable: true),
        Expanded(
          child: BackToTop(
            controller: _scroll,
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.lg,
                    AppSpacing.screen,
                    0,
                  ),
                  sliver: SliverList.list(
                    children: [
                      AppSegmented<ListingKind>(
                        value: vm.kind,
                        onChanged: vm.setKind,
                        items: [
                          SegmentItem(
                            value: ListingKind.ilan,
                            label: l.tabListings(vm.countOf(ListingKind.ilan)),
                          ),
                          SegmentItem(
                            value: ListingKind.ihtiyac,
                            label: l.tabNeeds(vm.countOf(ListingKind.ihtiyac)),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        isIlan
                            ? l.countListings(items.length)
                            : l.countNeeds(items.length),
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ),
                ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(text: l.emptyResults),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      0,
                      AppSpacing.screen,
                      BackToTop.bottomInset,
                    ),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) {
                        final item = items[i];
                        return ListingCard(
                          key: ValueKey(item.id),
                          listing: item,
                          onTap: () => context.push('/listing/${item.id}'),
                          onFavorite: () => vm.toggleFavorite(item.id),
                          onRespond: item.kind == ListingKind.ihtiyac
                              ? () => respondToListing(context, item)
                              : null,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.search, size: AppSizes.avatar, color: c.silver),
          const SizedBox(height: AppSpacing.md),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
