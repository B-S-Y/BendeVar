import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/profile_view_models.dart';
import 'profile_widgets.dart';

/// 5.15 · İhtiyaçlarım ve karşılıklar
class NeedsPage extends StatelessWidget {
  const NeedsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<NeedsViewModel>();
    final needs = vm.visible;
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.needsTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Row(
              children: [
                ProfileFilterChip(
                  label: l.needsOpen,
                  selected: vm.filter == NeedFilter.open,
                  onTap: () => vm.setFilter(NeedFilter.open),
                ),
                const SizedBox(width: AppSpacing.sm),
                ProfileFilterChip(
                  label: l.needsClosed,
                  selected: vm.filter == NeedFilter.closed,
                  onTap: () => vm.setFilter(NeedFilter.closed),
                ),
              ],
            ),
          ),
          Expanded(
            child: vm.loading
                ? const ProfileLoading()
                : needs.isEmpty
                ? Center(
                    child: Text(
                      l.needsEmpty,
                      style: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      0,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    children: [
                      for (var i = 0; i < needs.length; i++) ...[
                        if (i > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.lg,
                            ),
                            child: Divider(height: 1, color: c.cardBorder),
                          ),
                        _NeedSection(need: needs[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _NeedSection extends StatelessWidget {
  const _NeedSection({required this.need});
  final MyNeed need;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.read<NeedsViewModel>();
    final expanded = vm.isExpanded(need.id);
    final shown = expanded
        ? need.responses
        : need.responses.take(NeedsViewModel.collapsedCount).toList();
    final hidden = need.responses.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                need.title,
                style: AppTypography.bodyStrong.copyWith(color: c.textPrimary),
              ),
            ),
            if (!need.closed)
              // 3.15a · Düzenle (Kişi 3'ün formu): ihtiyaç Ana Sayfa'daki
              // kaydın kendisi (Firebase'de MyNeed.id = ilan kimliği).
              TextButton.icon(
                key: Key('needs-edit-${need.id}'),
                onPressed: () => context.push('/listing/${need.id}/edit'),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  minimumSize: const Size(
                    AppSizes.tapTarget,
                    AppSizes.tapTarget,
                  ),
                ),
                icon: const Icon(LucideIcons.pencil, size: AppSizes.iconRow),
                label: Text(l.edit, style: AppTypography.label),
              ),
          ],
        ),
        Row(
          children: [
            Icon(
              LucideIcons.clock,
              size: AppSizes.iconField,
              color: c.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Text(
              '${l.dealDays(need.days)} · '
              '${l.needsResponseCount(need.responses.length)}',
              style: AppTypography.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (need.responses.isEmpty)
          ProfileCard(
            child: Row(
              children: [
                Icon(
                  LucideIcons.inbox,
                  size: AppSizes.iconAppBar,
                  color: c.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l.needsNoResponses,
                  style: AppTypography.bodySmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else ...[
          for (final r in shown) ...[
            _ResponseCard(need: need, response: r),
            const SizedBox(height: AppSpacing.md),
          ],
          if (hidden > 0)
            Center(
              child: TextButton(
                key: Key('needs-more-${need.id}'),
                onPressed: () => vm.expand(need.id),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  minimumSize: const Size(
                    AppSizes.tapTarget,
                    AppSizes.tapTarget,
                  ),
                ),
                child: Text(
                  '+$hidden',
                  style: AppTypography.label.copyWith(color: c.accent),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({required this.need, required this.response});
  final MyNeed need;
  final NeedResponse response;

  Future<void> _accept(BuildContext context) async {
    final vm = context.read<NeedsViewModel>();
    final router = GoRouter.of(context);
    final dealId = await vm.accept(need.id, response.id);
    router.push('/profile/agreed/$dealId');
  }

  /// Karşılığın geldiği sohbet; yoksa kişiyle yeni sohbet.
  Future<void> _chat(BuildContext context) => openPeerChat(
    context,
    peerName: response.peerName,
    peerId: response.peerId,
    title: need.title,
    chatId: response.chatId,
    listingId: need.id,
    kind: ListingKind.ihtiyac,
  );

  Future<void> _reject(BuildContext context) async {
    final vm = context.read<NeedsViewModel>();
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await vm.reject(need.id, response.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.needsRejected)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final r = response;
    final fresh = r.status == ResponseStatus.fresh;
    return ProfileCard(
      key: Key('response-${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => openPeerProfile(context, r.peerName),
            child: Row(
              children: [
                PeerAvatar(name: r.peerFullName),
                const SizedBox(width: AppSpacing.compactGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.peerName,
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        ratingText(r.peerRating, locale),
                        style: AppTypography.caption.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                fresh
                    ? StatusPill(label: l.needsNew, fg: c.infoFg, bg: c.infoBg)
                    : StatusPill(
                        label: l.needsNegotiating,
                        fg: c.warningFg,
                        bg: c.warningBg,
                      ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ProfileInfoChip(
                label: r.isFree
                    ? l.priceFree
                    : l.dealPriceDaily(Formatters.money(r.price!, locale)),
              ),
              ProfileInfoChip(label: l.dealDays(r.days)),
              if (r.place != null) ProfileInfoChip(label: r.place!),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (fresh) ...[
            if (r.note.isNotEmpty)
              Text(
                l.quoted(r.note),
                style: AppTypography.bodySmall.copyWith(color: c.textPrimary),
              ),
            const SizedBox(height: AppSpacing.sm),
            // Mesaj solda (karar değil); ret ve kabul sağda yan yana.
            Row(
              children: [
                RoundIconButton(
                  icon: LucideIcons.messageSquareText,
                  tooltip: l.needsNegotiate,
                  onTap: () => _chat(context),
                ),
                const Spacer(),
                RoundIconButton(
                  key: Key('reject-${r.id}'),
                  icon: LucideIcons.x,
                  tooltip: l.needsReject,
                  onTap: () => _reject(context),
                ),
                const SizedBox(width: AppSpacing.sm),
                PillPrimaryButton(
                  buttonKey: Key('accept-${r.id}'),
                  label: l.needsAccept,
                  icon: LucideIcons.check,
                  onTap: () => _accept(context),
                ),
              ],
            ),
          ] else
            Material(
              color: c.disabledBg,
              borderRadius: AppRadius.cardR,
              child: InkWell(
                borderRadius: AppRadius.cardR,
                onTap: () => _chat(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.messageSquareText,
                        size: AppSizes.iconRow + 2,
                        color: c.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.compactGap),
                      Expanded(
                        child: Text(
                          l.needsInChat,
                          style: AppTypography.bodySmall.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSizes.tapTarget,
                          minWidth: AppSizes.tapTarget,
                        ),
                        child: Center(
                          child: Text(
                            l.needsOpenChat,
                            style: AppTypography.label.copyWith(
                              color: c.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 5.16 · Anlaşma tamamlandı
class AgreementDonePage extends StatelessWidget {
  const AgreementDonePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    if (deal == null) return const Scaffold(body: ProfileLoading());
    return ProfileSuccessView(
      showClose: true,
      title: l.agreedTitle,
      subtitle: '${deal.title} · ${deal.peerName}',
      summary: InfoRowsCard(
        rows: [
          (LucideIcons.calendarCheck, ProfileFormat.full(deal.handoverAt, locale)),
          (LucideIcons.mapPin, deal.place),
          (LucideIcons.calendarDays, ProfileFormat.day(deal.dueAt, locale)),
          (
            LucideIcons.banknote,
            ProfileFormat.price(l, deal.price, deal.priceUnit, locale),
          ),
        ],
      ),
      actions: [
        PillPrimaryButton(
          buttonKey: const Key('agreed-detail'),
          label: l.agreedGoDetail,
          expand: true,
          onTap: () => context.pushReplacement('/deals/${deal.id}'),
        ),
        SoftButton(
          label: l.profileMessage,
          icon: LucideIcons.messageSquareText,
          expand: true,
          onTap: () => openDealChat(context, deal),
        ),
      ],
    );
  }
}

/// 5.17 · İşlem geçmişi
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.watch<HistoryViewModel>();
    final groups = vm.byMonth;
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.profileMenuHistory),
          Expanded(
            child: vm.loading
                ? const ProfileLoading()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.sm,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    children: [
                      ProfileCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            _Count(vm.borrowedCount, l.historyBorrowed),
                            _Count(vm.lentCount, l.historyLent),
                            _Count(vm.cancelledCount, l.historyCancelled),
                          ],
                        ),
                      ),
                      // Çipler sığmazsa yatay kaydırılır (büyük yazı boyutu).
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ProfileFilterChip(
                              label: l.filterAll,
                              selected: vm.filter == HistoryFilter.all,
                              onTap: () => vm.setFilter(HistoryFilter.all),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ProfileFilterChip(
                              label: l.borrowed,
                              selected: vm.filter == HistoryFilter.borrowed,
                              onTap: () => vm.setFilter(HistoryFilter.borrowed),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ProfileFilterChip(
                              label: l.lent,
                              selected: vm.filter == HistoryFilter.lent,
                              onTap: () => vm.setFilter(HistoryFilter.lent),
                            ),
                          ],
                        ),
                      ),
                      if (groups.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl,
                          ),
                          child: Center(
                            child: Text(
                              l.historyEmpty,
                              style: AppTypography.body.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      for (final g in groups) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.sm,
                            bottom: AppSpacing.sm,
                          ),
                          child: ProfileSectionTitle(
                            ProfileFormat.month(g.key, locale),
                            small: true,
                          ),
                        ),
                        ProfileCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < g.value.length; i++) ...[
                                if (i > 0)
                                  Divider(height: 1, color: c.cardBorder),
                                _HistoryRow(deal: g.value[i]),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label);
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTypography.title2.copyWith(color: c.textPrimary),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final (label, fg, bg, _) = dealStatusStyle(context, deal);
    final cancelled = deal.status == DealStatus.cancelled;
    return InkWell(
      key: Key('history-${deal.id}'),
      onTap: () => context.push('/deals/${deal.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 2,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            const ItemThumb(size: AppSizes.avatar - AppSpacing.sm),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deal.title,
                    style: AppTypography.bodySmall.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    cancelled ? l.dealCancelledBefore : deal.peerName,
                    style: AppTypography.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            StatusPill(label: label, fg: fg, bg: bg),
          ],
        ),
      ),
    );
  }
}
