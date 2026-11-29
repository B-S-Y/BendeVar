import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/listing_card.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../viewmodel/create_listing_view_model.dart';
import 'form_widgets.dart';
import 'listing_facts.dart';

/// 3.06 · İlan: önizleme ve 3.12 · İhtiyaç: önizleme. Ana Sayfa kartı ve detay
/// görünümü; "Düzenle" forma döner, "Yayınla" yayınlar. Ağ hatasında
/// 3.06a / 3.12a: hata bandı ve "Tekrar dene".
class ListingPreviewPage extends StatelessWidget {
  const ListingPreviewPage({super.key, required this.onPublished});

  final ValueChanged<Listing> onPublished;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<CreateListingViewModel>();
    final auth = context.watch<AuthViewModel>();
    final listing = vm.build();
    final community = auth.user?.community.name ?? listing.communityShort;
    final ownerLine =
        '${listing.ownerName} · $community · ${Formatters.relative(l, listing.postedAt, DateTime.now())}';

    Future<void> publish() async {
      final created = await vm.publish();
      if (created != null && context.mounted) onPublished(created);
    }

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
            ),
            height:
                MediaQuery.paddingOf(context).top +
                AppSizes.tapTarget +
                AppSpacing.sm,
            child: Row(
              children: [
                AppIconButton(
                  key: const Key('preview-back'),
                  icon: LucideIcons.arrowLeft,
                  tooltip: l.back,
                  onPressed: vm.backToForm,
                ),
                Text(
                  l.previewTitle,
                  style: AppTypography.appBar.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                SectionLabel(l.previewHomeLabel),
                const SizedBox(height: AppSpacing.sm),
                // Önizleme: kart tıklanmaz.
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: ListingCard(
                      key: const Key('preview-card'),
                      listing: listing,
                      onTap: () {},
                      onFavorite: () {},
                      onRespond: listing.kind == ListingKind.ihtiyac
                          ? () {}
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SectionLabel(l.previewDetailLabel),
                const SizedBox(height: AppSpacing.sm),
                ListingHeader(listing: listing, ownerLine: ownerLine),
                const SizedBox(height: AppSpacing.md),
                ListingFacts(listing: listing),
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
                if (vm.publishFailed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: FormBanner(
                      key: const Key('publish-error'),
                      kind: BannerKind.error,
                      text: l.publishFailed,
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        key: const Key('preview-edit'),
                        label: l.edit,
                        onPressed: vm.saving ? null : vm.backToForm,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        key: const Key('preview-publish'),
                        label: vm.publishFailed ? l.publishRetry : l.publish,
                        loading: vm.saving,
                        onPressed: publish,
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
