import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';
import 'text_search.dart';

/// İlan görseli yerine başlıktan seçilen simge. Ücretsiz, internetsiz, yeni
/// paket yok. Önce başlıktaki anahtar kelimeye bakılır (ilk eşleşen kazanır,
/// bu yüzden özel olanlar önce), bulunamazsa kategorinin simgesi gelir.
///
/// Anahtarlar [TextSearch.normalize] biçimindedir (küçük harf, Türkçe
/// karakterler ASCII). Boşluklu anahtar başlıkta aynen aranır; tek kelimelik
/// anahtar bir kelimenin başında aranır. 4 harf ve daha kısa anahtarlarda
/// kelimenin en fazla 2 harf eki olabilir ("top" → "topu" evet, "topluluk"
/// hayır).
const List<(List<String>, IconData)> _rules = [
  (['hesap makinesi', 'hesap makinasi'], LucideIcons.calculator),
  (['fotograf makinesi', 'kamera'], LucideIcons.camera),
  (['su isiticisi', 'isitici', 'kettle', 'kahve', 'termos'], LucideIcons.coffee),
  (['sandalye', 'koltuk', 'tabure'], LucideIcons.armchair),
  (['bisiklet', 'kask', 'scooter', 'paten'], LucideIcons.bike),
  (['yoga', 'dambil', 'agirlik', 'fitness'], LucideIcons.dumbbell),
  (
    ['top', 'basketbol', 'futbol', 'voleybol', 'tenis', 'raket'],
    LucideIcons.volleyball,
  ),
  (['cadir', 'kamp'], LucideIcons.tent),
  (['arduino', 'lehim', 'devre', 'raspberry', 'multimetre'], LucideIcons.cpu),
  (['laptop', 'bilgisayar', 'notebook', 'macbook'], LucideIcons.laptop),
  (['telefon', 'iphone', 'tablet'], LucideIcons.smartphone),
  (['kulaklik'], LucideIcons.headphones),
  (['klavye'], LucideIcons.keyboard),
  (['mouse'], LucideIcons.mouse),
  (['monitor', 'ekran'], LucideIcons.monitor),
  (['yazici'], LucideIcons.printer),
  (['oyun', 'konsol', 'playstation', 'xbox'], LucideIcons.gamepad2),
  (['gitar', 'ukulele'], LucideIcons.guitar),
  (['kablo', 'uzatma', 'sarj', 'priz', 'adaptor'], LucideIcons.plug),
  (['lamba', 'abajur'], LucideIcons.lamp),
  (['saat'], LucideIcons.watch),
  (['semsiye'], LucideIcons.umbrella),
  (
    ['tisort', 'mont', 'ceket', 'kazak', 'onluk', 'onlug', 'kiyafet', 'gomlek'],
    LucideIcons.shirt,
  ),
  (['yastik', 'yorgan', 'nevresim', 'battaniye', 'yatak'], LucideIcons.bed),
  (['tencere', 'tava', 'tabak', 'catal', 'mutfak'], LucideIcons.utensils),
  (['laboratuvar', 'deney'], LucideIcons.flaskConical),
  (['cetvel', 'gonye', 'pergel'], LucideIcons.ruler),
  (['makas'], LucideIcons.scissors),
  (['tornavida', 'matkap', 'alet'], LucideIcons.wrench),
  (['kalem'], LucideIcons.pencil),
  (['canta'], LucideIcons.backpack),
  (
    ['kitap', 'kitabi', 'roman', 'defter', 'calculus', 'sozluk', 'cilt'],
    LucideIcons.bookOpen,
  ),
];

/// Kısa anahtarlarda izin verilen en uzun ek ("top" + "u").
const int _shortKeyLength = 4;
const int _maxSuffix = 2;

bool _wordMatches(String word, String key) {
  if (!word.startsWith(key)) return false;
  return key.length > _shortKeyLength || word.length - key.length <= _maxSuffix;
}

/// Kategoriye göre yedek simge.
IconData categoryIcon(ListingCategory c) => switch (c) {
  ListingCategory.book => LucideIcons.bookOpen,
  ListingCategory.electronics => LucideIcons.cpu,
  ListingCategory.dorm => LucideIcons.lamp,
  ListingCategory.sports => LucideIcons.dumbbell,
  ListingCategory.other => LucideIcons.package,
};

/// Başlıktan simge; eşleşme yoksa [category]'nin simgesi.
IconData iconForTitle(String title, ListingCategory category) {
  final text = TextSearch.normalize(title);
  final words = text
      .split(RegExp(r'[^a-z0-9]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  for (final (keys, icon) in _rules) {
    for (final key in keys) {
      final hit = key.contains(' ')
          ? text.contains(key)
          : words.any((w) => _wordMatches(w, key));
      if (hit) return icon;
    }
  }
  return categoryIcon(category);
}

/// Kart ve detaydaki görsel kutusunun simgesi.
IconData listingIcon(Listing l) => iconForTitle(l.title, l.category);
