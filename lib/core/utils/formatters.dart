import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Tarih, saat ve para biçimleri seçili dile göre `intl` ile yapılır.
class Formatters {
  const Formatters._();

  /// Türkçede "150 ₺" (Figma), diğer dillerde "₺150".
  static String money(double amount, String locale) {
    final digits = amount % 1 == 0 ? 0 : 2;
    if (locale == 'tr') {
      final n = NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: digits,
      ).format(amount);
      return '$n ₺';
    }
    return NumberFormat.currency(
      locale: locale,
      symbol: '₺',
      decimalDigits: digits,
    ).format(amount).replaceAll(' ', ' ');
  }

  /// 10 Kas
  static String dayMonth(DateTime d, String locale) =>
      DateFormat('d MMM', locale).format(d);

  /// Aynı ay ise "10–24 Kas", değilse "28 Kas – 3 Ara".
  static String dayRange(DateTime a, DateTime b, String locale) {
    if (a.year == b.year && a.month == b.month) {
      return '${a.day}–${dayMonth(b, locale)}';
    }
    return '${dayMonth(a, locale)} – ${dayMonth(b, locale)}';
  }

  /// 14:20
  static String time(DateTime d, String locale) =>
      DateFormat.Hm(locale).format(d);

  /// Cuma / Friday
  static String weekdayLong(DateTime d, String locale) =>
      DateFormat('EEEE', locale).format(d);

  /// 4,8
  static String decimal(double v, String locale) =>
      NumberFormat('0.0', locale).format(v);

  /// %96 / 96%
  static String percent(int v, String locale) =>
      NumberFormat.percentPattern(locale).format(v / 100);

  /// Pzt / Mon
  static String weekdayShort(DateTime d, String locale) =>
      DateFormat('E', locale).format(d);

  /// "2 sa önce", "Dün", "2 gün önce"
  static String relative(AppLocalizations l, DateTime d, DateTime now) {
    final diff = now.difference(d);
    if (diff.inMinutes < 1) return l.timeNow;
    if (diff.inMinutes < 60) return l.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l.timeHoursAgo(diff.inHours);
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(d.year, d.month, d.day)).inDays;
    if (days <= 1) return l.timeYesterday;
    return l.timeDaysAgo(days);
  }

  /// Favoriye eklenme: "bugün", "dün", "2 gün önce", "1 hf" (2.19).
  static String saved(AppLocalizations l, DateTime d, DateTime now) {
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(d.year, d.month, d.day)).inDays;
    if (days <= 0) return l.savedToday;
    if (days == 1) return l.savedYesterday;
    if (days < 7) return l.timeDaysAgo(days);
    return l.savedWeeksAgo(days ~/ 7);
  }

  /// Sohbet listesi zamanı: bugünse saat, bu hafta ise gün adı, değilse "Dün"/tarih.
  static String chatTime(
    AppLocalizations l,
    DateTime d,
    DateTime now,
    String locale,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final days = today.difference(day).inDays;
    if (days <= 0) return time(d, locale);
    if (days == 1) return l.timeYesterday;
    if (days < 7) return weekdayShort(d, locale);
    return dayMonth(d, locale);
  }

  /// Bildirim zamanı, gün + saat: "14:20", "Dün 14:20", "Sal 14:20",
  /// "10 Ara 14:20".
  static String dayTime(
    AppLocalizations l,
    DateTime d,
    DateTime now,
    String locale,
  ) {
    final days = _daysBetween(d, now);
    final hm = time(d, locale);
    if (days <= 0) return hm;
    if (days == 1) return '${l.timeYesterday} $hm';
    if (days < 7) return '${weekdayShort(d, locale)} $hm';
    return '${dayMonth(d, locale)} $hm';
  }

  /// Sohbette gün ayracı: "Bugün", "Dün", "Cuma", "10 Ara".
  static String dayLabel(
    AppLocalizations l,
    DateTime d,
    DateTime now,
    String locale,
  ) {
    final days = _daysBetween(d, now);
    if (days <= 0) return l.sectionToday;
    if (days == 1) return l.timeYesterday;
    if (days < 7) return weekdayLong(d, locale);
    return dayMonth(d, locale);
  }

  /// İki tarih arasındaki takvim günü farkı (saat önemsiz).
  static int _daysBetween(DateTime d, DateTime now) => DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(d.year, d.month, d.day)).inDays;

  /// Aynı takvim günü mü?
  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
