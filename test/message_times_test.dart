import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bende_var/core/utils/formatters.dart';
import 'package:bende_var/l10n/app_localizations.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  final l = lookupAppLocalizations(const Locale('tr'));
  // 21 Aralık 2026 Pazartesi, 20:00.
  final now = DateTime(2026, 12, 21, 20);

  test('bildirim zamanı gün + saat', () {
    expect(Formatters.dayTime(l, DateTime(2026, 12, 21, 9, 5), now, 'tr'),
        '09:05');
    expect(Formatters.dayTime(l, DateTime(2026, 12, 20, 21, 59), now, 'tr'),
        'Dün 21:59');
    expect(Formatters.dayTime(l, DateTime(2026, 12, 18, 14, 20), now, 'tr'),
        'Cum 14:20');
    expect(Formatters.dayTime(l, DateTime(2026, 12, 10, 8, 0), now, 'tr'),
        '10 Ara 08:00');
  });

  test('sohbet gün ayracı', () {
    expect(Formatters.dayLabel(l, DateTime(2026, 12, 21, 1), now, 'tr'),
        'Bugün');
    expect(Formatters.dayLabel(l, DateTime(2026, 12, 20, 23), now, 'tr'),
        'Dün');
    expect(Formatters.dayLabel(l, DateTime(2026, 12, 18, 12), now, 'tr'),
        'Cuma');
    expect(Formatters.dayLabel(l, DateTime(2026, 12, 10, 12), now, 'tr'),
        '10 Ara');
  });

  test('aynı gün', () {
    expect(Formatters.sameDay(DateTime(2026, 12, 21, 1),
        DateTime(2026, 12, 21, 23)), isTrue);
    expect(Formatters.sameDay(DateTime(2026, 12, 20, 23, 59),
        DateTime(2026, 12, 21)), isFalse);
  });
}
