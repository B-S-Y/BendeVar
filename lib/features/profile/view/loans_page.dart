import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/profile_view_models.dart';
import 'early_return_sheet.dart';
import 'profile_widgets.dart';

/// 5.07 · Ödünçlerim · Aldıklarım / 5.08 · Verdiklerim
class LoansPage extends StatelessWidget {
  const LoansPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<LoansViewModel>();
    final items = vm.visible;

    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(
            title: l.loansTitle,
            actions: [
              if (vm.direction == LoanDirection.borrowed)
                AppIconButton(
                  icon: LucideIcons.qrCode,
                  tooltip: l.actionScanQr,
                  color: c.onAppBar,
                  onPressed: () => _scanFirst(context, vm),
                ),
            ],
          ),
          Row(
            children: [
              _Tab(
                label: l.borrowed,
                selected: vm.direction == LoanDirection.borrowed,
                onTap: () => vm.setDirection(LoanDirection.borrowed),
              ),
              _Tab(
                label: l.lent,
                selected: vm.direction == LoanDirection.lent,
                onTap: () => vm.setDirection(LoanDirection.lent),
              ),
            ],
          ),
          Divider(height: 1, color: c.cardBorder),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            // Çipler sığmazsa yatay kaydırılır (büyük yazı boyutu).
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ProfileFilterChip(
                    label: l.filterAll,
                    selected: vm.filter == LoanFilter.all,
                    onTap: () => vm.setFilter(LoanFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ProfileFilterChip(
                    label: l.filterActive,
                    selected: vm.filter == LoanFilter.active,
                    onTap: () => vm.setFilter(LoanFilter.active),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ProfileFilterChip(
                    label: l.filterPast,
                    selected: vm.filter == LoanFilter.past,
                    onTap: () => vm.setFilter(LoanFilter.past),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: vm.loading
                ? const ProfileLoading()
                : items.isEmpty
                ? Center(
                    child: Text(
                      l.loansEmpty,
                      style: AppTypography.body.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.sm,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) => _LoanCard(deal: items[i]),
                  ),
          ),
        ],
      ),
    );
  }

  /// Üst çubuktaki QR: teslim bekleyen ilk eşyanın okutma ekranı.
  void _scanFirst(BuildContext context, LoansViewModel vm) {
    for (final d in vm.visible) {
      if (d.status == DealStatus.awaitingHandover) {
        context.push('/deals/${d.id}/scan');
        return;
      }
    }
    showProfileSnack(context, AppLocalizations.of(context).loansNothingToScan);
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: AppSizes.tapTarget,
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? c.primary : Colors.transparent,
                  width: AppSizes.focusRing + 1,
                ),
              ),
            ),
            child: Text(
              label,
              style: AppTypography.bodyStrong.copyWith(
                color: selected ? c.textPrimary : c.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.read<LoansViewModel>();
    final now = DateTime.now();
    final (statusLabel, fg, bg, _) = dealStatusStyle(context, deal);

    final dateText = switch (deal.status) {
      DealStatus.awaitingHandover => ProfileFormat.weekdayTime(
        deal.handoverAt,
        locale,
      ),
      DealStatus.onLoan when deal.isDueToday(now) => Formatters.time(
        deal.dueAt,
        locale,
      ),
      DealStatus.completed => ProfileFormat.day(
        deal.returnedAt ?? deal.dueAt,
        locale,
      ),
      _ => ProfileFormat.day(deal.dueAt, locale),
    };

    final borrowed = deal.isBorrowed;
    final request = deal.earlyReturn;
    Widget? action;
    switch (deal.status) {
      case DealStatus.overdue when borrowed:
        action = PillPrimaryButton(
          label: l.actionReturn,
          icon: LucideIcons.qrCode,
          onTap: () => context.push('/deals/${deal.id}/code'),
        );
      case DealStatus.onLoan when borrowed:
        action = request != null
            ? null
            : SoftButton(
                label: l.actionEarlyReturn,
                icon: LucideIcons.undo2,
                small: true,
                onTap: () => showEarlyReturnSheet(
                  context,
                  deal: deal,
                  points: vm.pointOptions,
                  onSend: (r) => vm.requestEarlyReturn(deal.id, r),
                ),
              );
      case DealStatus.awaitingHandover when borrowed:
        action = PillPrimaryButton(
          label: l.actionScanQr,
          icon: LucideIcons.qrCode,
          onTap: () => context.push('/deals/${deal.id}/scan'),
        );
      case DealStatus.awaitingHandover:
        action = PillPrimaryButton(
          label: l.dealHandover,
          icon: LucideIcons.qrCode,
          onTap: () => context.push('/deals/${deal.id}/code'),
        );
      case DealStatus.onLoan || DealStatus.overdue:
        action = request != null
            ? null
            : PillPrimaryButton(
                label: l.dealTakeBack,
                icon: LucideIcons.qrCode,
                onTap: () => context.push('/deals/${deal.id}/scan'),
              );
      case DealStatus.completed || DealStatus.cancelled:
        action = null;
    }

    return ProfileCard(
      key: Key('loan-${deal.id}'),
      borderColor: deal.status == DealStatus.overdue ? c.errorFg : null,
      onTap: () => context.push('/deals/${deal.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ItemThumb(),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deal.title,
                      style: AppTypography.bodyStrong.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      deal.peerName,
                      style: AppTypography.bodySmall.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              StatusPill(label: statusLabel, fg: fg, bg: bg),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                LucideIcons.calendarCheck,
                size: AppSizes.iconField,
                color: c.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  dateText,
                  style: AppTypography.bodySmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (request != null && deal.isActive) ...[
            const SizedBox(height: AppSpacing.md),
            _EarlyReturnBox(request: request, mine: borrowed),
          ],
          if (deal.isActive) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                RoundIconButton(
                  icon: LucideIcons.messageSquareText,
                  tooltip: l.sendMessage,
                  onTap: () => openPeerChat(context, deal.peerName, deal.title),
                ),
                if (request != null && !borrowed) ...[
                  const SizedBox(width: AppSpacing.sm),
                  RoundIconButton(
                    key: Key('early-reject-${deal.id}'),
                    icon: LucideIcons.x,
                    tooltip: l.earlyReturnReject,
                    onTap: () async {
                      await vm.answerEarlyReturn(deal.id, accept: false);
                      if (context.mounted) {
                        showProfileSnack(context, l.earlyReturnRejected);
                      }
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  RoundIconButton(
                    key: Key('early-accept-${deal.id}'),
                    icon: LucideIcons.check,
                    tooltip: l.earlyReturnAccept,
                    filled: true,
                    onTap: () async {
                      await vm.answerEarlyReturn(deal.id, accept: true);
                      if (context.mounted) {
                        showProfileSnack(context, l.earlyReturnAccepted);
                      }
                    },
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  action,
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Erken iade isteği kutusu (5.08; ödünç alanda "gönderildi" notu).
class _EarlyReturnBox extends StatelessWidget {
  const _EarlyReturnBox({required this.request, required this.mine});
  final EarlyReturnRequest request;

  /// true: isteği ben gönderdim (Aldıklarım).
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final when = ProfileFormat.relativeSlot(
      l,
      request.at,
      DateTime.now(),
      locale,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.compactGap,
      ),
      decoration: BoxDecoration(
        color: c.infoBg,
        borderRadius: AppRadius.cardR,
      ),
      child: Row(
        children: [
          Icon(LucideIcons.undo2, size: AppSizes.iconRow + 2, color: c.infoFg),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mine ? l.earlyReturnSent : l.earlyReturnRequest,
                  style: AppTypography.label.copyWith(color: c.infoFg),
                ),
                Text(
                  '$when · ${request.place}',
                  style: AppTypography.caption.copyWith(color: c.infoFg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
