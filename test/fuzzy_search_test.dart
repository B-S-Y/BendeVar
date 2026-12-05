import 'package:bende_var/core/utils/fuzzy_search.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/home/viewmodel/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Benzerlik', () {
    test('harf farkı sayısı', () {
      expect(FuzzySearch.levenshtein('kitap', 'kitab'), 1);
      expect(FuzzySearch.levenshtein('kitap', 'kitap'), 0);
      expect(FuzzySearch.levenshtein('', 'abc'), 3);
    });

    test('kelime başı 1, içinde geçen 0.9, Türkçe ek puanı düşürmez', () {
      expect(FuzzySearch.similarity('kita', 'kitabi'), 1);
      expect(FuzzySearch.similarity('ulak', 'kulaklik'), FuzzySearch.containsScore);
      expect(FuzzySearch.similarity('kitap', 'kitabi'), closeTo(0.8, 1e-9));
      expect(FuzzySearch.similarity('calculs', 'calculus'), greaterThan(0.75));
    });

    test('kısa sorgu yalnız kelime başıyla eşleşir', () {
      expect(FuzzySearch.similarity('ka', 'kamp'), 1);
      expect(FuzzySearch.similarity('ka', 'yaka'), 0);
    });
  });

  group('İlan araması (%75 eşik)', () {
    final repo = MockListingRepository();
    Listing byTitle(String t) => repo.current.firstWhere((l) => l.title == t);

    test('"kitap" → Calculus ders kitabı', () {
      expect(FuzzySearch.matches('kitap', byTitle('Calculus ders kitabı')), isTrue);
    });

    test('yazım hatası tolere edilir', () {
      expect(FuzzySearch.matches('calculs', byTitle('Calculus ders kitabı')), isTrue);
      expect(FuzzySearch.matches('hesap makinasi', repo.byId('l1')!), isTrue);
    });

    test('ilgisiz kelime eşleşmez', () {
      expect(FuzzySearch.matches('buzdolabı', repo.byId('l1')!), isFalse);
    });

    test('açıklama ve veriliş şekli de aranır', () {
      final l1 = repo.byId('l1')!;
      if (l1.mode == ListingMode.lend) {
        expect(FuzzySearch.matches('ödünç', l1), isTrue);
      }
      final firstWord = l1.description.split(' ').first;
      if (firstWord.length >= 3) {
        expect(FuzzySearch.matches(firstWord, l1), isTrue);
      }
    });
  });

  test('Ana Sayfa: "kitap" araması kitapları getirir', () {
    final vm = HomeViewModel(MockListingRepository());
    vm.setQuery('kitap');
    expect(vm.visible, isNotEmpty);
    expect(
      vm.visible.any((l) => l.title == 'Calculus ders kitabı'),
      isTrue,
    );
    vm.dispose();
  });
}
