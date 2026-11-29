import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Okul topluluğunun kısaltma kutusu (örn. "YTÜ"). Görünüm, Ana Sayfa'daki
/// "Topluluk seç" okul satırı kutusuyla aynı: 48 dp kare, `thumb` köşe, lacivert
/// dolgu, `onPrimary` yazı.
class CommunityShortBox extends StatelessWidget {
  const CommunityShortBox({super.key, required this.short});

  final String short;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: AppSizes.tapTarget,
      height: AppSizes.tapTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: AppRadius.thumbR,
      ),
      child: Text(
        short,
        maxLines: 1,
        style: AppTypography.captionStrong.copyWith(color: c.onPrimary),
      ),
    );
  }
}
