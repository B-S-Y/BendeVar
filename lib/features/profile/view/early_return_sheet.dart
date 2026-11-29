import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/sheets.dart';
import '../../../data/models/profile_models.dart';
import '../../../l10n/app_localizations.dart';
import 'profile_widgets.dart';

/// 5.09 · Erken iade (alt sayfa). Gönderilince [onSend] çağrılır.
Future<void> showEarlyReturnSheet(
  BuildContext context, {
  required Deal deal,
  required List<String> points,
  required Future<void> Function(EarlyReturnRequest) onSend,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sent = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _EarlyReturnSheet(deal: deal, points: points, onSend: onSend),
  );
  if (sent == true) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.earlyReturnSentSnack)));
  }
}

class _EarlyReturnSheet extends StatefulWidget {
  const _EarlyReturnSheet({
    required this.deal,
    required this.points,
    required this.onSend,
  });

  final Deal deal;
  final List<String> points;
  final Future<void> Function(EarlyReturnRequest) onSend;

  @override
  State<_EarlyReturnSheet> createState() => _EarlyReturnSheetState();
}

class _EarlyReturnSheetState extends State<_EarlyReturnSheet> {
  /// Hazır zamanlar: bugün 17:00, yarın 12:00 (5.09).
  static const int _todayHour = 17;
  static const int _tomorrowHour = 12;

  late final DateTime _now = DateTime.now();
  late final List<DateTime> _slots = [
    DateTime(_now.year, _now.month, _now.day, _todayHour),
    DateTime(_now.year, _now.month, _now.day + 1, _tomorrowHour),
  ];
  DateTime? _custom;
  late DateTime _when = _slots.first;
  late String _place = widget.points.isEmpty
      ? widget.deal.place
      : widget.points.first;
  bool _sending = false;

  Future<void> _pickOther() async {
    final first = DateTime(_now.year, _now.month, _now.day);
    final date = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: widget.deal.dueAt.isAfter(first) ? widget.deal.dueAt : first,
      initialDate: first,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: _tomorrowHour, minute: 0),
    );
    if (time == null || !mounted) return;
    setState(() {
      _custom = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _when = _custom!;
    });
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    await widget.onSend(EarlyReturnRequest(at: _when, place: _place));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final places = {...widget.points, widget.deal.place}.toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.actionEarlyReturn,
                    style: AppTypography.title2.copyWith(color: c.textPrimary),
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.x,
                  tooltip: l.cancel,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const ItemThumb(size: AppSizes.avatar),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.deal.title,
                        style: AppTypography.bodySmall.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${widget.deal.peerName} · '
                        '${ProfileFormat.day(widget.deal.dueAt, locale)}',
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
            _Heading(icon: LucideIcons.clock, text: l.earlyReturnWhen),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final s in _slots)
                  ProfileFilterChip(
                    label: ProfileFormat.relativeSlot(l, s, _now, locale),
                    selected: _when == s,
                    onTap: () => setState(() => _when = s),
                  ),
                ProfileFilterChip(
                  label: _custom == null
                      ? l.earlyReturnOther
                      : ProfileFormat.relativeSlot(l, _custom!, _now, locale),
                  selected: _custom != null && _when == _custom,
                  onTap: _pickOther,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _Heading(icon: LucideIcons.mapPin, text: l.earlyReturnWhere),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final p in places)
                  ProfileFilterChip(
                    label: p,
                    selected: _place == p,
                    onTap: () => setState(() => _place = p),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            PillPrimaryButton(
              buttonKey: const Key('early-return-send'),
              label: l.send,
              icon: LucideIcons.send,
              expand: true,
              onTap: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.iconRow + 2, color: c.textPrimary),
          const SizedBox(width: AppSpacing.sm),
          Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
