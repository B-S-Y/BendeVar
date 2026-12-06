import 'package:bende_var/data/firebase/firebase_listing_mappers.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Listing _listing({
  ListingKind kind = ListingKind.ilan,
  double? price = 25,
  List<String> photos = const ['/a.jpg', '/b.jpg'],
}) => Listing(
  id: 'l1',
  kind: kind,
  title: 'Casio fx-991EX hesap makinesi',
  category: ListingCategory.electronics,
  mode: ListingMode.lend,
  ownerName: 'Mert Y.',
  ownerId: 'u-mert',
  postedAt: DateTime(2026, 12, 1),
  condition: kind == ListingKind.ilan ? ListingCondition.lightlyUsed : null,
  price: price,
  priceUnit: price == null ? null : PriceUnit.daily,
  urgency: kind == ListingKind.ihtiyac ? Urgency.thisWeek : null,
  maxLoanDays: 7,
  pickupPlace: 'Kütüphane girişi',
  photos: photos,
  communityShort: 'YTÜ',
);

void main() {
  group('listingToMap', () {
    test('alan adları şemadaki gibi, fotoğraf yolu yazılmaz', () {
      final m = listingToMap(
        _listing(),
        ownerId: 'u1',
        communityIds: ['c1'],
        create: true,
      );
      expect(m['kind'], 'ilan');
      expect(m['mode'], 'lend');
      expect(m['category'], 'electronics');
      expect(m['ownerId'], 'u1');
      expect(m['communityIds'], ['c1']);
      expect(m['status'], ListingStatus.active);
      expect(m['photoCount'], 2);
      expect(m['photos'], isA<List<String>>());
      expect(m['favoriteCount'], 0);
      expect(m.containsKey('postedAt'), isTrue);
    });

    test('düzenlemede postedAt ve favoriteCount yazılmaz', () {
      final m = listingToMap(_listing(), ownerId: 'u1', communityIds: ['c1']);
      expect(m.containsKey('postedAt'), isFalse);
      expect(m.containsKey('favoriteCount'), isFalse);
    });

    test('ücretsizde fiyat ve birim null', () {
      final m = listingToMap(
        _listing(price: null),
        ownerId: 'u1',
        communityIds: ['c1'],
      );
      expect(m['price'], isNull);
      expect(m['priceUnit'], isNull);
    });
  });

  group('listingFromMap', () {
    final data = <String, dynamic>{
      'kind': 'ihtiyac',
      'title': 'Uzatma kablosu',
      'category': 'dorm',
      'mode': 'lend',
      'urgency': 'urgent',
      'ownerId': 'u2',
      'ownerName': 'Elif Y.',
      'communityIds': ['c1', 'c2'],
      'communityShort': 'YTÜ',
      'status': 'active',
      'photoCount': 2,
      'favoriteCount': 3,
      'postedAt': Timestamp.fromDate(DateTime(2026, 12, 2)),
    };

    test('alanları okur', () {
      final l = listingFromMap('x', data);
      expect(l.kind, ListingKind.ihtiyac);
      expect(l.urgency, Urgency.urgent);
      expect(l.ownerId, 'u2');
      expect(l.sharedCommunityIds, ['c1', 'c2']);
      expect(l.favoriteCount, 3);
      expect(l.postedAt, DateTime(2026, 12, 2));
      expect(l.isFavorite, isFalse);
      expect(l.photos, ['', '']);
    });

    test('favori işareti ve eklenme anı birleşir', () {
      final at = DateTime(2026, 12, 3);
      final l = listingFromMap('x', data, mark: FavoriteMark(at));
      expect(l.isFavorite, isTrue);
      expect(l.favoritedAt, at);
    });

    test('fotoğraflar belgedeki photos dizisinden gelir', () {
      final l = listingFromMap('x', {...data, 'photos': ['data:a', 'data:b']});
      expect(l.photos, ['data:a', 'data:b']);
    });

    test('photos yoksa (eski belge) photoCount kadar yer tutucu', () {
      expect(listingFromMap('x', data).photos, ['', '']);
    });

    test('bilinmeyen sayı ve eksik alan çökmez', () {
      final l = listingFromMap('x', {'kind': 'bilinmiyor'});
      expect(l.kind, ListingKind.ilan);
      expect(l.title, '');
      expect(l.photos, isEmpty);
    });
  });

  group('durum ve topluluk', () {
    test('yalnızca active ve sold görünür', () {
      expect(isVisibleStatus('active'), isTrue);
      expect(isVisibleStatus('sold'), isTrue);
      expect(isVisibleStatus('unpublished'), isFalse);
      expect(isVisibleStatus('closed'), isFalse);
      expect(isVisibleStatus(null), isFalse);
    });

    test('ilan yalnızca üyesi olunan topluluklara yazılır', () {
      expect(communityIdsForListing(['c2', 'zzz'], ['c1', 'c2']), ['c2']);
    });

    test('seçim yoksa ilk (okul) topluluk', () {
      expect(communityIdsForListing([], ['c1', 'c2']), ['c1']);
      expect(communityIdsForListing(['zzz'], ['c1']), ['c1']);
    });

    test('topluluğu olmayan kullanıcıda boş', () {
      expect(communityIdsForListing(['c1'], []), isEmpty);
    });
  });

  test('yanıt belgesi okunur', () {
    final r = responseFromMap('r1', {
      'responderName': 'Elif Y.',
      'text': 'Bende var',
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 4)),
    });
    expect(r.name, 'Elif Y.');
    expect(r.text, 'Bende var');
    expect(r.at, DateTime(2026, 12, 4));
  });
}
