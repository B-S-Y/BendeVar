import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/labels.dart';
import '../../../core/utils/voice_search.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_radio.dart';
import '../../../core/widgets/sheets.dart';
import '../../../core/widgets/small_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/models/models.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/viewmodel/auth_view_model.dart';
import '../../auth/viewmodel/community_view_model.dart';
import '../viewmodel/home_view_model.dart';

/// Sıralama seçeneğinin etiketi (Filtrele panelinin Sırala bölümünde).
String sortLabel(AppLocalizations l, ListingSort s) => switch (s) {
  ListingSort.newest => l.sortNewest,
  ListingSort.freeFirst => l.sortFreeFirst,
};

Future<void> _showSheet(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(child: builder(ctx)),
      ),
    ),
  );
}

/// Alt sayfa başlığı: tutamaç + başlık + kapat.
class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        const SheetHandle(),
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.title2.copyWith(color: c.textPrimary),
              ),
            ),
            AppIconButton(
              icon: LucideIcons.x,
              tooltip: l.close,
              color: c.textPrimary,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------- 2.05/2.06 · Sesli arama ----------

/// Dinler, duyduğunu canlı gösterir; anlaşılan metni döndürür (vazgeçilirse
/// null). Mikrofon izni ilk kullanımda Android tarafından sorulur.
Future<String?> showVoiceSheet(BuildContext context, VoiceSearch voice) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final localeId = Localizations.localeOf(context).languageCode == 'en'
      ? 'en_US'
      : 'tr_TR';
  final ok = await voice.init();
  if (!ok) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
    return null;
  }
  if (!context.mounted) return null;
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: _VoiceSheet(voice: voice, localeId: localeId),
      ),
    ),
  );
}

class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet({required this.voice, required this.localeId});
  final VoiceSearch voice;
  final String localeId;

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet> {
  String _text = '';
  bool _listening = true;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    setState(() {
      _text = '';
      _listening = true;
    });
    widget.voice.listen(
      localeId: widget.localeId,
      onText: (t) {
        if (mounted) setState(() => _text = t);
      },
      onDone: (t) {
        if (!mounted) return;
        final text = t.trim();
        if (text.isNotEmpty) {
          Navigator.pop(context, text);
        } else {
          setState(() => _listening = false);
        }
      },
    );
  }

  @override
  void dispose() {
    widget.voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(title: l.voiceSearch),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Container(
            width: AppSizes.statusCircle,
            height: AppSizes.statusCircle,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.infoBg, shape: BoxShape.circle),
            child: Container(
              width: AppSizes.avatarLg,
              height: AppSizes.avatarLg,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _listening ? c.primary : c.disabledBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.mic,
                size: AppSizes.navIcon,
                color: _listening ? c.onPrimary : c.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          _listening ? l.voiceListening : l.voiceNotHeard,
          textAlign: TextAlign.center,
          style: AppTypography.bodyStrong.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _text.isEmpty ? l.voiceHint : _text,
          textAlign: TextAlign.center,
          style: (_text.isEmpty ? AppTypography.body : AppTypography.title2)
              .copyWith(color: _text.isEmpty ? c.textSecondary : c.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (!_listening) ...[
          PrimaryButton(label: l.voiceRetry, onPressed: _start),
          const SizedBox(height: AppSpacing.md),
        ],
        SecondaryButton(
          label: l.cancel,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

// ---------- 2.12 · Sırala (Filtrele panelinin içinde) ----------

/// Filtrele panelindeki tek sıralama satırı: radyo + etiket.
class _SortOption extends StatelessWidget {
  const _SortOption({
    required this.sort,
    required this.selected,
    required this.onTap,
  });

  final ListingSort sort;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: Key('sort-${sort.name}'),
        borderRadius: AppRadius.buttonSmallR,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Row(
            children: [
              AppRadioDot(selected: selected),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  sortLabel(l, sort),
                  style:
                      (selected ? AppTypography.bodyStrong : AppTypography.body)
                          .copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 2.08 · Filtrele (kategori + ürün durumu + sıralama) ----------

/// Seçimler panelde tutulur, "Sonuçları göster" ile uygulanır; panel her
/// açılışta uygulanmış seçimlerle (sıralama dahil) başlar.
Future<void> showFilterSheet(BuildContext context) {
  final vm = context.read<HomeViewModel>();
  ListingCategory? category = vm.category;
  ListingCondition? condition = vm.condition;
  ListingSort sort = vm.sort;
  return _showSheet(
    context,
    (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final l = AppLocalizations.of(ctx);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetTitle(title: l.filterTitle),
            const SizedBox(height: AppSpacing.md),
            SectionLabel(l.filterCategoryLabel),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                // "Diğer" filtrede yok (kullanıcı isteği).
                for (final cat in ListingCategory.values.where(
                  (c) => c != ListingCategory.other,
                ))
                  CategoryChip(
                    label: Labels.category(l, cat),
                    selected: category == cat,
                    onTap: () =>
                        setState(() => category = category == cat ? null : cat),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionLabel(l.filterConditionLabel),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cond in ListingCondition.values)
                  CategoryChip(
                    label: Labels.condition(l, cond),
                    selected: condition == cond,
                    onTap: () => setState(
                      () => condition = condition == cond ? null : cond,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionLabel(l.sortTitle),
            const SizedBox(height: AppSpacing.xs),
            for (final s in ListingSort.values)
              _SortOption(
                sort: s,
                selected: sort == s,
                onTap: () => setState(() => sort = s),
              ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l.filterClear,
                    onPressed: () => setState(() {
                      category = null;
                      condition = null;
                      sort = ListingSort.newest;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: PrimaryButton(
                    key: const Key('filter-apply'),
                    label: l.filterShowResults(
                      vm.previewCount(category, condition),
                    ),
                    onPressed: () {
                      vm.setFilters(category: category, condition: condition);
                      vm.setSort(sort);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

// ---------- 2.04 · Topluluk seç ----------

Future<void> showCommunitySheet(BuildContext context) {
  final user = context.read<AuthViewModel>().user;
  final communities = context.read<CommunityViewModel>();
  if (user != null && !communities.loaded) communities.load(user);
  return _showSheet(context, (ctx) => const _CommunityList());
}

class _CommunityList extends StatelessWidget {
  const _CommunityList();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final vm = context.watch<HomeViewModel>();
    final mine = context.watch<CommunityViewModel>().mine;
    final school = context.read<AuthViewModel>().user?.community;

    // Figma 2.04: kısaltma kutusu (seçili: lacivert), ad, "üye · aktif ilan",
    // seçili satır açık mavi + onay işareti.
    Widget row({
      required String short,
      required String name,
      required String info,
      required bool selected,
      required VoidCallback onTap,
    }) => Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.infoBg : c.sheet,
        borderRadius: AppRadius.cardR,
        child: InkWell(
          borderRadius: AppRadius.cardR,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: AppSizes.tapTarget,
                  height: AppSizes.tapTarget,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? c.primary : c.disabledBg,
                    borderRadius: AppRadius.thumbR,
                  ),
                  child: Text(
                    short,
                    maxLines: 1,
                    style: AppTypography.captionStrong.copyWith(
                      color: selected ? c.onPrimary : c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTypography.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        info,
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    LucideIcons.check,
                    size: AppSizes.iconAppBar,
                    color: c.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    void choose(CommunityInfo? info) {
      if (info == null || info.isSchool) {
        vm.selectCommunity();
      } else {
        vm.selectCommunity(id: info.id, name: info.name);
      }
      Navigator.pop(context);
    }

    String infoLine(int members, int active) =>
        '${l.communityMembers(members)} · ${l.communityActiveListings(active)}';

    final schoolShort = school?.shortName ?? '';
    final rows = <Widget>[
      if (mine.isEmpty && school != null)
        row(
          short: schoolShort,
          name: school.name,
          info: l.communityActiveListings(vm.activeCountIn(schoolShort)),
          selected: vm.communityId == null,
          onTap: () => choose(null),
        )
      else
        for (final info in mine)
          row(
            short: info.isSchool ? schoolShort : info.initials,
            name: info.name,
            info: infoLine(
              info.memberCount,
              vm.activeCountIn(info.isSchool ? schoolShort : info.id),
            ),
            selected: info.isSchool
                ? vm.communityId == null
                : vm.communityId == info.id,
            onTap: () => choose(info),
          ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(title: l.communitySelectTitle),
        Text(
          l.communitySelectBody,
          style: AppTypography.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final r in rows) ...[r, const SizedBox(height: AppSpacing.xs)],
      ],
    );
  }
}
