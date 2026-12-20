import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/voice_search.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/home_view_model.dart';
import 'home_sheets.dart';

/// Ana Sayfa üst satırındaki açık arama: alan satır boyunca uzanır, klavye
/// açılır; sağdaki × aramayı kapatır (yazılan arama korunur). Alan doluyken
/// içinde temizle, boşken mikrofon durur.
class HeaderSearchField extends StatefulWidget {
  const HeaderSearchField({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<HeaderSearchField> createState() => _HeaderSearchFieldState();
}

class _HeaderSearchFieldState extends State<HeaderSearchField> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();
  final VoiceSearch _voice = SpeechVoiceSearch();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<HomeViewModel>().query,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _voiceSearch() async {
    final vm = context.read<HomeViewModel>();
    final text = await showVoiceSheet(context, _voice);
    if (text == null || !mounted) return;
    _controller.text = text;
    vm.setQuery(text);
  }

  void _clear() {
    _controller.clear();
    context.read<HomeViewModel>().setQuery('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            fieldKey: const Key('search-field'),
            controller: _controller,
            focusNode: _focus,
            hint: l.searchHint,
            prefixIcon: LucideIcons.search,
            textInputAction: TextInputAction.search,
            onChanged: vm.setQuery,
            suffix: vm.query.isEmpty
                ? AppIconButton(
                    key: const Key('voice-search'),
                    icon: LucideIcons.mic,
                    tooltip: l.voiceSearch,
                    size: AppSizes.iconRow,
                    onPressed: _voiceSearch,
                  )
                : AppIconButton(
                    key: const Key('search-clear'),
                    icon: LucideIcons.circleX,
                    tooltip: l.searchClear,
                    size: AppSizes.iconRow,
                    color: c.textSecondary,
                    onPressed: _clear,
                  ),
          ),
        ),
        AppIconButton(
          key: const Key('search-close'),
          icon: LucideIcons.x,
          tooltip: l.close,
          color: c.onAppBar,
          onPressed: widget.onClose,
        ),
      ],
    );
  }
}

/// Üst çubuktaki ikon düğmesi (arama, filtre). [count] > 0 ise sayılı rozet,
/// [dot] ise küçük nokta (arama süzüyor) gösterilir.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.count = 0,
    this.dot = false,
    this.markerKey,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int count;
  final bool dot;

  /// Rozet/nokta için test anahtarı.
  final Key? markerKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget? marker;
    if (count > 0) {
      marker = Container(
        key: markerKey,
        width: AppSizes.badge,
        height: AppSizes.badge,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.onAppBar, shape: BoxShape.circle),
        child: Text(
          count.toString(),
          style: AppTypography.captionStrong.copyWith(color: c.appBar),
        ),
      );
    } else if (dot) {
      marker = Container(
        key: markerKey,
        width: AppSizes.dot,
        height: AppSizes.dot,
        decoration: BoxDecoration(color: c.onAppBar, shape: BoxShape.circle),
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIconButton(
          icon: icon,
          tooltip: tooltip,
          color: c.onAppBar,
          onPressed: onPressed,
        ),
        if (marker != null)
          Positioned(
            top: AppSpacing.xs,
            right: AppSpacing.xs,
            child: IgnorePointer(child: marker),
          ),
      ],
    );
  }
}

/// Filtre düğmesindeki rozet: etkin filtreler + varsayılan dışı sıralama.
int headerFilterCount(HomeViewModel vm) =>
    vm.activeFilterCount + (vm.sort == ListingSort.newest ? 0 : 1);
