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
import '../../../core/widgets/app_radio.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_image.dart';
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
              Icon(
                LucideIcons.check,
                size: AppSizes.iconRow,
                color: c.textPrimary,
              ),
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
                onPressed: () => _moreSheet(context, vm.name),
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
                          onTap: () =>
                              openPeerChat(context, peerName: p.name, peerId: p.uid),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _Tabs(vm: vm),
                      Divider(height: 1, color: c.cardBorder),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.screen),
                        child: switch (vm.tab) {
                          PublicTab.items => _ItemsGrid(
                            profile: p,
                            listings: vm.listingItems,
                          ),
                          PublicTab.needs => _NeedsList(
                            profile: p,
                            listings: vm.listingNeeds,
                          ),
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

  /// ⋯ → Engelle: sohbetteki Engelle ile aynı onay; kişi Ayarlar →
  /// Engellenenler'e eklenir ve sohbetleri gizlenir.
  Future<void> _block(BuildContext context, String name) async {
    final l = AppLocalizations.of(context);
    final vm = context.read<PublicProfileViewModel>();
    final ok = await showConfirmSheet(
      context,
      title: l.blockTitle(name),
      messages: [l.blockBody],
      cancelLabel: l.cancel,
      confirmLabel: l.menuBlock,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await vm.block();
      router.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.blockedSnack)));
    } on StateError {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.profileBlockFailed)));
    }
  }

  Future<void> _moreSheet(BuildContext context, String name) async {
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
              key: const Key('public-report'),
              leading: const Icon(LucideIcons.flag),
              title: Text(l.profileReportUser),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/people/${Uri.encodeComponent(name)}/report');
              },
            ),
            ListTile(
              key: const Key('public-block'),
              leading: const Icon(LucideIcons.userX),
              title: Text(l.profileBlockUser),
              onTap: () {
                Navigator.pop(ctx);
                _block(context, name);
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
                          color: vm.tab == tab ? c.primary : Colors.transparent,
                          width: AppSizes.focusRing + 1,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: vm.tab == tab ? c.textPrimary : c.textSecondary,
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

/// 5.04 · Paylaşabilecekleri (2'li ızgara). Ana Sayfa'da ilanı olan kişide
/// gerçek ilanlar (dokununca ilan detayı); yoksa profil örnek verisi.
class _ItemsGrid extends StatelessWidget {
  const _ItemsGrid({required this.profile, required this.listings});
  final PublicProfile profile;
  final List<Listing> listings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final cards = listings.isNotEmpty
        ? [
            for (final x in listings)
              _ItemCard(
                key: Key('public-item-${x.id}'),
                title: x.title,
                price: Labels.price(l, x, locale),
                photo: x.coverPhoto,
                onTap: () => context.push('/listing/${x.id}'),
              ),
          ]
        : [
            for (final item in profile.items)
              _ItemCard(
                title: item.title,
                price: item.dailyPrice == null
                    ? l.priceFree.toLowerCase()
                    : l.publicDailyPrice(
                        Formatters.money(item.dailyPrice!, locale),
                      ),
              ),
          ];
    if (cards.isEmpty) return _Empty(l.publicNoItems);
    return LayoutBuilder(
      builder: (context, box) {
        final w = (box.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.lg,
          children: [for (final card in cards) SizedBox(width: w, child: card)],
        );
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.title,
    required this.price,
    this.photo,
    this.onTap,
  });

  final String title;
  final String price;
  final String? photo;

  /// null: örnek veri, ilan detayı yok (dokunulmaz).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final placeholder = Container(
      decoration: BoxDecoration(
        color: c.disabledBg,
        borderRadius: AppRadius.cardR,
      ),
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: ProfileSizes.itemAspect,
          child: PhotoImage(
            path: photo,
            radius: AppRadius.cardR,
            fallback: placeholder,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.label.copyWith(color: c.textPrimary),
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
            Expanded(
              child: Text(
                price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
    if (onTap == null) return body;
    return InkWell(borderRadius: AppRadius.cardR, onTap: onTap, child: body);
  }
}

/// 5.05 · İhtiyaçları: "Bende var" ile karşılık verilir. Ana Sayfa'da
/// ihtiyacı olan kişide gerçek ihtiyaçlar; yoksa profil örnek verisi.
class _NeedsList extends StatelessWidget {
  const _NeedsList({required this.profile, required this.listings});
  final PublicProfile profile;
  final List<Listing> listings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final cards = listings.isNotEmpty
        ? [
            for (final x in listings)
              _NeedCard(
                key: Key('public-need-${x.id}'),
                meta: [
                  if (x.urgency != null)
                    Labels.urgency(l, x.urgency!).toLowerCase(),
                  Formatters.relative(l, x.postedAt, now),
                ].join(' · '),
                listing: x,
                onDetail: () => context.push('/listing/${x.id}'),
              ),
          ]
        : [
            for (final n in profile.needs)
              _NeedCard(
                meta:
                    '${l.dealDays(n.days)} · '
                    '${Labels.urgency(l, n.urgency).toLowerCase()}',
                listing: Listing(
                  id: 'need-${profile.name}-${n.title}',
                  kind: ListingKind.ihtiyac,
                  title: n.title,
                  category: ListingCategory.other,
                  mode: ListingMode.lend,
                  ownerName: profile.name,
                  ownerId: 'u-${profile.name}',
                  postedAt: now,
                  urgency: n.urgency,
                  communityShort: profile.communityShort,
                ),
              ),
          ];
    if (cards.isEmpty) return _Empty(l.publicNoNeeds);
    return Column(
      children: [
        for (final card in cards) ...[
          card,
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({
    super.key,
    required this.meta,
    required this.listing,
    this.onDetail,
  });

  final String meta;
  final Listing listing;

  /// Gerçek ihtiyaçta kart ihtiyacın detayını açar.
  final VoidCallback? onDetail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return ProfileCard(
      onTap: onDetail,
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
              Expanded(
                child: Text(
                  meta,
                  style: AppTypography.caption.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            listing.title,
            style: AppTypography.bodyStrong.copyWith(color: c.textPrimary),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: PillPrimaryButton(
              label: l.publicHaveIt,
              onTap: () => respondToListing(context, listing),
            ),
          ),
        ],
      ),
    );
  }
}

/// 5.04 ⋯ → Şikâyet et: neden seçilir, istenirse açıklama yazılır.
class ReportUserPage extends StatefulWidget {
  const ReportUserPage({super.key});

  @override
  State<ReportUserPage> createState() => _ReportUserPageState();
}

class _ReportUserPageState extends State<ReportUserPage> {
  UserReportReason? _reason;
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(PublicProfileViewModel vm) async {
    final reason = _reason;
    if (reason == null) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    await vm.report(reason, _text.text.trim());
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.reportUserSent)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<PublicProfileViewModel>();
    final p = vm.profile;
    final options = [
      (UserReportReason.inappropriate, l.reportUserInappropriate),
      (UserReportReason.fake, l.reportUserFake),
      (UserReportReason.harassment, l.reportUserHarassment),
      (UserReportReason.other, l.issueOther),
    ];
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.reportUserTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    PeerAvatar(name: p?.fullName ?? vm.name),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        p?.fullName ?? vm.name,
                        style: AppTypography.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final (reason, label) in options)
                  Semantics(
                    selected: _reason == reason,
                    button: true,
                    child: InkWell(
                      key: Key('user-report-${reason.name}'),
                      onTap: () => setState(() => _reason = reason),
                      child: SizedBox(
                        height: AppSizes.tapTarget,
                        child: Row(
                          children: [
                            AppRadioDot(selected: _reason == reason),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                label,
                                style: AppTypography.body.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _text,
                  hint: l.reportDescriptionHint,
                  minLines: 3,
                  maxLines: 5,
                ),
              ],
            ),
          ),
          BottomActionBar(
            children: [
              PillPrimaryButton(
                buttonKey: const Key('user-report-send'),
                label: l.send,
                icon: LucideIcons.send,
                expand: true,
                onTap: _reason == null || _sending ? null : () => _send(vm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
