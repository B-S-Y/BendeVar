import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/profile_models.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/profile_view_models.dart';
import 'profile_widgets.dart';

/// Kod adımı bitince başarı ekranına geçer (5.20 / 5.22).
void _goDone(BuildContext context, String id, CodeStep step) =>
    context.pushReplacement('/deals/$id/done?step=${step.name}');

/// 5.18 · QR okut. Kamera (`mobile_scanner`) karşı tarafın QR'ını okur.
/// Kamera yoksa ya da izin verilmezse "Kodu elle gir" (5.19) ve örnek
/// okutma düğmesi yedek yol olarak kalır.
class ScanCodePage extends StatefulWidget {
  const ScanCodePage({super.key});

  @override
  State<ScanCodePage> createState() => _ScanCodePageState();
}

class _ScanCodePageState extends State<ScanCodePage> {
  bool _busy = false;

  /// Yalnızca QR; aynı kod art arda bir kez bildirilir.
  final MobileScannerController _camera = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  /// Kamera bir QR okudu: içindeki kodu doğrular.
  Future<void> _onDetect(BarcodeCapture capture, DealViewModel vm) async {
    if (_busy) return;
    String? code;
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        code = raw.trim();
        break;
      }
    }
    if (code == null) return;
    setState(() => _busy = true);
    try {
      final step = await vm.confirmCode(code);
      if (!mounted) return;
      _goDone(context, vm.id, step);
    } on InvalidCodeException {
      if (!mounted) return;
      setState(() => _busy = false);
      showProfileSnack(context, AppLocalizations.of(context).codeInvalid);
    }
  }

  /// Örnek okutma: karşı tarafın kodu okunmuş gibi doğrular.
  Future<void> _sample(DealViewModel vm) async {
    setState(() => _busy = true);
    final code = await vm.issueCode();
    final step = await vm.confirmCode(code);
    if (!mounted) return;
    _goDone(context, vm.id, step);
  }

  Future<void> _manual(DealViewModel vm) async {
    final step = await context.push<CodeStep>('/deals/${vm.id}/code-entry');
    if (step == null || !mounted) return;
    _goDone(context, vm.id, step);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    final handover = deal?.status == DealStatus.awaitingHandover;
    return Scaffold(
      backgroundColor: c.heroTop,
      body: Column(
        children: [
          ProfileTopBar(
            title: l.actionScanQr,
            leading: TopBarLeading.close,
            actions: [
              AppIconButton(
                icon: LucideIcons.flashlight,
                tooltip: l.scanFlash,
                color: c.onHero,
                onPressed: () => _camera.toggleTorch(),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                Text(
                  l.scanInstruction,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(color: c.onHero),
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: SizedBox(
                    width: ProfileSizes.scanFrame,
                    height: ProfileSizes.scanFrame,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sheet),
                          child: MobileScanner(
                            controller: _camera,
                            onDetect: (capture) => _onDetect(capture, vm),
                          ),
                        ),
                        const DashedBox(
                          size: ProfileSizes.scanFrame,
                          radius: AppRadius.sheet,
                          child: SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
                // Örnek okutma yalnızca mock'ta (gerçekte kodu karşı taraf
                // okutur).
                if (vm.sampleScan) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Material(
                      color: c.appBarFieldFill,
                      shape: const StadiumBorder(),
                      child: InkWell(
                        key: const Key('scan-sample'),
                        customBorder: const StadiumBorder(),
                        onTap: _busy || deal == null ? null : () => _sample(vm),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          child: Text(
                            handover ? l.scanSampleHandover : l.scanSampleReturn,
                            style: AppTypography.captionStrong.copyWith(
                              color: c.onHero,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: AppRadius.sheetR,
            ),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetHandle(),
                if (deal != null)
                  Row(
                    children: [
                      const ItemThumb(size: AppSizes.avatar),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              deal.title,
                              style: AppTypography.bodySmall.copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              deal.peerName,
                              style: AppTypography.caption.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.lg),
                SoftButton(
                  key: const Key('scan-manual'),
                  label: l.codeEnterManually,
                  icon: LucideIcons.keyboard,
                  expand: true,
                  onTap: deal == null ? null : () => _manual(vm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 5.19 · Kodu elle gir. Doğru kodda adımı döndürerek kapanır.
class CodeEntryPage extends StatefulWidget {
  const CodeEntryPage({super.key});

  @override
  State<CodeEntryPage> createState() => _CodeEntryPageState();
}

class _CodeEntryPageState extends State<CodeEntryPage> {
  String _code = '';
  bool _invalid = false;
  bool _busy = false;

  void _press(String digit) {
    if (_code.length >= ProfileSizes.codeLength) return;
    setState(() {
      _code += digit;
      _invalid = false;
    });
  }

  void _delete() {
    if (_code.isEmpty) return;
    setState(() {
      _code = _code.substring(0, _code.length - 1);
      _invalid = false;
    });
  }

  Future<void> _confirm(DealViewModel vm) async {
    setState(() => _busy = true);
    try {
      final step = await vm.confirmCode(_code);
      if (!mounted) return;
      context.pop(step);
    } on InvalidCodeException {
      if (!mounted) return;
      setState(() {
        _invalid = true;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final complete = _code.length == ProfileSizes.codeLength;
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.codeEnterManually),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
                vertical: AppSpacing.lg,
              ),
              children: [
                Semantics(
                  label: l.codeEnterManually,
                  value: _code,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < ProfileSizes.codeLength; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        _CodeBox(
                          digit: i < _code.length ? _code[i] : '',
                          active: i == _code.length,
                          error: _invalid,
                        ),
                      ],
                    ],
                  ),
                ),
                if (_invalid) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l.codeInvalid,
                    textAlign: TextAlign.center,
                    style: AppTypography.label.copyWith(color: c.errorFg),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                PillPrimaryButton(
                  buttonKey: const Key('code-confirm'),
                  label: l.codeConfirm,
                  icon: LucideIcons.check,
                  expand: true,
                  onTap: complete && !_busy ? () => _confirm(vm) : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final row in const [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                  ['', '0', '<'],
                ])
                  SizedBox(
                    height: ProfileSizes.keypadRow,
                    child: Row(
                      children: [
                        for (final k in row)
                          Expanded(
                            child: k.isEmpty
                                ? const SizedBox.shrink()
                                : InkWell(
                                    key: Key('key-$k'),
                                    borderRadius: AppRadius.cardR,
                                    onTap: k == '<'
                                        ? _delete
                                        : () => _press(k),
                                    child: Center(
                                      child: k == '<'
                                          ? Icon(
                                              LucideIcons.delete,
                                              size: AppSizes.iconAppBar,
                                              color: c.textPrimary,
                                              semanticLabel: l.codeDelete,
                                            )
                                          : Text(
                                              k,
                                              style: AppTypography.title1
                                                  .copyWith(
                                                    color: c.textPrimary,
                                                    fontWeight:
                                                        FontWeight.w500,
                                                  ),
                                            ),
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

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.active,
    required this.error,
  });

  final String digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = error
        ? c.errorFg
        : (digit.isNotEmpty || active ? c.primary : c.silver);
    return Container(
      width: ProfileSizes.codeBoxWidth,
      height: ProfileSizes.codeBoxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: AppRadius.cardR,
        border: Border.all(color: color, width: AppSizes.borderStrong),
      ),
      child: Text(
        digit,
        style: AppTypography.title1.copyWith(color: c.textPrimary),
      ),
    );
  }
}

/// 5.21 · Teslim / iade kodu. Karşı taraf okutunca tamamlanır (mock'ta
/// [ProfileSizes.peerScanDelay] sonra).
class ShowCodePage extends StatefulWidget {
  const ShowCodePage({super.key});

  @override
  State<ShowCodePage> createState() => _ShowCodePageState();
}

class _ShowCodePageState extends State<ShowCodePage> {
  /// Süresi dolan kodun soluklaşması.
  static const double _expiredOpacity = 0.2;

  String? _code;
  Duration _left = ProfileSizes.codeLifetime;
  Timer? _tick;
  Timer? _peer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final vm = context.read<DealViewModel>();
    final code = await vm.issueCode();
    if (!mounted) return;
    _tick?.cancel();
    _peer?.cancel();
    setState(() {
      _code = code;
      _left = ProfileSizes.codeLifetime;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _left -= const Duration(seconds: 1);
        if (_left <= Duration.zero) {
          _left = Duration.zero;
          _tick?.cancel();
          _peer?.cancel();
        }
      });
    });
    _peer = Timer(ProfileSizes.peerScanDelay, () => _peerScanned(vm));
  }

  Future<void> _peerScanned(DealViewModel vm) async {
    if (_done || !mounted) return;
    _done = true;
    _tick?.cancel();
    final step = await vm.peerConfirmed();
    if (!mounted) return;
    _goDone(context, vm.id, step);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _peer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    final code = _code;
    final expired = _left == Duration.zero;
    final handover = deal?.status == DealStatus.awaitingHandover;
    final mm = _left.inMinutes.toString().padLeft(2, '0');
    final ss = (_left.inSeconds % 60).toString().padLeft(2, '0');
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.codeTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              children: [
                if (deal != null)
                  ProfileCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        const ItemThumb(size: ProfileSizes.thumbSmall),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                deal.title,
                                style: AppTypography.bodySmall.copyWith(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                deal.peerName,
                                style: AppTypography.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(
                          label: handover ? l.dealStepHandover : l.dealStepReturn,
                          fg: c.warningFg,
                          bg: c.warningBg,
                          icon: handover ? LucideIcons.qrCode : LucideIcons.undo2,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                ProfileCard(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    children: [
                      SizedBox(
                        width: ProfileSizes.qrImage,
                        height: ProfileSizes.qrImage,
                        child: code == null
                            ? const ProfileLoading()
                            : Opacity(
                                opacity: expired ? _expiredOpacity : 1,
                                // Okunabilsin diye koyu temada da açık zemin.
                                child: QrImageView(
                                  key: const Key('show-qr'),
                                  data: code,
                                  size: ProfileSizes.qrImage,
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  backgroundColor: AppColors.light.card,
                                  eyeStyle: QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: AppColors.light.textPrimary,
                                  ),
                                  dataModuleStyle: QrDataModuleStyle(
                                    dataModuleShape: QrDataModuleShape.square,
                                    color: AppColors.light.textPrimary,
                                  ),
                                  errorStateBuilder: (_, _) => CustomPaint(
                                    painter: _SampleQrPainter(
                                      seed: code,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        code == null
                            ? ''
                            : '${code.substring(0, 3)} ${code.substring(3)}',
                        key: const Key('show-code'),
                        style: AppTypography.brand.copyWith(
                          color: c.textPrimary,
                          letterSpacing: AppSpacing.xs,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.md,
                          right: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: c.disabledBg,
                          borderRadius: AppRadius.fullR,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.clock,
                              size: AppSizes.iconRow,
                              color: c.textPrimary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              expired ? l.codeExpired : '$mm:$ss',
                              style: AppTypography.label.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                            AppIconButton(
                              icon: LucideIcons.refreshCw,
                              tooltip: l.codeRefresh,
                              size: AppSizes.iconRow,
                              onPressed: _refresh,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.info,
                      size: AppSizes.iconRow,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        l.codeHint,
                        style: AppTypography.caption.copyWith(
                          color: c.textSecondary,
                        ),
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

/// Yedek QR görseli: `qr_flutter` kodu çizemezse gösterilir (gerçek QR
/// değildir). Köşe karelerini çizer, kalan modülleri koda göre doldurur.
class _SampleQrPainter extends CustomPainter {
  _SampleQrPainter({required this.seed, required this.color});

  final String seed;
  final Color color;

  /// Köşe karesi 7×7 modül; ortadaki dolu kare 2..4.
  static const int _finder = 7;
  static const int _coreStart = 2;
  static const int _coreEnd = 4;

  @override
  void paint(Canvas canvas, Size size) {
    const n = ProfileSizes.qrModules;
    final m = size.width / n;
    final paint = Paint()..color = color;
    final random = Random(int.tryParse(seed) ?? seed.hashCode);

    bool inFinder(int x, int y) =>
        (x < _finder + 1 && y < _finder + 1) ||
        (x >= n - _finder - 1 && y < _finder + 1) ||
        (x < _finder + 1 && y >= n - _finder - 1);

    void finder(int fx, int fy) {
      for (var y = 0; y < _finder; y++) {
        for (var x = 0; x < _finder; x++) {
          final edge = x == 0 || y == 0 || x == _finder - 1 || y == _finder - 1;
          final core =
              x >= _coreStart &&
              x <= _coreEnd &&
              y >= _coreStart &&
              y <= _coreEnd;
          if (edge || core) {
            canvas.drawRect(
              Rect.fromLTWH((fx + x) * m, (fy + y) * m, m, m),
              paint,
            );
          }
        }
      }
    }

    finder(0, 0);
    finder(n - _finder, 0);
    finder(0, n - _finder);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (inFinder(x, y)) continue;
        if (random.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x * m, y * m, m, m), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SampleQrPainter old) =>
      old.seed != seed || old.color != color;
}

/// 5.20 · Teslim alındı / edildi ve 5.22 · Tamamlandı.
class CodeDonePage extends StatelessWidget {
  const CodeDonePage({super.key, required this.step});

  final CodeStep step;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    if (deal == null) {
      return const Scaffold(body: ProfileLoading());
    }
    if (step == CodeStep.giveBack) {
      return ProfileSuccessView(
        title: l.dealCompleted,
        subtitle: '${deal.title} · ${deal.peerName}',
        actions: [
          PillPrimaryButton(
            buttonKey: const Key('done-rate'),
            label: l.rateAction,
            icon: LucideIcons.star,
            expand: true,
            onTap: () => context.pushReplacement('/deals/${deal.id}/rate'),
          ),
          SoftButton(
            label: l.dealDetailShort,
            expand: true,
            onTap: () => context.pushReplacement('/deals/${deal.id}'),
          ),
        ],
      );
    }
    return ProfileSuccessView(
      title: deal.isBorrowed ? l.dealStepReceived : l.dealStepGiven,
      subtitle: deal.title,
      summary: InfoRowsCard(
        rows: [
          (LucideIcons.user, deal.peerName),
          (LucideIcons.calendarDays, ProfileFormat.day(deal.dueAt, locale)),
          (LucideIcons.mapPin, deal.place),
        ],
      ),
      actions: [
        PillPrimaryButton(
          buttonKey: const Key('done-loans'),
          label: l.loansTitle,
          expand: true,
          onTap: () {
            final router = GoRouter.of(context);
            router.go('/profile');
            router.push(deal.isBorrowed ? '/loans' : '/loans?dir=lent');
          },
        ),
        SoftButton(
          label: l.profileMessage,
          icon: LucideIcons.messageSquareText,
          expand: true,
          onTap: () => openPeerChat(context, deal.peerName, deal.title),
        ),
      ],
    );
  }
}

/// 5.23 · Değerlendir.
class RatePage extends StatefulWidget {
  const RatePage({super.key});

  @override
  State<RatePage> createState() => _RatePageState();
}

class _RatePageState extends State<RatePage> {
  final _text = TextEditingController();
  int _stars = 0;
  final Set<ReviewTag> _tags = {};
  bool _ready = false;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _prefill(Deal deal) {
    if (_ready) return;
    _ready = true;
    final r = deal.myReview;
    if (r == null) return;
    _stars = r.stars;
    _tags.addAll(r.tags);
    _text.text = r.text;
  }

  Future<void> _send(DealViewModel vm) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    await vm.rate(
      MyReview(stars: _stars, text: _text.text.trim(), tags: {..._tags}),
    );
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.rateSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<DealViewModel>();
    final deal = vm.deal;
    if (deal != null) _prefill(deal);
    final tags = [
      (ReviewTag.onTime, l.tagOnTime),
      (ReviewTag.careful, l.tagCareful),
      (ReviewTag.goodCommunication, l.tagGoodCommunication),
      (ReviewTag.clean, l.tagClean),
    ];
    return Scaffold(
      body: Column(
        children: [
          ProfileTopBar(title: l.rateAction, leading: TopBarLeading.close),
          Expanded(
            child: deal == null
                ? const ProfileLoading()
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                      vertical: AppSpacing.sm,
                    ),
                    children: [
                      Center(
                        child: PeerAvatar(
                          name: deal.peerFullName,
                          size: AppSizes.avatar + AppSpacing.lg,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        deal.peerFullName,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        deal.title,
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 1; i <= 5; i++)
                            Semantics(
                              button: true,
                              selected: i <= _stars,
                              label: l.rateStars(i),
                              child: InkWell(
                                key: Key('rate-star-$i'),
                                customBorder: const CircleBorder(),
                                onTap: () => setState(() => _stars = i),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xs),
                                  child: StarIcon(
                                    filled: i <= _stars,
                                    size: ProfileSizes.starPick,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final (tag, label) in tags) ...[
                              ProfileFilterChip(
                                label: label,
                                selected: _tags.contains(tag),
                                onTap: () => setState(
                                  () => _tags.contains(tag)
                                      ? _tags.remove(tag)
                                      : _tags.add(tag),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l.rateComment,
                        hint: l.rateCommentHint,
                        controller: _text,
                        maxLines: 3,
                      ),
                    ],
                  ),
          ),
          BottomActionBar(
            children: [
              PillPrimaryButton(
                buttonKey: const Key('rate-send'),
                label: l.send,
                icon: LucideIcons.send,
                expand: true,
                onTap: _stars == 0 || _sending || deal == null
                    ? null
                    : () => _send(vm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
