import '../../data/models/models.dart';
import 'text_search.dart';

/// Ana Sayfa araması: benzerlik puanı (0–1) ile, ilanın bütün bilgilerinde.
///
/// 1. Metinler [TextSearch.normalize] ile sadeleşir (küçük harf, ç→c, ı→i …).
/// 2. Sorgu ve ilan kelimelere bölünür.
/// 3. Her sorgu kelimesi için ilandaki en benzer kelime bulunur:
///    - kelime sorguyla başlıyorsa 1.0        ("kita" → "kitabi")
///    - sorgu kelimenin içinde geçiyorsa 0.9  ("kulak" → "kablosuzkulaklik")
///    - yoksa harf farkı (Levenshtein) oranı; kelimenin sorgu uzunluğundaki
///      başı ile de karşılaştırılır ki Türkçe ekler puanı düşürmesin
///      ("kitap" ↔ "kitab|i": 1 harf farkı → 1 − 1/5 = 0.80)
/// 4. Bu benzerlik, kelimenin geçtiği alanın ağırlığıyla çarpılır
///    (başlık 1.0, kategori/durum/veriliş 0.95, açıklama 0.90, yer/kişi 0.85).
/// 5. İlanın puanı, sorgu kelimelerinin puanlarının ortalamasıdır.
/// 6. Puanı [threshold] (%75) ve üstü olan ilanlar sonuçta görünür.
abstract final class FuzzySearch {
  /// Sonuçta görünmek için en düşük benzerlik (%75).
  static const double threshold = 0.75;

  /// Bu uzunluktan kısa sorgu kelimeleri yalnız kelime başıyla eşleşir
  /// ("ka" her şeye benzemesin).
  static const int minFuzzyLength = 3;

  static const double containsScore = 0.9;

  static const double wTitle = 1.0;
  static const double wAttribute = 0.95;
  static const double wDescription = 0.9;
  static const double wOther = 0.85;

  /// Arama eş anlamlıları (ekranda gösterilmez; TR + EN aranabilsin diye).
  static const Map<ListingCategory, String> _categoryWords = {
    ListingCategory.book: 'ders kitabı kitap book',
    ListingCategory.electronics: 'elektronik cihaz electronics',
    ListingCategory.dorm: 'yurt eşyası yurt ev dorm',
    ListingCategory.sports: 'spor sports',
    ListingCategory.other: 'diğer other',
  };
  static const Map<ListingCondition, String> _conditionWords = {
    ListingCondition.brandNew: 'yeni new',
    ListingCondition.lightlyUsed: 'az kullanılmış lightly used',
    ListingCondition.used: 'kullanılmış used',
  };
  static const Map<ListingMode, String> _modeWords = {
    ListingMode.lend: 'ödünç borrow lend',
    ListingMode.sell: 'satılık satın satış sell buy',
  };
  static const String _freeWords = 'ücretsiz bedava free';

  static List<String> _tokens(String text) => TextSearch.normalize(text)
      .split(RegExp(r'[^a-z0-9]+'))
      .where((t) => t.isNotEmpty)
      .toList();

  /// İki kelimenin harf farkı sayısı (ekleme, silme, değiştirme).
  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0);
      cur[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        final del = prev[j] + 1, ins = cur[j - 1] + 1, sub = prev[j - 1] + cost;
        cur[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  /// Sorgu kelimesi [q] ile ilan kelimesi [w] arasındaki benzerlik (0–1).
  static double similarity(String q, String w) {
    if (q.isEmpty || w.isEmpty) return 0;
    if (w.startsWith(q)) return 1;
    if (q.length < minFuzzyLength) return 0;
    if (w.contains(q)) return containsScore;
    final head = w.length > q.length ? w.substring(0, q.length) : w;
    final dHead = levenshtein(q, head);
    final dFull = levenshtein(q, w);
    final d = dHead < dFull ? dHead : dFull;
    final ratio = 1 - d / q.length;
    return ratio < 0 ? 0 : ratio;
  }

  /// İlanın aranabilir alanları ve ağırlıkları.
  static List<(List<String>, double)> _fields(Listing l) => [
    (_tokens(l.title), wTitle),
    (
      _tokens(
        [
          _categoryWords[l.category] ?? '',
          if (l.condition != null) _conditionWords[l.condition] ?? '',
          _modeWords[l.mode] ?? '',
          if (l.isFree) _freeWords,
        ].join(' '),
      ),
      wAttribute,
    ),
    (_tokens(l.description), wDescription),
    (_tokens('${l.pickupPlace} ${l.ownerName} ${l.communityShort}'), wOther),
  ];

  /// İlanın sorguya benzerlik puanı (0–1). Boş sorguda 1.
  static double score(String query, Listing l) {
    final qs = _tokens(query);
    if (qs.isEmpty) return 1;
    final fields = _fields(l);
    var total = 0.0;
    for (final q in qs) {
      var best = 0.0;
      for (final (words, weight) in fields) {
        for (final w in words) {
          final s = similarity(q, w) * weight;
          if (s > best) best = s;
        }
      }
      total += best;
    }
    return total / qs.length;
  }

  static bool matches(String query, Listing l) => score(query, l) >= threshold;
}
