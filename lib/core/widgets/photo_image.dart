import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Fotoğraf dosyasını gösterir; yol yoksa ya da dosya okunamazsa [fallback]
/// (kategori simgeli yer tutucu) görünür.
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.path,
    required this.fallback,
    required this.radius,
    this.width,
    this.height,
  });

  final String? path;
  final Widget fallback;
  final BorderRadius radius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: radius,
      child: Image.file(
        File(p),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
