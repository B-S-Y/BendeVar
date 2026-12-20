import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/back_to_top.dart';
import '../../../core/widgets/bende_var_bottom_nav.dart';
import '../../../core/widgets/listing_card.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../create_listing/view/create_sheet.dart';
import '../../messages/viewmodel/messages_view_models.dart';
import '../viewmodel/home_view_model.dart';
import 'home_header.dart';
import 'listing_actions.dart';

/// 2.19 · Favorilerim. Arama, filtre, kategori ve sıralama yok; en son
/// favorilenen en üstte. Kalbe dokununca ilan yalnız bu listeden çıkar
/// ("Geri al" bildirimiyle). Alt menüde hiçbir sekme seçili değildir.
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static const _branches = ['/home', '/messages', '/notifications', '/profile'];

  Future<void> _openCreate(BuildContext context) async {
    final kind = await showCreateSheet(context);
    if (kind == null || !context.mounted) return;
    context.push(kind == ListingKind.ilan ? '/create/ilan' : '/create/ihtiyac');
  }

  Future<void> _remove(BuildContext context, Listing item) async {
    final vm = context.read<HomeViewModel>();
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final at = await vm.removeFavorite(item.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.favoriteRemovedSnack(item.title)),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => vm.undoRemoveFavorite(item.id, at),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final kind = vm.favoritesKind;
    final items = vm.favorites(kind);
    final badge = context.watch<NotificationsViewModel>().unreadCount;

    return Scaffold(
      body: Column(
        children: [
          const HomeHeader(favorites: true),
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
                        Text(
                          l.favoritesTitle,
                          style: AppTypography.title1.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppSegmented<ListingKind>(
                          value: kind,
                          onChanged: vm.setFavoritesKind,
                          items: [
                            SegmentItem(
                              value: ListingKind.ilan,
                              label: l.tabListings(
                                vm.favoriteCountOf(ListingKind.ilan),
                              ),
                            ),
                            SegmentItem(
                              value: ListingKind.ihtiyac,
                              label: l.tabNeeds(
                                vm.favoriteCountOf(ListingKind.ihtiyac),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (items.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: Text(
                              kind == ListingKind.ilan
                                  ? l.countListings(items.length)
                                  : l.countNeeds(items.length),
                              style: AppTypography.bodySmall.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyFavorites(kind: kind),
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
                            key: ValueKey('fav-${item.id}'),
                            listing: item,
                            savedAt: item.favoritedAt,
                            onTap: () => context.push('/listing/${item.id}'),
                            onFavorite: () => _remove(context, item),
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
      ),
      bottomNavigationBar: BendeVarBottomNav(
        selectedIndex: null,
        notificationBadge: badge,
        onSelect: (i) => context.go(_branches[i]),
        onLogoTap: () => _openCreate(context),
      ),
    );
  }
}

/// Boş durum. İhtiyaçlar sekmesindeyse metin ihtiyaçlara göre ve düğme
/// Ana Sayfa'nın İhtiyaçlar sekmesini açar.
class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.kind});

  final ListingKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final isNeed = kind == ListingKind.ihtiyac;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: AppSizes.avatarLg,
            height: AppSizes.avatarLg,
            decoration: BoxDecoration(
              color: c.disabledBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.heart,
              size: AppSizes.navIcon,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            isNeed ? l.favoritesEmptyTitleNeeds : l.favoritesEmptyTitle,
            textAlign: TextAlign.center,
            style: AppTypography.title2.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isNeed ? l.favoritesEmptyBodyNeeds : l.favoritesEmptyBody,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            key: const Key('favorites-explore'),
            label: isNeed ? l.favoritesExploreNeeds : l.favoritesExplore,
            expand: false,
            onPressed: () {
              context.read<HomeViewModel>().setKind(kind);
              // Profilden de açılabildiği için geri dönmek yerine Ana Sayfa'ya geç.
              context.go('/home');
            },
          ),
        ],
      ),
    );
  }
}
