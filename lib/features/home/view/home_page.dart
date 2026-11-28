import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/voice_search.dart';
import '../../../core/widgets/listing_card.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/home_view_model.dart';
import 'home_header.dart';
import 'home_sheets.dart';
import 'listing_actions.dart';

/// 2.01 · Ana Sayfa. Kategori çipi yok; kategori yalnız Filtrele'den (2.08).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final items = vm.visible;
    final isIlan = vm.kind == ListingKind.ilan;

    return Column(
      children: [
        const HomeHeader(),
        Expanded(
          child: CustomScrollView(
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
                    const _SearchRow(),
                    const SizedBox(height: AppSpacing.md),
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
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isIlan
                                ? l.countListings(items.length)
                                : l.countNeeds(items.length),
                            style: AppTypography.bodySmall.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          key: const Key('sort-button'),
                          onPressed: () => showSortSheet(context),
                          icon: Icon(
                            LucideIcons.arrowUpDown,
                            size: AppSizes.iconRow,
                            color: c.textPrimary,
                          ),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                sortLabel(l, vm.sort),
                                style: AppTypography.label.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronDown,
                                size: AppSizes.iconRow,
                                color: c.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                    AppSpacing.xxl,
                  ),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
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
      ],
    );
  }
}

/// Arama alanı + mikrofon + filtre. Sesli aramada anlaşılan metin alana
/// yazılır ve liste ona göre süzülür.
class _SearchRow extends StatefulWidget {
  const _SearchRow();

  @override
  State<_SearchRow> createState() => _SearchRowState();
}

class _SearchRowState extends State<_SearchRow> {
  late final TextEditingController _controller;
  final VoiceSearch _voice = SpeechVoiceSearch();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<HomeViewModel>().query,
    );
  }

  Future<void> _voiceSearch() async {
    final vm = context.read<HomeViewModel>();
    final text = await showVoiceSheet(context, _voice);
    if (text == null || !mounted) return;
    _controller.text = text;
    vm.setQuery(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            fieldKey: const Key('search-field'),
            controller: _controller,
            hint: l.searchHint,
            prefixIcon: LucideIcons.search,
            onChanged: vm.setQuery,
            suffix: AppIconButton(
              key: const Key('voice-search'),
              icon: LucideIcons.mic,
              tooltip: l.voiceSearch,
              size: AppSizes.iconRow + 2,
              onPressed: _voiceSearch,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _FilterButton(
          tooltip: l.filters,
          count: vm.activeFilterCount,
          onTap: () => showFilterSheet(context),
        ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.tooltip,
    required this.count,
    required this.onTap,
  });
  final String tooltip;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.fieldR,
          side: BorderSide(color: c.fieldBorder),
        ),
        child: InkWell(
          borderRadius: AppRadius.fieldR,
          onTap: onTap,
          child: SizedBox(
            key: const Key('filter-button'),
            width: AppSizes.fieldHeight,
            height: AppSizes.fieldHeight,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(
                  LucideIcons.slidersHorizontal,
                  size: AppSizes.iconAppBar,
                  color: c.textPrimary,
                ),
                if (count > 0)
                  Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: Container(
                      width: AppSizes.badge,
                      height: AppSizes.badge,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        count.toString(),
                        style: AppTypography.captionStrong.copyWith(
                          color: c.onPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
