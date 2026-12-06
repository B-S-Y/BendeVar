import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/view/auth_backdrop.dart';
import '../../auth/view/auth_motion.dart';
import '../viewmodel/onboarding_view_model.dart';

/// Tanıtım (onboarding): 4 sayfa, yana kaydırılır. Figma'da yok; Karşılama
/// (1.01) düzeni örnek alındı: üstte lacivert zemin + halka, altta panel
/// (DEVIATIONS.md · "Emine · tanıtım").
///
/// İlk açılışta splash'ten sonra `go` ile gelir; bitince Karşılama'ya geçer.
/// Yardım ve destek'ten `push` ile açılınca bitince geri döner.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final OnboardingViewModel _vm;
  late final PageController _pages;

  @override
  void initState() {
    super.initState();
    _vm = context.read<OnboardingViewModel>()..restart();
    _pages = PageController();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_vm.isLast) {
      _finish();
      return;
    }
    final target = _vm.page + 1;
    if (AppMotion.reduce(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: AppMotion.page,
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    final router = GoRouter.of(context);
    await _vm.complete();
    if (!mounted) return;
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final page = context.watch<OnboardingViewModel>().page;
    final isLast = page == OnboardingViewModel.pageCount - 1;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final panelHeight = AppSizes.onboardingPanel + bottomInset;

    final steps = [
      _Step(title: l.onboarding1Title, body: l.onboarding1Body),
      _Step(
        title: l.onboarding2Title,
        body: l.onboarding2Body,
        icon: LucideIcons.package,
      ),
      _Step(
        title: l.onboarding3Title,
        body: l.onboarding3Body,
        icon: LucideIcons.search,
      ),
      _Step(
        title: l.onboarding4Title,
        body: l.onboarding4Body,
        icon: LucideIcons.qrCode,
      ),
    ];

    return Scaffold(
      backgroundColor: c.hero,
      body: Stack(
        children: [
          const Positioned.fill(child: AuthBackdrop(ambient: null)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: panelHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.sheet,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AuthMotion.panelRadius),
                ),
              ),
            ),
          ),
          PageView.builder(
            key: const Key('onboarding-pages'),
            controller: _pages,
            itemCount: steps.length,
            onPageChanged: _vm.setPage,
            itemBuilder: (_, i) => _StepView(
              key: Key('onboarding-page-$i'),
              step: steps[i],
              panelHeight: panelHeight,
            ),
          ),
          Positioned(
            left: AppSpacing.xxl,
            right: AppSpacing.xxl,
            bottom: bottomInset + AppSpacing.xxl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dots(page: page, count: steps.length),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  key: const Key('onboarding-next'),
                  label: isLast ? l.onboardingStart : l.onboardingNext,
                  onPressed: _next,
                ),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Visibility(
                  visible: !isLast,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    key: const Key('onboarding-skip'),
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: c.onHeroMuted,
                      minimumSize: const Size(
                        AppSizes.tapTarget,
                        AppSizes.tapTarget,
                      ),
                      textStyle: AppTypography.link,
                    ),
                    child: Text(l.onboardingSkip),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bir tanıtım sayfasının içeriği. [icon] yoksa logo gösterilir.
class _Step {
  const _Step({required this.title, required this.body, this.icon});

  final String title;
  final String body;
  final IconData? icon;
}

/// Üstte görsel (zeminde), altta panelin üstüne binen başlık ve metin.
class _StepView extends StatelessWidget {
  const _StepView({super.key, required this.step, required this.panelHeight});

  final _Step step;
  final double panelHeight;

  /// Panelin altındaki noktalar + düğme + alt boşluk.
  static const double _controls =
      AppSizes.dot +
      AppSpacing.xxl +
      AppSizes.buttonHeight +
      AppSpacing.xxl +
      AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: Center(child: _Art(icon: step.icon)),
          ),
        ),
        SizedBox(
          height: panelHeight,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              AppSpacing.xxxl,
              AppSpacing.xxl,
              _controls + MediaQuery.paddingOf(context).bottom,
            ),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      step.title,
                      style: AppTypography.title1.copyWith(color: c.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    step.body,
                    style: AppTypography.body.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Karşılama halkalarının küçük hali: ince halka + dolu daire + ikon/logo.
class _Art extends StatelessWidget {
  const _Art({this.icon});

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inner = icon == null
        ? const AppLogo(size: AppSizes.logoWelcome)
        : Container(
            width: AppSizes.onboardingDisc,
            height: AppSizes.onboardingDisc,
            decoration: BoxDecoration(
              color: c.heroDeep,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: AppSizes.onboardingIcon, color: c.onHero),
          );
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.onboardingRing,
        height: AppSizes.onboardingRing,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: c.heroBlue,
            width: AppSizes.borderStrong,
          ),
        ),
        child: inner,
      ),
    );
  }
}

/// Sayfa noktaları: etkin nokta uzun hap.
class _Dots extends StatelessWidget {
  const _Dots({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final duration = AppMotion.reduce(context) ? Duration.zero : AppMotion.page;
    return Semantics(
      label: l.onboardingPageLabel(page + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              key: Key('onboarding-dot-$i'),
              duration: duration,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              width: i == page ? AppSizes.dotActive : AppSizes.dot,
              height: AppSizes.dot,
              decoration: BoxDecoration(
                color: i == page ? c.primary : c.silver,
                borderRadius: AppRadius.fullR,
              ),
            ),
        ],
      ),
    );
  }
}
