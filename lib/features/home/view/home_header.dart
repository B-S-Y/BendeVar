import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/home_view_model.dart';
import 'home_search.dart';
import 'home_sheets.dart';

/// Ana Sayfa (2.01) ve Favorilerim (2.19) ortak üst bölümü:
/// topluluk seçici + favori kalbi. Favorilerim'de kalp dolu ve geri götürür.
///
/// [searchable] (Ana Sayfa): seçicinin yanında arama (büyüteç) ve filtre
/// ikonları. Büyütece dokununca arama alanı satır boyunca açılır, seçici ve
/// diğer ikonlar gizlenir; × ya da geri tuşu eski düzene döner. Arama doluyken
/// kapanırsa büyütecin üstünde nokta kalır (liste süzülüyor).
class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    this.favorites = false,
    this.searchable = false,
  });

  final bool favorites;
  final bool searchable;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  bool _searchOpen = false;

  void _setSearch(bool open) {
    if (open == _searchOpen) return;
    setState(() => _searchOpen = open);
    if (!open) FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final school = context.watch<AuthViewModel>().user?.community.name ?? '';
    final community = vm.communityName ?? school;
    final favorites = widget.favorites;

    final heart = IconButton(
      key: const Key('favorites-heart'),
      onPressed: () {
        if (!favorites) {
          context.push('/favorites');
        } else if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      tooltip: favorites ? l.favoritesBack : l.favoritesTitle,
      constraints: const BoxConstraints(
        minWidth: AppSizes.tapTarget,
        minHeight: AppSizes.tapTarget,
      ),
      icon: FavoriteIcon(
        filled: favorites,
        color: c.onAppBar,
        size: AppSizes.iconAppBar + 4,
      ),
    );

    final Widget row;
    if (widget.searchable && _searchOpen) {
      row = HeaderSearchField(
        key: const ValueKey('search-open'),
        onClose: () => _setSearch(false),
      );
    } else {
      row = Row(
        key: const ValueKey('search-closed'),
        children: [
          Expanded(child: _CommunityPicker(name: community)),
          if (widget.searchable) ...[
            const SizedBox(width: AppSpacing.xs),
            HeaderIconButton(
              key: const Key('search-open'),
              markerKey: const Key('search-dot'),
              icon: LucideIcons.search,
              tooltip: l.searchAction,
              dot: vm.query.isNotEmpty,
              onPressed: () => _setSearch(true),
            ),
            HeaderIconButton(
              key: const Key('filter-button'),
              markerKey: const Key('filter-badge'),
              icon: LucideIcons.slidersHorizontal,
              tooltip: l.filters,
              count: headerFilterCount(vm),
              onPressed: () => showFilterSheet(context),
            ),
          ],
          heart,
        ],
      );
    }

    return PopScope(
      canPop: !_searchOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setSearch(false);
      },
      child: Container(
        color: c.appBar,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          MediaQuery.paddingOf(context).top + AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.md,
        ),
        child: SizedBox(
          height: AppSizes.tapTarget + AppSpacing.xs,
          child: AnimatedSwitcher(
            duration: AppMotion.reduce(context)
                ? Duration.zero
                : AppMotion.segment,
            child: row,
          ),
        ),
      ),
    );
  }
}

/// 2.04 seçicisi: konum ikonu, "TOPLULUK" + ad (uzunsa "…"), aşağı ok.
class _CommunityPicker extends StatelessWidget {
  const _CommunityPicker({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.communitySelectTitle,
      child: InkWell(
        key: const Key('community-picker'),
        borderRadius: AppRadius.buttonR,
        onTap: () => showCommunitySheet(context),
        child: Container(
          height: AppSizes.tapTarget + AppSpacing.xs,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: c.appBarFieldFill,
            borderRadius: AppRadius.buttonR,
            border: Border.all(color: c.appBarFieldBorder),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.mapPin,
                size: AppSizes.iconAppBar,
                color: c.onAppBar,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.communityLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: c.onAppBar.withValues(alpha: 0.7),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: c.onAppBar,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                LucideIcons.chevronDown,
                size: AppSizes.iconAppBar,
                color: c.onAppBar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
