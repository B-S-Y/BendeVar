import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/models/models.dart';
import '../../../data/models/profile_models.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/repositories/repositories.dart';

/// Profil ViewModel'lerinin ortak tabanı: repository değişince yeniden yükler.
abstract class ProfileRepoViewModel extends ChangeNotifier {
  ProfileRepoViewModel(this.repo) {
    _sub = repo.watch().listen((_) => reload());
  }

  final ProfileRepository repo;
  StreamSubscription<void>? _sub;
  bool _disposed = false;
  bool loading = true;

  Future<void> reload();

  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}

/// 5.01 · Profilim. Uygulama seviyesinde tek örnek; kullanıcı değişince
/// ([bindUser]) önceki kullanıcının verisi sıfırlanır.
class ProfileViewModel extends ProfileRepoViewModel {
  ProfileViewModel(super.repo);

  AppUser? _user;
  ProfileDetails? details;
  List<String> pointOptions = const [];
  List<ProfilePending> pending = const [];
  int borrowedCount = 0;
  int lentCount = 0;

  /// Firebase'de hesaplanan sayılar; `null` ise [AppUser] değerleri.
  ProfileStats? stats;

  String? get userId => _user?.id;

  /// Profil ekranı her çizimde çağırır; kullanıcı değiştiyse veriyi sıfırlayıp
  /// yeniden yükler (build sırasında bildirim yapmaz).
  void bindUser(AppUser user) {
    if (user.id == _user?.id) return;
    _user = user;
    details = null;
    pending = const [];
    borrowedCount = 0;
    lentCount = 0;
    stats = null;
    loading = true;
    unawaited(reload());
  }

  @override
  Future<void> reload() async {
    final user = _user;
    if (user == null) return;
    final d = await repo.details(user);
    final options = await repo.deliveryPointOptions();
    final p = await repo.pending();
    final all = await repo.deals();
    final s = await repo.stats();
    if (user.id != _user?.id) return;
    details = d;
    stats = s;
    pointOptions = options;
    pending = p;
    borrowedCount = all.where((x) => x.isBorrowed && x.isActive).length;
    lentCount = all.where((x) => !x.isBorrowed && x.isActive).length;
    loading = false;
    notify();
  }

  /// 5.02 · Kaydet.
  Future<void> save(ProfileDetails next) async {
    final id = _user?.id;
    if (id == null) return;
    details = next;
    notify();
    await repo.saveDetails(id, next);
  }

  /// Sohbetteki anlaşma kartı (4.07 "Anlaşma detayı"): o sohbetten açılan
  /// ödünç işleminin kimliği; bulunamazsa null.
  Future<String?> dealIdForChat(String chatId) async {
    if (chatId.isEmpty) return null;
    final all = await repo.deals();
    for (final d in all) {
      if (d.chatId == chatId) return d.id;
    }
    return null;
  }
}

enum LoanFilter { all, active, past }

/// 5.07 / 5.08 · Ödünçlerim.
class LoansViewModel extends ProfileRepoViewModel {
  LoansViewModel(super.repo, {LoanDirection initial = LoanDirection.borrowed})
    : _direction = initial {
    reload();
  }

  LoanDirection _direction;
  LoanFilter _filter = LoanFilter.all;
  List<Deal> _deals = const [];
  List<String> pointOptions = const [];

  LoanDirection get direction => _direction;
  LoanFilter get filter => _filter;

  List<Deal> get visible => _deals
      .where((d) => d.direction == _direction)
      .where(
        (d) => switch (_filter) {
          LoanFilter.all => d.status != DealStatus.cancelled,
          LoanFilter.active => d.isActive,
          LoanFilter.past => !d.isActive,
        },
      )
      .toList();

  @override
  Future<void> reload() async {
    final all = await repo.deals();
    pointOptions = await repo.deliveryPointOptions();
    _deals = all;
    loading = false;
    notify();
  }

  void setDirection(LoanDirection d) {
    if (d == _direction) return;
    _direction = d;
    notify();
  }

  void setFilter(LoanFilter f) {
    _filter = f;
    notify();
  }

  Future<void> requestEarlyReturn(String id, EarlyReturnRequest r) =>
      repo.requestEarlyReturn(id, r);

  Future<void> answerEarlyReturn(String id, {required bool accept}) =>
      repo.answerEarlyReturn(id, accept: accept);
}

/// 5.03 · Değerlendirmelerim.
class ReviewsViewModel extends ProfileRepoViewModel {
  ReviewsViewModel(super.repo) {
    reload();
  }

  ReviewSummary? summary;
  List<Review> reviews = const [];

  @override
  Future<void> reload() async {
    summary = await repo.mySummary();
    reviews = await repo.myReviews();
    loading = false;
    notify();
  }
}

enum PublicTab { items, needs, reviews }

/// 5.04–5.06 · Başka kullanıcının profili. İlanları ve ihtiyaçları Ana
/// Sayfa'daki gerçek kayıtlardan ([ListingRepository]) gelir.
class PublicProfileViewModel extends ProfileRepoViewModel {
  PublicProfileViewModel(super.repo, this.name, {ListingRepository? listings})
    : _listings = listings {
    _listingSub = listings?.watchListings().listen((_) => notify());
    reload();
  }

  final String name;
  final ListingRepository? _listings;
  StreamSubscription<List<Listing>>? _listingSub;
  PublicProfile? profile;
  PublicTab _tab = PublicTab.items;

  PublicTab get tab => _tab;

  /// Kişinin yayındaki kayıtları (satılmış ilanlar hariç).
  List<Listing> _mine(ListingKind kind) => [
    for (final x in _listings?.current ?? const <Listing>[])
      if (x.ownerName == name && x.kind == kind && !x.isSold) x,
  ];

  /// 5.04 · Paylaşabilecekleri (gerçek ilanlar).
  List<Listing> get listingItems => _mine(ListingKind.ilan);

  /// 5.05 · İhtiyaçları (gerçek ihtiyaçlar).
  List<Listing> get listingNeeds => _mine(ListingKind.ihtiyac);

  /// Şikâyet et (5.04 ⋯).
  Future<void> report(UserReportReason reason, String description) =>
      repo.reportUser(name, reason, description);

  /// ⋯ → Engelle: kişi Ayarlar → Engellenenler'e eklenir, sohbetleri gizlenir.
  Future<void> block() => repo.blockUser(name);

  @override
  void dispose() {
    _listingSub?.cancel();
    super.dispose();
  }

  @override
  Future<void> reload() async {
    profile = await repo.publicProfile(name);
    loading = false;
    notify();
  }

  void setTab(PublicTab t) {
    _tab = t;
    notify();
  }
}

/// 5.09–5.14, 5.18–5.23 · Tek işlem.
class DealViewModel extends ProfileRepoViewModel {
  DealViewModel(super.repo, this.id) {
    reload();
  }

  final String id;
  Deal? deal;
  List<String> pointOptions = const [];

  @override
  Future<void> reload() async {
    deal = await repo.deal(id);
    pointOptions = await repo.deliveryPointOptions();
    loading = false;
    notify();
  }

  Future<void> sendReminder() => repo.sendReminder(id);

  Future<void> requestEarlyReturn(EarlyReturnRequest r) =>
      repo.requestEarlyReturn(id, r);

  Future<void> report(
    IssueKind kind,
    String description, {
    List<String> photos = const [],
  }) => repo.reportIssue(id, kind, description, photos: photos);

  Future<String> issueCode() => repo.issueCode(id);

  /// Hatalı kodda [InvalidCodeException] fırlatır.
  Future<CodeStep> confirmCode(String code) => repo.confirmCode(id, code);

  Future<CodeStep> peerConfirmed() => repo.peerConfirmed(id);

  /// "Örnek okutma" düğmesi gösterilsin mi (yalnızca mock).
  bool get sampleScan => repo.sampleScan;

  Future<void> rate(MyReview review) => repo.rate(id, review);
}

enum NeedFilter { open, closed }

/// 5.15 · İhtiyaçlarım ve karşılıklar.
class NeedsViewModel extends ProfileRepoViewModel {
  NeedsViewModel(super.repo) {
    reload();
  }

  /// Bir ihtiyaçta ilk gösterilen karşılık sayısı ("+1" ile kalanı açılır).
  static const int collapsedCount = 2;

  List<MyNeed> _needs = const [];
  NeedFilter _filter = NeedFilter.open;
  final Set<String> _expanded = {};

  NeedFilter get filter => _filter;

  List<MyNeed> get visible => _needs
      .where((n) => _filter == NeedFilter.open ? !n.closed : n.closed)
      .toList();

  bool isExpanded(String needId) => _expanded.contains(needId);

  @override
  Future<void> reload() async {
    _needs = await repo.needs();
    loading = false;
    notify();
  }

  void setFilter(NeedFilter f) {
    _filter = f;
    notify();
  }

  void expand(String needId) {
    _expanded.add(needId);
    notify();
  }

  /// Yeni işlemin kimliğini döndürür (5.16).
  Future<String> accept(String needId, String responseId) =>
      repo.acceptResponse(needId, responseId);

  Future<void> reject(String needId, String responseId) =>
      repo.rejectResponse(needId, responseId);
}

enum HistoryFilter { all, borrowed, lent }

/// 5.17 · İşlem geçmişi.
class HistoryViewModel extends ProfileRepoViewModel {
  HistoryViewModel(super.repo) {
    reload();
  }

  List<Deal> _past = const [];
  HistoryFilter _filter = HistoryFilter.all;

  HistoryFilter get filter => _filter;

  int get borrowedCount => _past
      .where((d) => d.isBorrowed && d.status == DealStatus.completed)
      .length;
  int get lentCount => _past
      .where((d) => !d.isBorrowed && d.status == DealStatus.completed)
      .length;
  int get cancelledCount =>
      _past.where((d) => d.status == DealStatus.cancelled).length;

  List<Deal> get visible => _past
      .where(
        (d) => switch (_filter) {
          HistoryFilter.all => true,
          HistoryFilter.borrowed => d.isBorrowed,
          HistoryFilter.lent => !d.isBorrowed,
        },
      )
      .toList();

  /// Aya göre gruplar (en yeni ay önce). Anahtar: ayın ilk günü.
  List<MapEntry<DateTime, List<Deal>>> get byMonth {
    final map = <DateTime, List<Deal>>{};
    for (final d in visible) {
      final at = d.returnedAt ?? d.handoverAt;
      map.putIfAbsent(DateTime(at.year, at.month), () => []).add(d);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in keys) MapEntry(k, map[k]!)];
  }

  @override
  Future<void> reload() async {
    final all = await repo.deals();
    _past = all.where((d) => !d.isActive).toList()
      ..sort(
        (a, b) =>
            (b.returnedAt ?? b.handoverAt).compareTo(a.returnedAt ?? a.handoverAt),
      );
    loading = false;
    notify();
  }

  void setFilter(HistoryFilter f) {
    _filter = f;
    notify();
  }
}
