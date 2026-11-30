import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/coming_soon_page.dart';
import '../../../core/widgets/sheets.dart';
import '../../../data/models/models.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/view/listing_actions.dart';
import '../viewmodel/profile_view_models.dart';
import 'profile_widgets.dart';

String _tagLabel(AppLocalizations l, ReviewTag t) => switch (t) {
  ReviewTag.onTime => l.tagOnTime,
  ReviewTag.careful => l.tagCareful,
  ReviewTag.goodCommunication => l.tagGoodCommunication,
  ReviewTag.clean => l.tagClean,
};

/// Ayraçlı yorum listesi.
List<Widget> _reviewList(BuildContext context, List<Review> reviews) {
  final c = context.colors;
  return [
    for (var i = 0; i < reviews.length; i++) ...[
      if (i > 0) Divider(height: 1, color: c.cardBorder),
      ReviewTile(review: reviews[i]),
    ],
  ];
}

/// 5.03 · Değerlendirmelerim
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<ReviewsViewModel>();
    final summary = vm.summary;
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.reviewsTitle),
          Expanded(
            child: vm.loading || summary == null
                ? const ProfileLoading()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.sm,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    children: [
                      RatingSummaryCard(summary: summary),
                      if (summary.tagCounts.isNotEmpty)
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: [
                            for (final e in summary.tagCounts.entries)
                              _TagCount(
                                label: _tagLabel(l, e.key),
                                count: e.value,
                                highlight: e.key == ReviewTag.onTime,
                              ),
                          ],
                        ),
                      ..._reviewList(context, vm.reviews),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TagCount extends StatelessWidget {
  const _TagCount({
    required this.label,
    required this.count,
    required this.highlight,
  });

  final String label;
  final int count;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Container(
        height: ProfileSizes.chip,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: highlight ? c.disabledBg : Colors.transparent,
          borderRadius: AppRadius.buttonSmallR,
          border: highlight
              ? null
              : Border.all(color: c.divider, width: AppSizes.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (highlight) ...[
              Icon(LucideIcons.check, size: AppSizes.iconRow, color: c.textPrimary),
              const SizedBox(width: AppSpacing.xs + 2),
            ],
            Text(
              '$label · $count',
              style: AppTypography.label.copyWith(
                color: highlight ? c.textPrimary : c.textSecondary,
                fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 5.04 · Paylaşabilecekleri / 5.05 · İhtiyaçları / 5.06 · Yorumlar
class PublicProfilePage extends StatelessWidget {
  const PublicProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.watch<PublicProfileViewModel>();
    final p = vm.profile;
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(
            actions: [
              AppIconButton(
                icon: LucideIcons.ellipsisVertical,
                tooltip: l.more,
                color: c.onAppBar,
                onPressed: () => _moreSheet(context),
              ),
            ],
          ),
          Expanded(
            child: p == null
                ? const ProfileLoading()
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                        child: PeerAvatar(
                          name: p.fullName,
                          size: ProfileSizes.avatarProfile,
                          colored: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        p.fullName,
                        textAlign: TextAlign.center,
                        style: AppTypography.title2.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        [
                          if (p.department.isNotEmpty) p.department,
                          p.communityShort,
                        ].join(' · '),
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const StarIcon(filled: true, size: AppSizes.iconRow),
                          const SizedBox(width: AppSpacing.xs + 2),
                          Text(
                            Formatters.decimal(p.rating, locale),
                            style: AppTypography.label.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '· ${l.profileTransactions(p.transactions)}',
                            style: AppTypography.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (p.bio.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screen,
                          ),
                          child: Text(
                            p.bio,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screen,
                        ),
                        child: SoftButton(
                          key: const Key('public-message'),
                          label: l.profileMessage,
                          icon: LucideIcons.messageSquareText,
                          expand: true,
                          small: true,
                          onTap: () => openPeerChat(context, p.name, ''),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _Tabs(vm: vm),
                      Divider(height: 1, color: c.cardBorder),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.screen),
                        child: switch (vm.tab) {
                          PublicTab.items => _ItemsGrid(profile: p),
                          PublicTab.needs => _NeedsList(profile: p),
                          PublicTab.reviews => Column(
                            children: [
                              RatingSummaryCard(summary: p.summary),
                              ..._reviewList(context, p.reviews),
                            ],
                          ),
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _moreSheet(BuildContext context) async {
    final l = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            ListTile(
              leading: const Icon(LucideIcons.flag),
              title: Text(l.profileReportUser),
              onTap: () {
                Navigator.pop(ctx);
                showComingSoonSnack(context);
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.userX),
              title: Text(l.profileBlockUser),
              onTap: () {
                Navigator.pop(ctx);
                showComingSoonSnack(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.vm});
  final PublicProfileViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final tabs = [
      (PublicTab.items, l.publicTabItems),
      (PublicTab.needs, l.publicTabNeeds),
      (PublicTab.reviews, l.publicTabReviews),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          for (final (tab, label) in tabs)
            Expanded(
              child: Semantics(
                selected: vm.tab == tab,
                button: true,
                child: InkWell(
                  key: Key('public-tab-${tab.name}'),
                  onTap: () => vm.setTab(tab),
                  child: Container(
                    height: AppSizes.tapTarget - AppSpacing.xs,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: vm.tab == tab
                              ? c.primary
                              : Colors.transparent,
                          width: AppSizes.focusRing + 1,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: vm.tab == tab
                            ? c.textPrimary
                            : c.textSecondary,
                        fontWeight: vm.tab == tab
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
    child: Center(
      child: Text(
        text,
        style: AppTypography.body.copyWith(color: context.colors.textSecondary),
      ),
    ),
  );
}

/// 5.04 · Paylaşabilecekleri (2'li ızgara).
class _ItemsGrid extends StatelessWidget {
  const _ItemsGrid({required this.profile});
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    if (profile.items.isEmpty) return _Empty(l.publicNoItems);
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.lg,
          children: [
            for (final item in profile.items)
              SizedBox(
                width: w,
                child: InkWell(
                  borderRadius: AppRadius.cardR,
                  onTap: () => item.listingId == null
                      ? showComingSoonSnack(context)
                      : context.push('/listing/${item.listingId}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: ProfileSizes.itemAspect,
                        child: Container(
                          decoration: BoxDecoration(
                            color: c.disabledBg,
                            borderRadius: AppRadius.cardR,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.banknote,
                            size: AppSizes.iconField,
                            color: c.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.xs + 2),
                          Text(
                            item.dailyPrice == null
                                ? l.priceFree.toLowerCase()
                                : l.publicDailyPrice(
                                    Formatters.money(item.dailyPrice!, locale),
                                  ),
                            style: AppTypography.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 5.05 · İhtiyaçları: "Bende var" ile karşılık verilir.
class _NeedsList extends StatelessWidget {
  const _NeedsList({required this.profile});
  final PublicProfile profile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    if (profile.needs.isEmpty) return _Empty(l.publicNoNeeds);
    return Column(
      children: [
        for (final n in profile.needs) ...[
          ProfileCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.clock,
                      size: AppSizes.iconField,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      '${l.dealDays(n.days)} · '
                      '${Labels.urgency(l, n.urgency).toLowerCase()}',
                      style: AppTypography.caption.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  n.title,
                  style: AppTypography.bodyStrong.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: PillPrimaryButton(
                    label: l.publicHaveIt,
                    onTap: () => respondToListing(
                      context,
                      Listing(
                        id: 'need-${profile.name}-${n.title}',
                        kind: ListingKind.ihtiyac,
                        title: n.title,
                        category: ListingCategory.other,
                        mode: ListingMode.lend,
                        ownerName: profile.name,
                        postedAt: DateTime.now(),
                        urgency: n.urgency,
                        communityShort: profile.communityShort,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
