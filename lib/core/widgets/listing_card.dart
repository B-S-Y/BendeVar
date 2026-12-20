import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/models.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import '../utils/labels.dart';
import '../utils/listing_icons.dart';
import 'app_buttons.dart';
import 'photo_image.dart';
import 'small_widgets.dart';

/// Ana sayfa kartı (Emine · Bileşenler v6). İhtiyaç kartında "Bende Var" düğmesi.
/// Favorilerim'de (2.19) [savedAt] verilir: sahip satırında "Kaydedildi: …".
/// Satılan ilan soluk, "SATILDI" etiketli ve "artık işlem yapılamaz" bilgili;
/// dokunulamaz (detay açılmaz, karşılık düğmesi yok). Yalnız kalp çalışır.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    required this.onFavorite,
    this.onRespond,
    this.savedAt,
  });

  final Listing listing;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback? onRespond;
  final DateTime? savedAt;

  /// Satılan ilan kartının soluk görünümü (2.19).
  static const double soldOpacity = 0.6;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isNeed = listing.kind == ListingKind.ihtiyac;

    final thumb = isNeed
        ? DashedBox(
            size: AppSizes.listingCardThumb,
            child: Icon(
              LucideIcons.search,
              size: AppSizes.listingCardThumbIcon,
              color: c.textPrimary,
            ),
          )
        : PhotoImage(
            path: listing.coverPhoto,
            width: AppSizes.listingCardThumb,
            height: AppSizes.listingCardThumb,
            radius: AppRadius.thumbR,
            fallback: Container(
              width: AppSizes.listingCardThumb,
              height: AppSizes.listingCardThumb,
              decoration: BoxDecoration(
                color: c.disabledBg,
                borderRadius: AppRadius.thumbR,
              ),
              child: Icon(
                listingIcon(listing),
                size: AppSizes.listingCardThumbIcon,
                color: c.silver,
              ),
            ),
          );

    final owner = Row(
      children: [
        AppAvatar(
          size: AppSizes.avatarSm,
          image: listing.ownerAvatar,
          initials: initialsOf(listing.ownerName),
          tone: toneFor(listing.ownerName),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            savedAt != null
                ? '${listing.ownerName} · ${l.favoriteSaved(Formatters.saved(l, savedAt!, DateTime.now()))}'
                : '${listing.ownerName} · ${Formatters.relative(l, listing.postedAt, DateTime.now())}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );

    final card = Semantics(
      container: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardR,
          side: BorderSide(color: c.cardBorder),
        ),
        child: InkWell(
          borderRadius: AppRadius.cardR,
          onTap: listing.isSold ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    thumb,
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (listing.isSold) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: c.disabledBg,
                                borderRadius: AppRadius.thumbR,
                              ),
                              child: Text(
                                l.listingSoldBadge,
                                style: AppTypography.captionStrong.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.xxxl,
                            ),
                            child: Text(
                              listing.title,
                              style: AppTypography.bodyStrong.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            listing.isSold
                                ? l.listingSoldMeta(
                                    Formatters.dayMonth(
                                      listing.soldAt!,
                                      locale,
                                    ),
                                  )
                                : Labels.meta(l, listing, locale),
                            style: AppTypography.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (isNeed && onRespond != null && !listing.isSold)
                            Row(
                              children: [
                                Expanded(child: owner),
                                const SizedBox(width: AppSpacing.sm),
                                SecondaryButton(
                                  label: l.respondHaveIt,
                                  small: true,
                                  expand: false,
                                  onPressed: onRespond,
                                ),
                              ],
                            )
                          else
                            owner,
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: -AppSpacing.sm,
                  right: -AppSpacing.sm,
                  child: IconButton(
                    onPressed: onFavorite,
                    tooltip: listing.isFavorite
                        ? l.favoriteRemove
                        : l.favoriteAdd,
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.tapTarget,
                      minHeight: AppSizes.tapTarget,
                    ),
                    icon: FavoriteIcon(
                      filled: listing.isFavorite,
                      color: c.textPrimary,
                      size: AppSizes.iconAppBar,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return listing.isSold ? Opacity(opacity: soldOpacity, child: card) : card;
  }
}
