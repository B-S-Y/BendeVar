import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import '../../../data/repositories/repositories.dart';
import '../../../l10n/app_localizations.dart';

/// Profil modülüne özgü ölçüler (5.xx PNG'lerinden, 4'lük ızgara).
/// Kayıt: docs/DESIGN_TOKENS_EK.md · "Kişi 5".
class ProfileSizes {
  const ProfileSizes._();

  /// Üst çubuk yüksekliği (durum çubuğu hariç, 5.xx: 64).
  static const double topBar = 64;

  /// Süzgeç ve koşul çipi görsel yüksekliği (5.07, 5.15: 32).
  static const double chip = 32;

  /// Kart içindeki eşya görseli (5.07: 56).
  static const double thumb = 56;

  /// İşlem detayı başlığındaki eşya görseli (5.10: 72).
  static const double thumbLarge = 72;

  /// Küçük eşya görseli (5.09, 5.14, 5.17: 44).
  static const double thumbSmall = 44;

  /// Kişi satırı avatarı (5.10, 5.15: 40).
  static const double avatarRow = 40;

  /// Yorum avatarı (5.03: 36).
  static const double avatarReview = 36;

  /// Başka profildeki eşya görseli oranı (5.04: 184×120).
  static const double itemAspect = 184 / 120;

  /// Başka profil avatarı (5.04: 80).
  static const double avatarProfile = 80;

  /// Profili düzenle avatarı (5.02: 88).
  static const double avatarEdit = 88;

  /// Başarı dairesi (5.16, 5.20, 5.22: 96) ve içindeki tik (56).
  static const double successCircle = 96;
  static const double successIcon = 56;

  /// Zaman çizelgesi noktası (12) ve satır yüksekliği (44).
  static const double timelineDot = 12;
  static const double timelineRow = 44;

  /// Puan dağılımı çubuğu kalınlığı (6) ve büyük puan yazısı (40).
  static const double ratingBar = 6;
  static const double ratingBig = 40;

  /// Yıldız boyları: liste (12), özet (14), değerlendirme kartı (18),
  /// puan seçimi (36).
  static const double starSmall = 12;
  static const double starMedium = 14;
  static const double starLarge = 18;
  static const double starPick = 36;

  /// 6 haneli kod kutusu (5.19: 44×56).
  static const double codeBoxWidth = 44;
  static const double codeBoxHeight = 56;

  /// Tuş takımı satırı (5.19: 56).
  static const double keypadRow = 56;

  /// QR kamera alanı (5.18: 280) ve QR görseli (5.21: 240).
  static const double scanFrame = 280;
  static const double qrImage = 240;

  /// QR modül sayısı (örnek QR çizimi).
  static const int qrModules = 25;

  /// Kod geçerlilik süresi (5.21: 5 dk).
  static const Duration codeLifetime = Duration(minutes: 5);

  /// Mock: karşı tarafın kodu okutması (5.21 → 5.20/5.22).
  static const Duration peerScanDelay = Duration(seconds: 6);

  /// Sorun bildir'deki fotoğraf karesi (64) ve en çok fotoğraf (3).
  static const double reportPhoto = 64;
  static const int reportPhotosMax = 3;

  /// Kısa biyografi sınırı (5.02: 120).
  static const int bioMax = 120;

  /// Kod uzunluğu (5.19).
  static const int codeLength = 6;
}

/// Profil ekranlarındaki tarih biçimleri (seçili dile göre).
class ProfileFormat {
  const ProfileFormat._();

  /// 7 Kasım
  static String day(DateTime d, String locale) =>
      DateFormat('d MMMM', locale).format(d);

  /// Kasım
  static String month(DateTime d, String locale) =>
      DateFormat('MMMM', locale).format(d);

  /// Cuma 14:00
  static String weekdayTime(DateTime d, String locale) =>
      '${Formatters.weekdayLong(d, locale)} ${Formatters.time(d, locale)}';

  /// Cuma 13 Kasım · 14:00
  static String full(DateTime d, String locale) =>
      '${DateFormat('EEEE d MMMM', locale).format(d)} · '
      '${Formatters.time(d, locale)}';

  /// "Bugün 17:00" / "Yarın 12:00" / "Cuma 14:00"
  static String relativeSlot(
    AppLocalizations l,
    DateTime d,
    DateTime now,
    String locale,
  ) {
    final days = DateTime(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final time = Formatters.time(d, locale);
    if (days == 0) return '${l.sectionToday} $time';
    if (days == 1) return '${l.tomorrow} $time';
    return weekdayTime(d, locale);
  }

  /// "Ücretsiz" / "Günlük 10 ₺" / "Günlük 10 ₺ · elden"
  static String price(
    AppLocalizations l,
    double? price,
    PriceUnit? unit,
    String locale, {
    PaymentMethod? payment,
  }) {
    if (price == null || price == 0) return l.priceFree;
    final money = Formatters.money(price, locale);
    final base = unit == PriceUnit.daily
        ? l.dealPriceDaily(money)
        : money;
    if (payment == null) return base;
    final how = payment == PaymentMethod.cash
        ? l.dealPaymentCash
        : l.dealPaymentIban;
    return '$base · $how';
  }
}

/// İşlemin durum hapı: metin, renkler ve (varsa) ikon.
(String, Color, Color, IconData?) dealStatusStyle(
  BuildContext context,
  Deal deal, {
  bool long = false,
}) {
  final c = context.colors;
  final l = AppLocalizations.of(context);
  final now = DateTime.now();
  switch (deal.status) {
    case DealStatus.overdue:
      final n = deal.daysLate(now);
      return (
        long ? l.dealLateDays(n) : l.daysLate(n),
        c.errorFg,
        c.errorBg,
        null,
      );
    case DealStatus.onLoan:
      if (deal.isDueToday(now)) {
        return (l.dealDueToday, c.warningFg, c.warningBg, null);
      }
      if (long) {
        final left = DateTime(deal.dueAt.year, deal.dueAt.month, deal.dueAt.day)
            .difference(DateTime(now.year, now.month, now.day))
            .inDays;
        return (l.dealOnLoanDaysLeft(left), c.successFg, c.successBg, null);
      }
      return (l.statusOnLoan, c.successFg, c.successBg, null);
    case DealStatus.awaitingHandover:
      return (l.statusAwaiting, c.warningFg, c.warningBg, null);
    case DealStatus.completed:
      return (
        l.dealCompleted,
        c.successFg,
        c.successBg,
        long ? LucideIcons.circleCheck : null,
      );
    case DealStatus.cancelled:
      return (l.dealCancelled, c.errorFg, c.errorBg, null);
  }
}

/// Karşı tarafla sohbeti açar: [chatId] biliniyorsa doğrudan; değilse kişiyle
/// (ve eşyayla) var olan sohbet; o da yoksa ilk mesajsız yeni bir sohbet
/// (`ChatRepository.openDirectChat`). Kişi bilinmiyorsa kısa bir uyarı.
Future<void> openPeerChat(
  BuildContext context, {
  required String peerName,
  String peerId = '',
  String title = '',
  String chatId = '',
  String listingId = '',
  ListingKind kind = ListingKind.ilan,
}) async {
  final repo = context.read<ChatRepository>();
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);
  if (chatId.isNotEmpty && repo.byId(chatId) != null) {
    router.push('/chat/$chatId');
    return;
  }
  try {
    final chat = await repo.openDirectChat(
      peerName: peerName,
      peerId: peerId,
      listingTitle: title,
      listingKind: kind,
      listingId: listingId,
    );
    router.push('/chat/${chat.id}');
  } on StateError {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.chatOpenFailed)));
  }
}

/// İşlemin sohbetini açar (Ödünçlerim, İşlem detayı, başarı ekranları).
Future<void> openDealChat(BuildContext context, Deal deal) => openPeerChat(
  context,
  peerName: deal.peerName,
  peerId: deal.peerId,
  title: deal.title,
  chatId: deal.chatId,
  listingId: deal.listingId,
);

/// Başka kullanıcının profilini açar (5.04).
void openPeerProfile(BuildContext context, String peerName) =>
    context.push('/people/${Uri.encodeComponent(peerName)}');

/// SnackBar kısayolu.
void showProfileSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

enum TopBarLeading { back, close, none }

/// Lacivert üst çubuk (5.xx): geri/kapat, başlık, sağda eylemler.
class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({
    super.key,
    this.title,
    this.leading = TopBarLeading.back,
    this.actions = const [],
    this.onLeading,
    this.dark = true,
  });

  final String? title;
  final TopBarLeading leading;
  final List<Widget> actions;
  final VoidCallback? onLeading;

  /// false: açık zeminli (5.16, 5.20, 5.22 başarı ekranları).
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final fg = dark ? c.onAppBar : c.textPrimary;
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      color: dark ? c.appBar : Colors.transparent,
      padding: EdgeInsets.only(
        top: top,
        left: AppSpacing.xs,
        right: AppSpacing.xs,
      ),
      height: top + ProfileSizes.topBar,
      child: Row(
        children: [
          if (leading == TopBarLeading.none)
            const SizedBox(width: AppSpacing.md)
          else
            AppIconButton(
              icon: leading == TopBarLeading.back
                  ? LucideIcons.arrowLeft
                  : LucideIcons.x,
              tooltip: leading == TopBarLeading.back ? l.back : l.close,
              color: fg,
              onPressed: onLeading ?? () => context.pop(),
            ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title1.copyWith(color: fg),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Beyaz, yuvarlak köşeli kart.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: AppRadius.cardLargeR,
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor!, width: AppSizes.borderWidth),
    );
    final content = Padding(padding: padding, child: child);
    return Material(
      color: c.card,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// Süzgeç çipi (5.07, 5.15, 5.17): seçiliyken açık dolgu + tik, değilse çerçeve.
class ProfileFilterChip extends StatelessWidget {
  const ProfileFilterChip({
    super.key,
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
    final fg = selected ? c.textPrimary : c.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: ProfileSizes.chip,
              padding: EdgeInsets.only(
                left: selected ? AppSpacing.md : AppSpacing.md + 1,
                right: AppSpacing.md + 1,
              ),
              decoration: BoxDecoration(
                color: selected ? c.disabledBg : Colors.transparent,
                borderRadius: AppRadius.buttonSmallR,
                border: selected
                    ? null
                    : Border.all(color: c.divider, width: AppSizes.borderWidth),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(LucideIcons.check, size: AppSizes.iconRow, color: fg),
                    const SizedBox(width: AppSpacing.xs + 2),
                  ],
                  Text(
                    label,
                    style: (selected
                            ? AppTypography.label
                            : AppTypography.label.copyWith(
                                fontWeight: FontWeight.w400,
                              ))
                        .copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Çerçeveli, dokunulmaz bilgi çipi (5.15 karşılık koşulları).
class ProfileInfoChip extends StatelessWidget {
  const ProfileInfoChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Yazı kadar genişlik: Wrap içinde satırı kaplamasın, yan yana dizilsin.
    return Container(
      height: ProfileSizes.chip,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 1),
      decoration: BoxDecoration(
        borderRadius: AppRadius.buttonSmallR,
        border: Border.all(color: c.divider, width: AppSizes.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.label.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// Eşya görseli yer tutucusu (görsel yokken).
class ItemThumb extends StatelessWidget {
  const ItemThumb({super.key, this.size = ProfileSizes.thumb});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.colors.disabledBg,
      borderRadius: AppRadius.cardR,
    ),
  );
}

/// Baş harfli kişi avatarı.
class PeerAvatar extends StatelessWidget {
  const PeerAvatar({
    super.key,
    required this.name,
    this.size = ProfileSizes.avatarRow,
    this.colored = false,
  });

  final String name;
  final double size;

  /// true: ada göre renk (başka profil başlığı).
  final bool colored;

  @override
  Widget build(BuildContext context) => AppAvatar(
    initials: initialsOf(name),
    tone: colored ? toneFor(name) : null,
    size: size,
  );
}

/// "4,7 ★" gibi puan metni.
String ratingText(double rating, String locale) =>
    '${Formatters.decimal(rating, locale)} ★';

/// Kişi kartı (5.10–5.13): avatar, ad, puan, sağ ok.
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.shortName,
    required this.fullName,
    required this.rating,
  });

  final String shortName;
  final String fullName;
  final double rating;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).languageCode;
    return ProfileCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md,
      ),
      onTap: () => openPeerProfile(context, shortName),
      child: Row(
        children: [
          PeerAvatar(name: fullName),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: AppTypography.bodyStrong.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  ratingText(rating, locale),
                  style: AppTypography.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            LucideIcons.chevronRight,
            size: AppSizes.iconAppBar,
            color: c.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// İkon + metin satırları kartı (anlaşma özeti).
class InfoRowsCard extends StatelessWidget {
  const InfoRowsCard({super.key, required this.rows});

  final List<(IconData, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ProfileCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  rows[i].$1,
                  size: AppSizes.iconRow + 2,
                  color: c.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    style: AppTypography.bodySmall.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

enum TimelineState { done, late, pending }

class TimelineStep {
  const TimelineStep({
    required this.label,
    required this.sub,
    required this.state,
  });

  final String label;
  final String sub;
  final TimelineState state;
}

/// Süreç zaman çizelgesi (5.10–5.13).
class DealTimeline extends StatelessWidget {
  const DealTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ProfileCard(
      child: Column(
        children: [
          for (final s in steps)
            SizedBox(
              height: ProfileSizes.timelineRow,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.xs,
                      left: AppSpacing.xs,
                      right: AppSpacing.lg,
                    ),
                    child: Container(
                      width: ProfileSizes.timelineDot,
                      height: ProfileSizes.timelineDot,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: switch (s.state) {
                          TimelineState.done => c.primary,
                          TimelineState.late => c.errorFg,
                          TimelineState.pending => Colors.transparent,
                        },
                        border: s.state == TimelineState.pending
                            ? Border.all(
                                color: c.silver,
                                width: AppSizes.borderStrong,
                              )
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                            color: s.state == TimelineState.pending
                                ? c.textSecondary
                                : c.textPrimary,
                          ),
                        ),
                        Text(
                          s.sub,
                          style: AppTypography.caption.copyWith(
                            color: s.state == TimelineState.late
                                ? c.errorFg
                                : c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Yıldız sırası (dolu / boş).
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.size = ProfileSizes.starSmall,
  });

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Padding(
            padding: EdgeInsets.only(right: i < 4 ? size / 6 : 0),
            child: StarIcon(filled: i < stars, size: size, color: c.warningFg),
          ),
      ],
    );
  }
}

/// Lucide yıldız (dolu / boş). Lucide'de dolu varyant olmadığı için aynı yol
/// `fill` ile çizilir (FavoriteIcon ile aynı yöntem; ikon seti karışmaz).
class StarIcon extends StatelessWidget {
  const StarIcon({
    super.key,
    required this.filled,
    required this.size,
    this.color,
  });

  final bool filled;
  final double size;

  /// Dolu yıldız rengi; verilmezse tema uyarı rengi.
  final Color? color;

  static const String _path =
      'M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 '
      '1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 '
      '1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 '
      '0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879'
      'L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z';

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final stroke = _hex(
      filled ? (color ?? context.colors.warningFg) : context.colors.silver,
    );
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="${filled ? stroke : 'none'}" stroke="$stroke" stroke-width="2" '
        'stroke-linecap="round" stroke-linejoin="round"><path d="$_path"/></svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}

/// Puan özeti kartı (5.03, 5.06): büyük puan, yıldızlar, sayı, dağılım.
class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({super.key, required this.summary});

  final ReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final total = summary.distribution.fold<int>(0, (a, b) => a + b);
    return ProfileCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  Formatters.decimal(summary.average, locale),
                  style: AppTypography.brand.copyWith(
                    fontSize: ProfileSizes.ratingBig,
                    color: c.textPrimary,
                  ),
                ),
                StarRow(
                  stars: summary.average.round(),
                  size: ProfileSizes.starMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l.reviewCount(summary.count),
                  style: AppTypography.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: AppSpacing.md,
                          child: Text(
                            '${5 - i}',
                            style: AppTypography.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: AppRadius.fullR,
                            child: LinearProgressIndicator(
                              value: total == 0
                                  ? 0
                                  : summary.distribution[i] / total,
                              minHeight: ProfileSizes.ratingBar,
                              color: c.primary,
                              backgroundColor: c.disabledBg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tek yorum (5.03, 5.06).
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final action = review.role == ReviewerRole.lent
        ? l.reviewLent(review.itemPhrase)
        : l.reviewBorrowed(review.itemPhrase);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => openPeerProfile(context, review.authorName),
            child: Row(
              children: [
                PeerAvatar(
                  name: review.authorName,
                  size: ProfileSizes.avatarReview,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.authorName,
                        style: AppTypography.label.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        '$action · ${ProfileFormat.day(review.date, locale)}',
                        style: AppTypography.caption.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StarRow(stars: review.stars),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            review.text,
            style: AppTypography.bodySmall.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}

/// Alt eylem çubuğu: üstte ayraç, altta güvenli alan.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.cardBorder)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// Yuvarlak, açık dolgulu ikincil düğme (Mesaj, Erken iade, Hatırlat).
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.expand = false,
    this.small = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.disabledBg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: small ? AppSizes.tapTarget - AppSpacing.sm : AppSizes.tapTarget,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconRow, color: c.textPrimary),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: (small ? AppTypography.buttonSmall : AppTypography.button)
                    .copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yuvarlak, açık dolgulu ikon düğmesi (kartlardaki mesaj, ret, kabul).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// true: lacivert dolgu (kabul et).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: filled ? c.primary : c.disabledBg,
        fixedSize: const Size(AppSizes.tapTarget, AppSizes.tapTarget),
      ),
      icon: Icon(
        icon,
        size: AppSizes.iconAppBar,
        color: filled ? c.onPrimary : c.textPrimary,
      ),
    );
  }
}

/// Lacivert, tam yuvarlak ana düğme (5.07 "İade et", alt çubuk).
class PillPrimaryButton extends StatelessWidget {
  const PillPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.expand = false,
    this.buttonKey,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool expand;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onTap != null;
    final fg = enabled ? c.onPrimary : c.disabledFg;
    return Material(
      key: buttonKey,
      color: enabled ? c.primary : c.disabledBg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: AppSizes.tapTarget,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconRow, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(label, style: AppTypography.buttonSmall.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Çerçeveli, tam yuvarlak düğme (Sorun bildir).
class PillOutlineButton extends StatelessWidget {
  const PillOutlineButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: StadiumBorder(
        side: BorderSide(color: c.divider, width: AppSizes.borderWidth),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.tapTarget,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconRow, color: c.textPrimary),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: AppTypography.buttonSmall.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Başarı ekranı iskeleti (5.16, 5.20, 5.22).
class ProfileSuccessView extends StatelessWidget {
  const ProfileSuccessView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actions,
    this.summary,
    this.showClose = false,
  });

  final String title;
  final String subtitle;
  final Widget? summary;
  final List<Widget> actions;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Column(
        children: [
          if (showClose)
            const ProfileTopBar(leading: TopBarLeading.close, dark: false)
          else
            SizedBox(
              height:
                  MediaQuery.paddingOf(context).top + ProfileSizes.topBar,
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.lg,
              ),
              children: [
                Center(
                  child: Container(
                    width: ProfileSizes.successCircle,
                    height: ProfileSizes.successCircle,
                    decoration: BoxDecoration(
                      color: c.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.check,
                      size: ProfileSizes.successIcon,
                      color: c.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.title1.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (summary != null) ...[
                  summary!,
                  const SizedBox(height: AppSpacing.lg),
                ],
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.lg),
                  actions[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bölüm başlığı (5.01 "Bekleyenler", 5.17 "Kasım").
class ProfileSectionTitle extends StatelessWidget {
  const ProfileSectionTitle(this.text, {super.key, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: (small ? AppTypography.label : AppTypography.title2).copyWith(
      color: small ? context.colors.textSecondary : context.colors.textPrimary,
    ),
  );
}

/// Yüklenirken ortada halka.
class ProfileLoading extends StatelessWidget {
  const ProfileLoading({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}
