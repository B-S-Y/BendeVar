import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// [child] listesinin sağ alt köşesine "Yukarı çık" düğmesi koyar (Figma'da
/// yok; DEVIATIONS.md). Liste [AppSizes.backToTopThreshold] kadar
/// kaydırılınca belirir, en üstteyken gizlidir; dokununca liste yumuşakça
/// başa döner. Listenin son öğesi düğmenin altında kalmasın diye listeye
/// [bottomInset] kadar alt boşluk verilmelidir.
class BackToTop extends StatefulWidget {
  const BackToTop({super.key, required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  /// Düğmenin kapladığı yükseklik + alt boşluğu.
  static const double bottomInset = AppSizes.tapTarget + AppSpacing.md;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(BackToTop old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final c = widget.controller;
    final show = c.hasClients && c.offset > AppSizes.backToTopThreshold;
    if (show != _visible) setState(() => _visible = show);
  }

  void _toTop() {
    final c = widget.controller;
    if (!c.hasClients) return;
    if (AppMotion.reduce(context)) {
      c.jumpTo(0);
    } else {
      c.animateTo(
        0,
        duration: AppMotion.backToTopScroll,
        curve: AppMotion.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return Stack(
      children: [
        widget.child,
        Positioned(
          right:
              AppSpacing.screen - (AppSizes.tapTarget - AppSizes.backToTop) / 2,
          bottom: AppSpacing.md,
          child: ExcludeSemantics(
            excluding: !_visible,
            child: IgnorePointer(
              ignoring: !_visible,
              child: AnimatedOpacity(
                opacity: _visible ? 1 : 0,
                duration: AppMotion.reduce(context)
                    ? Duration.zero
                    : AppMotion.backToTopFade,
                child: Semantics(
                  button: true,
                  label: l.backToTop,
                  onTap: _visible ? _toTop : null,
                  excludeSemantics: true,
                  child: Tooltip(
                    message: l.backToTop,
                    child: InkResponse(
                      key: const Key('back-to-top'),
                      onTap: _toTop,
                      radius: AppSizes.tapTarget / 2,
                      child: SizedBox.square(
                        dimension: AppSizes.tapTarget,
                        child: Center(
                          child: Container(
                            width: AppSizes.backToTop,
                            height: AppSizes.backToTop,
                            decoration: BoxDecoration(
                              color: c.card,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.cardBorder),
                              boxShadow: AppShadows.sm(c, brightness),
                            ),
                            child: Icon(
                              LucideIcons.arrowUp,
                              size: AppSizes.iconAppBar,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
