
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/utils/listing_icons.dart';
import '../../../core/utils/photo_data.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';

/// 3.06 / 3.12 / 3.14 / 3.15 · Detay üst bölümü: görsel yer tutucu, etiketler,
/// başlık ve sahip satırı.
class ListingHeader extends StatelessWidget {
  const ListingHeader({
    super.key,
    required this.listing,
    required this.ownerLine,
    this.trailingBadge,
  });

  final Listing listing;

  /// "Elif Y. · Yıldız Teknik Üniversitesi · Şimdi"
  final String ownerLine;

  /// Etiketin yanındaki durum (ör. "YAYINDA"); yoksa yalnızca tür etiketi.
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isIlan = listing.kind == ListingKind.ilan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isIlan &&
            listing.photos.isNotEmpty &&
            listing.photos.first.isNotEmpty)
          ClipRRect(
            borderRadius: AppRadius.cardLargeR,
            child: Image(
              image: photoProvider(listing.photos.first),
              height: AppSizes.thumb * 2 + AppSpacing.md,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _Placeholder(listing: listing),
            ),
          )
        else
          _Placeholder(listing: listing),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            ListingKindBadge(kind: listing.kind, large: true),
            if (trailingBadge != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.fullR,
                  border: Border.all(color: c.fieldBorder),
                ),
                child: Text(
                  trailingBadge!,
                  style: AppTypography.captionStrong.copyWith(
                    letterSpacing: 0.4,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          listing.title,
          style: AppTypography.title1.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            AppAvatar(
              size: AppSizes.avatar / 2 + AppSpacing.xs,
              image: listing.ownerAvatar,
              initials: initialsOf(listing.ownerName),
              tone: toneFor(listing.ownerName),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                ownerLine,
                style: AppTypography.bodySmall.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 3.06 / 3.12 / 3.14 / 3.15 · Bilgi satırları.
/// İlan: Kategori, Ürün durumu, Ücret, Müsait, Topluluk.
/// İhtiyaç: Kategori, Lazım, Aciliyet, Bütçe, Topluluk. Altında açıklama (varsa).
class ListingFacts extends StatelessWidget {
  const ListingFacts({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isIlan = listing.kind == ListingKind.ilan;
    final range = listing.availableFrom == null
        ? null
        : Formatters.dayRange(
            listing.availableFrom!,
            listing.availableTo ?? listing.availableFrom!,
            locale,
          );
    final price = Labels.price(l, listing, locale);

    final rows = <(String, String)>[
      (l.rowCategory, Labels.category(l, listing.category)),
      if (isIlan) ...[
        if (listing.condition != null)
          (l.rowCondition, Labels.condition(l, listing.condition!)),
        (l.rowPrice, price),
        if (range != null) (l.rowAvailable, range),
      ] else ...[
        if (range != null) (l.rowNeeded, range),
        if (listing.urgency != null)
          (l.rowUrgency, Labels.urgency(l, listing.urgency!)),
        (l.rowBudget, listing.isFree ? price : l.budgetUpTo(price)),
      ],
      (l.rowCommunity, listing.communityShort),
    ];

    return Column(
      children: [
        for (final (k, v) in rows)
          Container(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.cardBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    k,
                    style: AppTypography.body.copyWith(color: c.textSecondary),
                  ),
                ),
                Text(
                  v,
                  style: AppTypography.bodyStrong.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        if (listing.description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: Text(
              listing.description,
              style: AppTypography.body.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: AppSizes.thumb * 2 + AppSpacing.md,
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.disabledBg,
        borderRadius: AppRadius.cardLargeR,
      ),
      child: Icon(
        listing.kind == ListingKind.ilan
            ? listingIcon(listing)
            : LucideIcons.search,
        size: AppSizes.avatarLg - AppSpacing.sm,
        color: c.silver,
      ),
    );
  }
}
