import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/home/viewmodel/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ana Sayfa / Favorilerim (2.xx) Firebase verisiyle: sahip kimliği (uid) ve
/// Firestore topluluk kimlikleri (`communityIds`).
void main() {
  group('Kendi kaydım: kimliğe göre', () {
    final repo = MockListingRepository();
    final mert = repo.current.firstWhere((l) => l.ownerName == 'Mert Y.');

    test('kimlik varsa ad değil kimlik karşılaştırılır', () {
      // Aynı kısa adlı başka kişi (Firebase'de olabilir): kendi kaydı sayılmaz.
      expect(
        isOwnListing(mert, userId: 'baska-uid', shortName: 'Mert Y.'),
        isFalse,
      );
      expect(
        isOwnListing(mert, userId: mert.ownerId, shortName: 'X'),
        isTrue,
      );
    });

    test('kimlik yoksa eski davranış: kısa ad', () {
      expect(isOwnListing(mert, shortName: 'Mert Y.'), isTrue);
      expect(isOwnListing(mert, userId: '', shortName: 'Mert Y.'), isTrue);
      expect(isOwnListing(mert), isFalse);
    });

    test('Ana Sayfa aynı adlı başka kişinin kaydını gizlemez', () {
      final home = HomeViewModel(MockListingRepository());
      final all = home.countOf(mert.kind);
      home.setCurrentUser('Mert Y.', id: 'baska-uid');
      expect(home.countOf(mert.kind), all);
      home.setCurrentUser('Mert Y.', id: mert.ownerId);
      expect(home.visible.any((l) => l.ownerId == mert.ownerId), isFalse);
      home.dispose();
    });
  });

  group('Topluluk seç: paylaşılan topluluklar', () {
    test('okul + kulübe paylaşılan kayıt kulüp seçilince de görünür', () async {
      final repo = MockListingRepository();
      final home = HomeViewModel(repo);
      final base = repo.current.firstWhere(
        (l) => l.kind == ListingKind.ilan && !l.isSold,
      );
      await repo.update(
        base.copyWith(
          communityShort: 'YTÜ',
          sharedCommunityIds: const ['yildiz', 'kamp'],
        ),
      );
      await Future<void>.delayed(Duration.zero);

      home.selectCommunity(id: 'kamp', name: 'Kamp Kulübü');
      expect(home.visible.map((l) => l.id), [base.id]);
      expect(home.activeCountIn('kamp'), 1);

      home.selectCommunity(id: 'satranc', name: 'Satranç');
      expect(home.visible, isEmpty);
      home.dispose();
    });

    test('listingInCommunity: birincil kısaltma ya da communityIds', () {
      final l = MockListingRepository().current.first.copyWith(
        communityShort: 'YTÜ',
        sharedCommunityIds: const ['yildiz', 'kamp'],
      );
      expect(listingInCommunity(l, 'YTÜ'), isTrue);
      expect(listingInCommunity(l, 'kamp'), isTrue);
      expect(listingInCommunity(l, 'satranc'), isFalse);
    });
  });
}
