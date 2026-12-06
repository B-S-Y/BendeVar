import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_mappers.dart';

/// İlan ve ihtiyaç belgeleri ↔ model dönüşümleri (3.xx). Saf fonksiyonlar:
/// Firebase'e bağlanmaz, testle denenir. Alan adları şemadaki gibi.

/// Firestore yolları (ilanlar).
abstract final class ListingPaths {
  static const String listings = 'listings';
  static const String responses = 'responses';
  static const String favorites = 'favorites';
}

/// `listings.status` değerleri.
abstract final class ListingStatus {
  static const String active = 'active';
  static const String unpublished = 'unpublished';
  static const String sold = 'sold';
  static const String closed = 'closed';

  /// Ana Sayfa ve Favorilerim'in gördüğü durumlar (satılan ilan favoride kalır).
  static const List<String> visible = [active, sold];
}

/// Ana Sayfa'da görünecek mi? (yayından kaldırılan ve kapanan görünmez).
bool isVisibleStatus(Object? status) => ListingStatus.visible.contains(status);

/// Belgeyi okuyan kişinin bildiği favori durumu.
class FavoriteMark {
  const FavoriteMark(this.at);

  /// Favoriye eklenme anı.
  final DateTime? at;
}

/// [Listing] → belge alanları. Yazan kişi [ownerId]; [communityIds] ilanın
/// paylaşıldığı topluluklar (boş olmamalı, yoksa ilan kimseye görünmez).
///
/// Fotoğraf: Storage yok; [Listing.photos] küçültülmüş `data:image/jpeg;base64`
/// dizileri olarak `photos` alanına yazılır (repository çevirir). `photoCount`
/// eski belgeler ve sayı gösterimi için kalır.
Map<String, Object?> listingToMap(
  Listing l, {
  required String ownerId,
  required List<String> communityIds,
  String status = ListingStatus.active,
  bool create = false,
}) => {
  'kind': l.kind.name,
  'title': l.title,
  'description': l.description,
  'category': l.category.name,
  'mode': l.mode.name,
  'condition': l.condition?.name,
  'price': l.isFree ? null : l.price,
  'priceUnit': l.isFree ? null : l.priceUnit?.name,
  'availableFrom': _stamp(l.availableFrom),
  'availableTo': _stamp(l.availableTo),
  'urgency': l.urgency?.name,
  'maxLoanDays': l.maxLoanDays,
  'pickupPlace': l.pickupPlace,
  'photos': l.photos,
  'photoCount': l.photos.length,
  'ownerId': ownerId,
  'ownerName': l.ownerName,
  'communityIds': communityIds,
  'communityShort': l.communityShort,
  'status': status,
  // Oluşturmada sunucu saati; düzenlemede ilk yayın anı korunur (yazılmaz).
  if (create) 'postedAt': FieldValue.serverTimestamp(),
  if (create) 'favoriteCount': 0,
};

Timestamp? _stamp(DateTime? d) => d == null ? null : Timestamp.fromDate(d);

/// Belge → [Listing]. [mark] bu kullanıcının favori kaydı (yoksa favori değil).
/// Fotoğraflar belgedeki `photos` dizisinden gelir; dizi yoksa (eski belge)
/// `photoCount` kadar boş yer tutucu.
Listing listingFromMap(
  String id,
  Map<String, dynamic> d, {
  FavoriteMark? mark,
}) {
  final raw = d['photos'];
  final photos = raw is List
      ? [for (final p in raw) if (p is String) p]
      : List<String>.filled((d['photoCount'] as num?)?.toInt() ?? 0, '');
  final status = d['status'];
  return Listing(
    id: id,
    kind: enumByName(ListingKind.values, d['kind'], ListingKind.ilan),
    title: (d['title'] as String?) ?? '',
    description: (d['description'] as String?) ?? '',
    category: enumByName(
      ListingCategory.values,
      d['category'],
      ListingCategory.other,
    ),
    mode: enumByName(ListingMode.values, d['mode'], ListingMode.lend),
    condition: d['condition'] == null
        ? null
        : enumByName(
            ListingCondition.values,
            d['condition'],
            ListingCondition.used,
          ),
    price: (d['price'] as num?)?.toDouble(),
    priceUnit: d['priceUnit'] == null
        ? null
        : enumByName(PriceUnit.values, d['priceUnit'], PriceUnit.daily),
    availableFrom: dateOf(d['availableFrom']),
    availableTo: dateOf(d['availableTo']),
    urgency: d['urgency'] == null
        ? null
        : enumByName(Urgency.values, d['urgency'], Urgency.flexible),
    maxLoanDays: (d['maxLoanDays'] as num?)?.toInt(),
    pickupPlace: (d['pickupPlace'] as String?) ?? '',
    photos: photos,
    ownerId: (d['ownerId'] as String?) ?? '',
    ownerName: (d['ownerName'] as String?) ?? '',
    sharedCommunityIds: List<String>.from(
      (d['communityIds'] as List?) ?? const [],
    ),
    communityShort: (d['communityShort'] as String?) ?? '',
    postedAt: dateOf(d['postedAt']) ?? DateTime.now(),
    soldAt: status == ListingStatus.sold ? dateOf(d['soldAt']) : null,
    favoriteCount: (d['favoriteCount'] as num?)?.toInt() ?? 0,
    isFavorite: mark != null,
    favoritedAt: mark?.at,
  );
}

/// `listings/{id}/responses/{rid}` → [ListingResponse] (3.14 / 3.15).
ListingResponse responseFromMap(String id, Map<String, dynamic> d) =>
    ListingResponse(
      id: id,
      name: (d['responderName'] as String?) ?? '',
      text: (d['text'] as String?) ?? '',
      at: dateOf(d['createdAt']) ?? DateTime.now(),
    );

/// Kullanıcının ilanları görebileceği topluluklar: Firestore `whereIn` ve
/// `arrayContainsAny` en çok 30 değer alır.
const int kMaxCommunityQuery = 30;

/// İlan hangi topluluklara yazılır? Formdan seçilenler; boşsa kullanıcının
/// bütün toplulukları değil, ilk (okul) topluluğu.
List<String> communityIdsForListing(
  List<String> shared,
  List<String> myCommunityIds,
) {
  final mine = myCommunityIds.toSet();
  final chosen = shared.where(mine.contains).toList();
  if (chosen.isNotEmpty) return chosen;
  return myCommunityIds.isEmpty ? const [] : [myCommunityIds.first];
}
