import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/home_view_model.dart';
import 'home_sheets.dart';

/// Ana Sayfa (2.01) ve Favorilerim (2.19) ortak üst bölümü:
/// topluluk seçici + favori kalbi. Favorilerim'de kalp dolu ve geri götürür.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.favorites = false});

  final bool favorites;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final school = context.watch<AuthViewModel>().user?.community.name ?? '';
    final community = vm.communityName ?? school;
    return Container(
      color: c.appBar,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        MediaQuery.paddingOf(context).top + AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: l.communitySelectTitle,
              child: InkWell(
                key: const Key('community-picker'),
                borderRadius: AppRadius.buttonR,
                onTap: () => showCommunitySheet(context),
                child: Container(
                  height: AppSizes.tapTarget + AppSpacing.xs,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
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
                              style: AppTypography.caption.copyWith(
                                color: c.onAppBar.withValues(alpha: 0.7),
                                height: 1.1,
                              ),
                            ),
                            Text(
                              community,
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
            ),
          ),
          IconButton(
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
          ),
        ],
      ),
    );
  }
}
