import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/sheets.dart';
import '../../../l10n/app_localizations.dart';

/// 3.04 · Fotoğraf ekle: "Kamerayla çek" / "Galeriden seç".
/// MVP'de gerçek kamera/galeri yok (ek paket kullanılmaz): seçim yer tutucu
/// fotoğraf ekler. Eklendiyse true döner.
Future<bool> showPhotoSheet(BuildContext context) async {
  final picked = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _PhotoSheet(),
  );
  return picked ?? false;
}

class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.photoSheetTitle,
                    style: AppTypography.title2.copyWith(color: c.textPrimary),
                  ),
                ),
                AppIconButton(
                  key: const Key('photo-sheet-close'),
                  icon: LucideIcons.x,
                  tooltip: l.close,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _Row(
              key: const Key('photo-camera'),
              icon: LucideIcons.camera,
              label: l.photoCamera,
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: AppSpacing.sm),
            _Row(
              key: const Key('photo-gallery'),
              icon: LucideIcons.image,
              label: l.photoGallery,
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardLargeR,
        side: BorderSide(color: c.divider),
      ),
      child: InkWell(
        borderRadius: AppRadius.cardLargeR,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: AppSizes.tapTarget - AppSpacing.sm,
                height: AppSizes.tapTarget - AppSpacing.sm,
                decoration: BoxDecoration(
                  color: c.infoBg,
                  borderRadius: AppRadius.fieldR,
                ),
                child: Icon(icon, size: AppSizes.iconAppBar, color: c.infoFg),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodyStrong.copyWith(
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
