import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/utils/fuzzy_search.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// 2.12 · Sıralama seçenekleri: En yeni, Ücretsizler önce.
enum ListingSort { newest, freeFirst }

/// Ana Sayfa (2.01) ve Favorilerim (2.19) için ortak ViewModel.
/// Topluluk seçimi ve favori durumu iki ekranda aynıdır.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repo) {
    _all = _repo.current;
    _sub = _repo.watchListings().listen((items) {
      _all = items;
      notifyListeners();
    });
  }

  final ListingRepository _repo;
  StreamSubscription<List<Listing>>? _sub;

  List<Listing> _all = const [];
  ListingKind _kind = ListingKind.ilan;
  ListingKind _favoritesKind = ListingKind.ilan;
  ListingCategory? _category;
  ListingCondition? _condition;
  String _query = '';
  ListingSort _sort = ListingSort.newest;

  /// null = kullanıcının okul topluluğu (varsayılan).
  String? _communityId;
  String? _communityName;

  ListingKind get kind => _kind;
  ListingKind get favoritesKind => _favoritesKind;
  ListingCategory? get category => _category;
  ListingCondition? get condition => _condition;
  String get query => _query;
  ListingSort get sort => _sort;
  String? get communityId => _communityId;

  /// Seçili topluluğun adı; null ise okul topluluğu gösterilir.
  String? get communityName => _communityName;

  /// Filtre düğmesindeki rozet: etkin filtre sayısı.
  int get activeFilterCount =>
      (_category == null ? 0 : 1) + (_condition == null ? 0 : 1);

  /// Giriş yapan kullanıcı: kendi ilan/ihtiyaçları Ana Sayfa'da görünmez
  /// ("İlanlarım" ekranında listelenir). Firebase'de iki kişinin kısa adı
  /// aynı olabileceği için önce kimliğe ([id] = Auth uid) bakılır.
  String? _currentUser;
  String? _currentUserId;

  void setCurrentUser(String? shortName, {String? id}) {
    if (shortName == _currentUser && id == _currentUserId) return;
    _currentUser = shortName;
    _currentUserId = id;
    notifyListeners();
  }

  bool _isMine(Listing l) =>
      isOwnListing(l, userId: _currentUserId, shortName: _currentUser);

  bool _inCommunity(Listing l) =>
      _communityId == null || listingInCommunity(l, _communityId!);

  bool _matches(
    Listing l, {
    required ListingKind kind,
    ListingCategory? category,
    ListingCondition? condition,
  }) {
    if (l.kind != kind) return false;
    if (_isMine(l)) return false;
    // Satılan ilan Ana Sayfa'da görünmez (favorilerde kalır).
    if (l.isSold) return false;
    if (!_inCommunity(l)) return false;
    if (category != null && l.category != category) return false;
    // Ürün durumu yalnızca ilanlarda var; ihtiyaçlarda bu filtre uygulanmaz.
    if (condition != null &&
        l.kind == ListingKind.ilan &&
        l.condition != condition) {
      return false;
    }
    // Benzerlik araması: başlık + kategori/durum/veriliş + açıklama +
    // teslim yeri/kişi; puanı %75 ve üstü olanlar (FuzzySearch).
    if (_query.trim().isNotEmpty && !FuzzySearch.matches(_query, l)) {
      return false;
    }
    return true;
  }

  /// Sekmedeki sayı (arama ve filtreler uygulanmış).
  int countOf(ListingKind k) => _all
      .where(
        (l) => _matches(l, kind: k, category: _category, condition: _condition),
      )
      .length;

  /// Filtre sayfasındaki "{n} sonucu göster" için önizleme.
  int previewCount(ListingCategory? category, ListingCondition? condition) =>
      _all
          .where(
            (l) => _matches(
              l,
              kind: _kind,
              category: category,
              condition: condition,
            ),
          )
          .length;

  List<Listing> get visible {
    final list = _all
        .where(
          (l) => _matches(
            l,
            kind: _kind,
            category: _category,
            condition: _condition,
          ),
        )
        .toList();
    list.sort(_compare);
    return list;
  }

  static int _byNewest(Listing a, Listing b) =>
      b.postedAt.compareTo(a.postedAt);

  static int _byFreeFirst(Listing a, Listing b) {
    if (a.isFree != b.isFree) return a.isFree ? -1 : 1;
    return _byNewest(a, b);
  }

  int _compare(Listing a, Listing b) => switch (_sort) {
    ListingSort.newest => _byNewest(a, b),
    ListingSort.freeFirst => _byFreeFirst(a, b),
  };

  /// 2.04 · Topluluk seç: toplulukta yayında olan (satılmamış) ilan + ihtiyaç.
  /// [community]: okul için kısaltma (`YTÜ`), diğerlerinde topluluk kimliği.
  int activeCountIn(String community) => _all
      .where(
        (l) => !l.isSold && !_isMine(l) && listingInCommunity(l, community),
      )
      .length;

  // ---------- Favorilerim ----------

  /// Seçili topluluktaki favoriler; en son eklenen en üstte.
  List<Listing> favorites(ListingKind k) {
    final list = _all
        .where((l) => l.isFavorite && l.kind == k && _inCommunity(l))
        .toList();
    list.sort((a, b) {
      final at = a.favoritedAt, bt = b.favoritedAt;
      if (at != null && bt != null) return bt.compareTo(at);
      if (at != null) return -1;
      if (bt != null) return 1;
      return b.postedAt.compareTo(a.postedAt);
    });
    return list;
  }

  int favoriteCountOf(ListingKind k) => favorites(k).length;

  void setFavoritesKind(ListingKind k) {
    _favoritesKind = k;
    notifyListeners();
  }

  /// Favorilerden çıkarır; "Geri al" için eklenme anını döndürür.
  Future<DateTime?> removeFavorite(String id) async {
    final at = byId(id)?.favoritedAt;
    await _repo.setFavorite(id, false);
    return at;
  }

  /// "Geri al": ilanı eski sırasıyla favorilere geri koyar.
  Future<void> undoRemoveFavorite(String id, DateTime? at) =>
      _repo.setFavorite(id, true, at: at);

  // ---------- Ana Sayfa kontrolleri ----------

  void setKind(ListingKind k) {
    _kind = k;
    notifyListeners();
  }

  /// 2.08 · Filtrele: yalnız kategori ve ürün durumu.
  void setFilters({ListingCategory? category, ListingCondition? condition}) {
    _category = category;
    _condition = condition;
    notifyListeners();
  }

  void clearFilters() => setFilters();

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void setSort(ListingSort s) {
    _sort = s;
    notifyListeners();
  }

  /// 2.04 · Topluluk seç. Okul topluluğu için [id] null verilir.
  void selectCommunity({String? id, String? name}) {
    _communityId = id;
    _communityName = name;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) => _repo.toggleFavorite(id);

  Listing? byId(String id) => _repo.byId(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

/// Kayıt giriş yapan kullanıcının mı? Kimlik ikisinde de varsa (Firebase uid,
/// mock'ta `u-…`) kimlik karşılaştırılır; yoksa eski davranış: kısa ad.
bool isOwnListing(Listing l, {String? userId, String? shortName}) {
  if (userId != null && userId.isNotEmpty && l.ownerId.isNotEmpty) {
    return l.ownerId == userId;
  }
  return shortName != null && l.ownerName == shortName;
}

/// Kayıt bu toplulukta mı? Birincil topluluk (`communityShort`: okulda
/// kısaltma, diğerlerinde kimlik) ya da paylaşıldığı topluluklardan biri
/// (`sharedCommunityIds`; Firestore'da `communityIds`).
bool listingInCommunity(Listing l, String community) =>
    l.communityShort == community || l.sharedCommunityIds.contains(community);
