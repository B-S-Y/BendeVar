import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/utils/listing_icons.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/my_listings_view_model.dart';
import 'photo_sheet.dart';

/// Profil → "İhtiyaçlarım ve ilanlarım": kendi ilanların ve ihtiyaçların.
/// Karta dokununca sahibin görünümü (3.14 / 3.15) açılır.
class MyListingsPage extends StatelessWidget {
  const MyListingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<MyListingsViewModel>();
    final items = vm.visible;
    final isIlan = vm.kind == ListingKind.ilan;

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: c.appBar,
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              left: AppSpacing.xs,
              right: AppSpacing.xs,
            ),
            height:
                MediaQuery.paddingOf(context).top +
                AppSizes.tapTarget +
                AppSpacing.md,
            child: Row(
              children: [
                AppIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: l.back,
                  color: c.onAppBar,
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    l.myListingsAndNeeds,
                    style: AppTypography.title1.copyWith(color: c.onAppBar),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: AppSegmentedControl<ListingKind>(
              value: vm.kind,
              onChanged: vm.setKind,
              segments: [
                AppSegment(
                  value: ListingKind.ilan,
                  label:
                      '${l.myListingsTab} · ${vm.of(ListingKind.ilan).length}',
                  key: const Key('my-tab-ilan'),
                ),
                AppSegment(
                  value: ListingKind.ihtiyac,
                  label:
                      '${l.myNeedsTab} · ${vm.of(ListingKind.ihtiyac).length}',
                  key: const Key('my-tab-ihtiyac'),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxxl),
                      child: Text(
                        isIlan ? l.emptyMyListings : l.emptyMyNeeds,
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      0,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => _OwnCard(
                      item: items[i],
                      responses: vm.responseCount(items[i].id),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OwnCard extends StatelessWidget {
  const _OwnCard({required this.item, required this.responses});

  final Listing item;
  final int responses;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isIlan = item.kind == ListingKind.ilan;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardR,
        side: BorderSide(color: c.cardBorder),
      ),
      child: InkWell(
        key: Key('own-${item.id}'),
        borderRadius: AppRadius.cardR,
        onTap: () => context.push('/listing/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isIlan &&
                  item.photos.isNotEmpty &&
                  item.photos.first.isNotEmpty)
                PhotoThumb(path: item.photos.first, size: AppSizes.thumb)
              else
                Container(
                  width: AppSizes.thumb,
                  height: AppSizes.thumb,
                  decoration: BoxDecoration(
                    color: c.disabledBg,
                    borderRadius: AppRadius.thumbR,
                  ),
                  child: Icon(
                    isIlan ? listingIcon(item) : LucideIcons.search,
                    size: AppSizes.avatar - AppSpacing.sm,
                    color: c.silver,
                  ),
                ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTypography.appBar.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      Labels.meta(l, item, locale),
                      style: AppTypography.bodySmall.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        StatusPill(
                          label: l.statusPublishedShort,
                          fg: c.successFg,
                          bg: c.successBg,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (responses > 0)
                          StatusPill(
                            label: l.responseCount(responses),
                            fg: c.infoFg,
                            bg: c.infoBg,
                          ),
                        const Spacer(),
                        Text(
                          Formatters.relative(l, item.postedAt, DateTime.now()),
                          style: AppTypography.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
