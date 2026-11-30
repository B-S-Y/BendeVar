import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_radio.dart';
import '../../../core/utils/photo_picker.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../create_listing/view/photo_sheet.dart';
import '../viewmodel/profile_view_models.dart';
import 'profile_widgets.dart';

/// 5.10–5.13 · İşlem detayı (ödünç alan / teslim bekleniyor / ödünç veren /
/// tamamlandı).
class DealPage extends StatelessWidget {
  const DealPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;

    if (vm.loading || deal == null) {
      return Scaffold(
        body: Column(
          children: [
            ProfileTopBar(title: l.dealDetailTitle),
            Expanded(
              child: vm.loading
                  ? const ProfileLoading()
                  : Center(
                      child: Text(
                        l.dealNotFound,
                        style: AppTypography.body.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(
            title: l.dealDetailTitle,
            actions: [
              if (deal.isActive)
                AppIconButton(
                  icon: LucideIcons.messageSquareText,
                  tooltip: l.sendMessage,
                  color: c.onAppBar,
                  onPressed: () =>
                      openPeerChat(context, deal.peerName, deal.title),
                ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: _sections(context, deal),
            ),
          ),
          if (deal.isActive) _DealActions(deal: deal),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context, Deal deal) {
    final borrowed = deal.isBorrowed;
    final person = PersonRow(
      shortName: deal.peerName,
      fullName: deal.peerFullName,
      rating: deal.peerRating,
    );
    final timeline = DealTimeline(steps: _steps(context, deal));
    final parts = <Widget>[_DealHeader(deal: deal)];

    switch (deal.status) {
      case DealStatus.awaitingHandover:
        parts.addAll([_agreement(context, deal), person, timeline]);
      case DealStatus.onLoan || DealStatus.overdue when borrowed:
        parts.addAll([
          if (deal.status == DealStatus.overdue) const _OverdueBanner(),
          person,
          timeline,
          _agreement(context, deal),
        ]);
      case DealStatus.onLoan || DealStatus.overdue:
        parts.addAll([
          person,
          _agreement(context, deal),
          _ReminderCard(deal: deal),
          timeline,
        ]);
      case DealStatus.completed || DealStatus.cancelled:
        parts.addAll([
          person,
          timeline,
          if (deal.status == DealStatus.completed) _MyReviewCard(deal: deal),
          PillOutlineButton(
            label: AppLocalizations.of(context).reportTitle,
            icon: LucideIcons.circleAlert,
            onTap: () => context.push('/deals/${deal.id}/report'),
          ),
        ]);
    }
    return [
      for (var i = 0; i < parts.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.lg),
        parts[i],
      ],
    ];
  }

  Widget _agreement(BuildContext context, Deal deal) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final price = ProfileFormat.price(
      l,
      deal.price,
      deal.priceUnit,
      locale,
      payment: deal.isFree ? null : deal.payment,
    );
    if (deal.status == DealStatus.awaitingHandover) {
      return InfoRowsCard(
        rows: [
          (LucideIcons.calendarCheck, ProfileFormat.full(deal.handoverAt, locale)),
          (LucideIcons.mapPin, deal.place),
          (LucideIcons.calendarDays, ProfileFormat.day(deal.dueAt, locale)),
          (LucideIcons.banknote, price),
        ],
      );
    }
    if (deal.isBorrowed) {
      return InfoRowsCard(
        rows: [
          (LucideIcons.clock, l.dealDays(deal.durationDays)),
          (LucideIcons.banknote, price),
          (LucideIcons.mapPin, deal.place),
        ],
      );
    }
    return InfoRowsCard(
      rows: [
        (LucideIcons.calendarCheck, ProfileFormat.day(deal.handoverAt, locale)),
        (LucideIcons.calendarDays, ProfileFormat.day(deal.dueAt, locale)),
        (LucideIcons.banknote, price),
        (LucideIcons.mapPin, deal.place),
      ],
    );
  }

  List<TimelineStep> _steps(BuildContext context, Deal deal) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    String day(DateTime d) => ProfileFormat.day(d, locale);
    final borrowed = deal.isBorrowed;
    final handed = deal.status != DealStatus.awaitingHandover &&
        deal.status != DealStatus.cancelled;

    if (deal.status == DealStatus.cancelled) {
      return [
        TimelineStep(
          label: l.dealStepAgreed,
          sub: day(deal.agreedAt),
          state: TimelineState.done,
        ),
        TimelineStep(
          label: l.dealCancelled,
          sub: l.dealCancelledBefore,
          state: TimelineState.late,
        ),
      ];
    }

    final returned = deal.status == DealStatus.completed;
    final lateDays = deal.returnedLateDays;
    final returnSub = returned
        ? (lateDays > 0
              ? '${day(deal.returnedAt!)} · ${l.dealReturnedLate(lateDays)}'
              : day(deal.returnedAt!))
        : day(deal.dueAt);

    return [
      TimelineStep(
        label: l.dealStepAgreed,
        sub: day(deal.agreedAt),
        state: TimelineState.done,
      ),
      TimelineStep(
        label: !handed
            ? l.dealStepHandover
            : (borrowed ? l.dealStepReceived : l.dealStepGiven),
        sub: day(deal.handoverAt),
        state: handed ? TimelineState.done : TimelineState.pending,
      ),
      TimelineStep(
        label: returned ? l.statusReturned : l.dealStepReturn,
        sub: returnSub,
        state: returned
            ? TimelineState.done
            : deal.status == DealStatus.overdue
            ? TimelineState.late
            : TimelineState.pending,
      ),
      if (borrowed && handed && !returned)
        TimelineStep(
          label: l.dealCompleted,
          sub: '—',
          state: TimelineState.pending,
        ),
    ];
  }
}

class _DealHeader extends StatelessWidget {
  const _DealHeader({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final (label, fg, bg, icon) = dealStatusStyle(context, deal, long: true);
    final awaiting = deal.status == DealStatus.awaitingHandover;
    final role = deal.isBorrowed
        ? (awaiting
              ? l.dealRoleBorrowing(deal.peerName)
              : l.dealRoleBorrowed(deal.peerName))
        : (awaiting
              ? l.dealRoleLending(deal.peerName)
              : l.dealRoleLent(deal.peerName));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ItemThumb(size: ProfileSizes.thumbLarge),
        const SizedBox(width: AppSpacing.md + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                deal.title,
                style: AppTypography.title2.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                role,
                style: AppTypography.bodySmall.copyWith(
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              StatusPill(label: label, fg: fg, bg: bg, icon: icon),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(color: c.errorBg, borderRadius: AppRadius.cardR),
      child: Row(
        children: [
          Icon(
            LucideIcons.triangleAlert,
            size: AppSizes.iconRow + 2,
            color: c.errorFg,
          ),
          const SizedBox(width: AppSpacing.compactGap),
          Expanded(
            child: Text(
              l.dealOverdueBanner,
              style: AppTypography.bodySmall.copyWith(color: c.errorFg),
            ),
          ),
        ],
      ),
    );
  }
}

/// 5.12 · İade hatırlatması.
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.read<DealViewModel>();
    return ProfileCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(LucideIcons.bell, size: AppSizes.iconAppBar, color: c.textPrimary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              deal.reminderOn ? l.dealReminderOn : l.dealReminderOff,
              style: AppTypography.bodySmall.copyWith(color: c.textPrimary),
            ),
          ),
          SoftButton(
            key: const Key('deal-remind'),
            label: l.dealRemind,
            icon: LucideIcons.send,
            small: true,
            onTap: () async {
              await vm.sendReminder();
              if (context.mounted) showProfileSnack(context, l.dealReminderSent);
            },
          ),
        ],
      ),
    );
  }
}

/// 5.13 · Verdiğim değerlendirme ya da "Değerlendir".
class _MyReviewCard extends StatelessWidget {
  const _MyReviewCard({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final review = deal.myReview;
    if (review == null) {
      return PillPrimaryButton(
        buttonKey: const Key('deal-rate'),
        label: l.rateAction,
        icon: LucideIcons.star,
        expand: true,
        onTap: () => context.push('/deals/${deal.id}/rate'),
      );
    }
    return ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRow(stars: review.stars, size: ProfileSizes.starLarge),
              const Spacer(),
              AppIconButton(
                icon: LucideIcons.pencil,
                tooltip: l.rateEdit,
                onPressed: () => context.push('/deals/${deal.id}/rate'),
              ),
            ],
          ),
          if (review.text.isNotEmpty)
            Text(
              l.quoted(review.text),
              style: AppTypography.bodySmall.copyWith(color: c.textPrimary),
            ),
        ],
      ),
    );
  }
}

/// Alt çubuk: Sorun bildir + duruma göre ana eylem.
class _DealActions extends StatelessWidget {
  const _DealActions({required this.deal});
  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final awaiting = deal.status == DealStatus.awaitingHandover;
    final (label, route) = deal.isBorrowed
        ? (awaiting
              ? (l.actionScanQr, 'scan')
              : (l.actionReturn, 'code'))
        : (awaiting
              ? (l.dealHandover, 'code')
              : (l.dealTakeBack, 'scan'));
    return BottomActionBar(
      children: [
        PillOutlineButton(
          label: l.reportTitle,
          icon: LucideIcons.circleAlert,
          onTap: () => context.push('/deals/${deal.id}/report'),
        ),
        PillPrimaryButton(
          buttonKey: const Key('deal-primary'),
          label: label,
          icon: LucideIcons.qrCode,
          expand: true,
          onTap: () => context.push('/deals/${deal.id}/$route'),
        ),
      ],
    );
  }
}

/// 5.14 · Sorun bildir.
class ReportIssuePage extends StatefulWidget {
  const ReportIssuePage({super.key});

  @override
  State<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends State<ReportIssuePage> {
  IssueKind? _kind;
  final _text = TextEditingController();
  final List<String> _photos = [];
  bool _sending = false;

  /// Fotoğraf ekle: kamera ya da galeri (Kişi 3'ün 3.04 sayfası).
  Future<void> _addPhoto() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final source = await showPhotoSheet(context);
    if (source == null) return;
    try {
      final path = await PhotoPicker.current.pick(source);
      if (path != null && mounted) setState(() => _photos.add(path));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.photoFailed)));
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(DealViewModel vm) async {
    final kind = _kind;
    if (kind == null) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    await vm.report(kind, _text.text.trim(), photos: List.of(_photos));
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.reportSent)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    final options = [
      (IssueKind.damaged, l.issueDamaged),
      (IssueKind.late, l.issueLate),
      (IssueKind.noShow, l.issueNoShow),
      (IssueKind.other, l.issueOther),
    ];
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.reportTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              children: [
                if (deal != null)
                  Row(
                    children: [
                      const ItemThumb(size: ProfileSizes.thumbSmall),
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
                              deal.peerName,
                              style: AppTypography.caption.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.sm),
                for (final (kind, label) in options)
                  Semantics(
                    selected: _kind == kind,
                    button: true,
                    child: InkWell(
                      key: Key('issue-${kind.name}'),
                      onTap: () => setState(() => _kind = kind),
                      child: SizedBox(
                        height: AppSizes.tapTarget,
                        child: Row(
                          children: [
                            AppRadioDot(selected: _kind == kind),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              label,
                              style: AppTypography.body.copyWith(
                                color: c.textPrimary,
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
                const SizedBox(height: AppSpacing.md),
                if (_photos.isNotEmpty) ...[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var i = 0; i < _photos.length; i++)
                        _ReportPhoto(
                          path: _photos[i],
                          onRemove: () => setState(() => _photos.removeAt(i)),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_photos.length < ProfileSizes.reportPhotosMax)
                  InkWell(
                    key: const Key('report-add-photo'),
                    onTap: _addPhoto,
                    child: SizedBox(
                      height: AppSizes.avatar + AppSpacing.sm,
                      width: double.infinity,
                      child: DashedBox(
                        child: Icon(
                          LucideIcons.imagePlus,
                          size: AppSizes.iconAppBar + 2,
                          color: c.textSecondary,
                          semanticLabel: l.reportAddPhoto,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          BottomActionBar(
            children: [
              PillPrimaryButton(
                buttonKey: const Key('report-send'),
                label: l.send,
                icon: LucideIcons.send,
                expand: true,
                onTap: _kind == null || _sending ? null : () => _send(vm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sorun bildir'e eklenen fotoğraf (sağ üstte kaldır düğmesi).
class _ReportPhoto extends StatelessWidget {
  const _ReportPhoto({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: ProfileSizes.reportPhoto,
      height: ProfileSizes.reportPhoto,
      child: Stack(
        children: [
          PhotoImage(
            path: path,
            width: ProfileSizes.reportPhoto,
            height: ProfileSizes.reportPhoto,
            radius: AppRadius.cardR,
            fallback: const ItemThumb(size: ProfileSizes.reportPhoto),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: l.reportRemovePhoto,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: AppSizes.iconAppBar + AppSpacing.xs,
                  height: AppSizes.iconAppBar + AppSpacing.xs,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    LucideIcons.x,
                    size: AppSizes.iconRow,
                    color: c.onPrimary,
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
