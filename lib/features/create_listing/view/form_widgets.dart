import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Form kartı: başlıklı, beyaz, kenarlıklı bölüm.
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: AppRadius.cardLargeR,
        border: Border.all(color: c.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.title2.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      text,
      style: AppTypography.label.copyWith(color: context.colors.textPrimary),
    ),
  );
}

/// Alan altı hata: renk + ikon + açıklayıcı cümle.
class FormError extends StatelessWidget {
  const FormError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              LucideIcons.circleAlert,
              size: AppSizes.iconField,
              color: c.errorFg,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.label.copyWith(color: c.errorFg),
            ),
          ),
        ],
      ),
    );
  }
}

enum BannerKind { error, success }

/// Üst/alt bilgi bandı: hata (kırmızı) ya da başarı (yeşil); ikon + cümle.
class FormBanner extends StatelessWidget {
  const FormBanner({super.key, required this.kind, required this.text});

  final BannerKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isError = kind == BannerKind.error;
    final fg = isError ? c.errorFg : c.successFg;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isError ? c.errorBg : c.successBg,
        borderRadius: AppRadius.cardR,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? LucideIcons.circleAlert : LucideIcons.circleCheck,
            size: AppSizes.iconAppBar,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// İki sütunlu eşit genişlikli ızgara (kategori çipleri).
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          if (i + 2 < children.length) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// Tarih kutusu: dokununca 3.05 takvim sheet'i açılır.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.text,
    required this.filled,
    required this.onTap,
    this.error = false,
  });

  final String text;
  final bool filled;
  final VoidCallback onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.fieldR,
        side: BorderSide(color: error ? c.errorFg : c.fieldBorder),
      ),
      child: InkWell(
        borderRadius: AppRadius.fieldR,
        onTap: onTap,
        child: Container(
          height: AppSizes.fieldHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: filled ? c.textPrimary : c.textSecondary,
                  ),
                ),
              ),
              Icon(
                LucideIcons.calendar,
                size: AppSizes.iconAppBar,
                color: c.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
