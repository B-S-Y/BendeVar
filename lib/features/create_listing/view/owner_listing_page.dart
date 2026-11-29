import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../home/view/listing_actions.dart';
import '../viewmodel/owner_listing_view_model.dart';
import 'form_widgets.dart';
import 'listing_facts.dart';

/// 3.14 · İlanım ve 3.15 · İhtiyacım (sahibin görünümü): bilgiler, yanıt
/// verenler, "Yayından kaldır" ve "Düzenle". Düzenleyip dönünce 3.14c / 3.15c
/// bandı görünür.
class OwnerListingPage extends StatefulWidget {
  const OwnerListingPage({super.key});

  @override
  State<OwnerListingPage> createState() => _OwnerListingPageState();
}

class _OwnerListingPageState extends State<OwnerListingPage> {
  bool _saved = false;

  Future<void> _edit(Listing item) async {
    final saved = await context.push<bool>('/listing/${item.id}/edit');
    if (saved == true && mounted) setState(() => _saved = true);
  }

  Future<void> _unpublish(OwnerListingViewModel vm, Listing item) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ok = await showConfirmSheet(
      context,
      title: l.unpublishTitle,
      messages: const [],
      cancelLabel: l.cancel,
      confirmLabel: l.unpublish,
      destructive: true,
    );
    if (!ok) return;
    if (await vm.unpublish()) {
      router.go('/home');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.unpublishedSnack)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<OwnerListingViewModel>();
    final item = vm.listing;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.ownerTitleListing)),
        body: Center(child: Text(l.emptyResults)),
      );
    }
    final isIlan = item.kind == ListingKind.ilan;
    final responses = vm.responses;
    final community =
        context.read<AuthViewModel>().user?.community.name ??
        item.communityShort;
    final ownerLine =
        '${item.ownerName} · $community · ${Formatters.relative(l, item.postedAt, DateTime.now())}';

    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: c.card,
              border: Border(bottom: BorderSide(color: c.divider)),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              left: AppSpacing.xs,
              right: AppSpacing.xs,
            ),
            height:
                MediaQuery.paddingOf(context).top +
                AppSizes.tapTarget +
                AppSpacing.sm,
            child: Row(
              children: [
                AppIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: l.back,
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    isIlan ? l.ownerTitleListing : l.ownerTitleNeed,
                    style: AppTypography.appBar.copyWith(color: c.textPrimary),
                  ),
                ),
                AppIconButton(
                  key: const Key('share-listing'),
                  icon: LucideIcons.share,
                  tooltip: l.share,
                  onPressed: () => shareListing(context, item),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                ListingHeader(
                  listing: item,
                  ownerLine: ownerLine,
                  trailingBadge: l.statusPublished,
                ),
                const SizedBox(height: AppSpacing.md),
                ListingFacts(listing: item),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  isIlan
                      ? l.respondersListing(responses.length)
                      : l.respondersNeed(responses.length),
                  style: AppTypography.title2.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.md),
                if (responses.isEmpty)
                  Text(
                    l.noResponders,
                    style: AppTypography.bodySmall.copyWith(
                      color: c.textSecondary,
                    ),
                  )
                else
                  for (final r in responses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ResponseCard(response: r),
                    ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.md + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              color: c.card,
              border: Border(top: BorderSide(color: c.divider)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_saved)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: FormBanner(
                      key: const Key('saved-banner'),
                      kind: BannerKind.success,
                      text: responses.isEmpty
                          ? l.editSavedPlain
                          : (isIlan
                                ? l.editSavedListing(responses.length)
                                : l.editSavedNeed(responses.length)),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: DangerButton(
                        key: const Key('unpublish'),
                        label: l.unpublish,
                        onPressed: vm.busy ? null : () => _unpublish(vm, item),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        key: const Key('owner-edit'),
                        label: l.editTitle,
                        onPressed: () => _edit(item),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({required this.response});

  final ListingResponse response;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: AppRadius.cardLargeR,
        border: Border.all(color: c.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(
            initials: initialsOf(response.name),
            tone: toneFor(response.name),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        response.name,
                        style: AppTypography.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      Formatters.relative(l, response.at, DateTime.now()),
                      style: AppTypography.caption.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  response.text,
                  style: AppTypography.bodySmall.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.sm),
                StatusPill(
                  label: l.responseStatusPending,
                  fg: c.warningFg,
                  bg: c.warningBg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
