import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';
import 'app_buttons.dart';
import 'sheets.dart';

/// 3.05 · Tarih seç: başlangıç/bitiş kutuları, ay takvimi ve "Tarihleri kaydet".
/// Geçmiş günler seçilemez. Seçilen aralığı döndürür; kapatılırsa null.
Future<DateTimeRange?> showDateRangeSheet(
  BuildContext context, {
  DateTime? start,
  DateTime? end,
  DateTime? today,
}) {
  return showModalBottomSheet<DateTimeRange>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => DateRangeSheet(start: start, end: end, today: today),
  );
}

class DateRangeSheet extends StatefulWidget {
  const DateRangeSheet({super.key, this.start, this.end, this.today});

  final DateTime? start;
  final DateTime? end;

  /// Test için sabit "bugün".
  final DateTime? today;

  @override
  State<DateRangeSheet> createState() => _DateRangeSheetState();
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class _DateRangeSheetState extends State<DateRangeSheet> {
  late final DateTime _today = _day(widget.today ?? DateTime.now());
  late DateTime _month = DateTime(
    (widget.start ?? _today).year,
    (widget.start ?? _today).month,
  );
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    _start = widget.start == null ? null : _day(widget.start!);
    _end = widget.end == null ? null : _day(widget.end!);
  }

  void _tap(DateTime d) {
    setState(() {
      if (_start == null || _end != null) {
        _start = d;
        _end = null;
      } else if (d.isBefore(_start!)) {
        _start = d;
      } else {
        _end = d;
      }
    });
  }

  void _shiftMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  bool get _canGoBack => DateTime(
    _month.year,
    _month.month,
  ).isAfter(DateTime(_today.year, _today.month));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final weekdays = l.weekdaysShort.split(',');
    final first = DateTime(_month.year, _month.month);
    final offset = first.weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((offset + daysInMonth) / 7).ceil();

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.dateSheetTitle,
                    style: AppTypography.title2.copyWith(color: c.textPrimary),
                  ),
                ),
                AppIconButton(
                  key: const Key('date-sheet-close'),
                  icon: LucideIcons.x,
                  tooltip: l.close,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _EndBox(
                    label: l.dateStart,
                    value: _start,
                    active: _start == null || _end != null,
                    locale: locale,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _EndBox(
                    label: l.dateEnd,
                    value: _end,
                    active: _start != null && _end == null,
                    locale: locale,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                AppIconButton(
                  key: const Key('date-prev'),
                  icon: LucideIcons.chevronLeft,
                  tooltip: l.datePrevMonth,
                  color: _canGoBack ? c.textPrimary : c.silver,
                  onPressed: _canGoBack ? () => _shiftMonth(-1) : null,
                ),
                Expanded(
                  child: Text(
                    DateFormat('LLLL y', locale).format(_month),
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyStrong.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
                AppIconButton(
                  key: const Key('date-next'),
                  icon: LucideIcons.chevronRight,
                  tooltip: l.dateNextMonth,
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
            Row(
              children: [
                for (final w in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: AppTypography.label.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            for (var r = 0; r < rows; r++)
              Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _cell(r * 7 + col - offset + 1, daysInMonth),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              key: const Key('date-save'),
              label: l.dateSave,
              onPressed: _start == null
                  ? null
                  : () => Navigator.pop(
                      context,
                      DateTimeRange(start: _start!, end: _end ?? _start!),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(int dayNumber, int daysInMonth) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: AppSizes.tapTarget);
    }
    final c = context.colors;
    final d = DateTime(_month.year, _month.month, dayNumber);
    final disabled = d.isBefore(_today);
    final isStart = _start != null && d == _start;
    final isEnd = _end != null && d == _end;
    final inRange =
        _start != null &&
        _end != null &&
        d.isAfter(_start!) &&
        d.isBefore(_end!);
    final selected = isStart || isEnd;
    final fg = selected
        ? c.onPrimary
        : disabled
        ? c.silver
        : c.textPrimary;

    return Semantics(
      button: !disabled,
      selected: selected,
      label: '$dayNumber',
      child: GestureDetector(
        key: Key('day-$dayNumber'),
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : () => _tap(d),
        child: Container(
          height: AppSizes.tapTarget,
          alignment: Alignment.center,
          color:
              inRange ||
                  (selected && _start != null && _end != null && _start != _end)
              ? c.infoBg
              : null,
          child: Container(
            width: AppSizes.tapTarget - AppSpacing.xs,
            height: AppSizes.tapTarget - AppSpacing.xs,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? c.primary : null,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$dayNumber',
              style: AppTypography.bodyStrong.copyWith(color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _EndBox extends StatelessWidget {
  const _EndBox({
    required this.label,
    required this.value,
    required this.active,
    required this.locale,
  });

  final String label;
  final DateTime? value;
  final bool active;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: AppRadius.fieldR,
        border: Border.all(
          color: active ? c.accent : c.fieldBorder,
          width: active ? AppSizes.focusRing : AppSizes.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(color: c.textSecondary),
          ),
          Text(
            value == null ? '—' : Formatters.dayMonth(value!, locale),
            style: AppTypography.bodyStrong.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
