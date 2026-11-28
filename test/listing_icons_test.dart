import 'package:bende_var/core/utils/listing_icons.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  group('Başlıktan ilan simgesi', () {
    test('örnek ilanlar doğru simgeyi alır', () {
      expect(
        iconForTitle('Casio fx-991EX hesap makinesi', ListingCategory.electronics),
        LucideIcons.calculator,
      );
      expect(
        iconForTitle('Calculus ders kitabı', ListingCategory.book),
        LucideIcons.bookOpen,
      );
      expect(
        iconForTitle('Yoga matı', ListingCategory.sports),
        LucideIcons.dumbbell,
      );
      expect(
        iconForTitle('Uzatma kablosu', ListingCategory.dorm),
        LucideIcons.plug,
      );
      expect(
        iconForTitle('Arduino başlangıç seti', ListingCategory.electronics),
        LucideIcons.cpu,
      );
      expect(
        iconForTitle('Basketbol topu', ListingCategory.sports),
        LucideIcons.volleyball,
      );
      expect(
        iconForTitle('Bisiklet kaskı', ListingCategory.sports),
        LucideIcons.bike,
      );
      expect(
        iconForTitle('Su ısıtıcısı', ListingCategory.dorm),
        LucideIcons.coffee,
      );
    });

    test('özel kural genelden önce gelir', () {
      // "kamp" çadır değil; "sandalye" kuralı önce.
      expect(
        iconForTitle('Kamp sandalyesi', ListingCategory.sports),
        LucideIcons.armchair,
      );
    });

    test('büyük harf ve Türkçe karakter fark etmez', () {
      expect(iconForTitle('ÇADIR', ListingCategory.other), LucideIcons.tent);
      expect(
        iconForTitle('KULAKLIK', ListingCategory.other),
        LucideIcons.headphones,
      );
    });

    test('kısa anahtar uzun kelimenin içinde eşleşmez', () {
      // "top" → "topluluk" eşleşmemeli; kategori simgesine düşer.
      expect(
        iconForTitle('Topluluk afişi', ListingCategory.other),
        LucideIcons.package,
      );
    });

    test('eşleşme yoksa kategori simgesi', () {
      expect(
        iconForTitle('Projeksiyon cihazı', ListingCategory.electronics),
        categoryIcon(ListingCategory.electronics),
      );
    });
  });
}
