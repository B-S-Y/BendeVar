import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import '../models/profile_models.dart';
import 'firebase_mappers.dart' show dateOf, enumByName;

/// Profil ve işlem yönetimi (Kişi 5) belgeleri ↔ model dönüşümleri. Saf
/// fonksiyonlar: Firebase'e bağlanmaz, testle denenir. Şema:
/// `docs/FIRESTORE_KISI5.md`.
///
/// - `deals/{id}`: listingId, chatId, title, ownerId (eşyanın sahibi, ödünç
///   veren), borrowerId (ödünç alan), members [ownerId, borrowerId], names
///   {uid: kısa ad}, fullNames {uid: ad soyad}, mode, status, agreedAt,
///   handoverAt, dueAt, returnedAt, place, price, priceUnit, payment, iban,
///   reminderOn, earlyReturn {at, place, status, by}, code {value, step,
///   expiresAt, by}, reviewedBy [uid], givenReviews {uid: {stars, text, tags}},
///   createdAt
/// - `reviews/{dealId}_{authorUid}`: dealId, authorUid, authorName,
///   targetUid, stars, tags, text, role, itemPhrase, createdAt
/// - `reports/{id}`: kind, reporterUid, targetUid, dealId, reason,
///   description, photos, createdAt
/// - `users/{uid}`: department, bio, deliveryPoints, photoUrl, ratingAvg,
///   ratingCount, transactions, onTimeRate (Kişi 5 yazar)
abstract final class ProfilePaths {
  static const String deals = 'deals';
  static const String reviews = 'reviews';
  static const String reports = 'reports';
}

/// `deals.status` değerleri. Gecikme (`overdue`) saklanmaz, `dueAt`'ten
/// hesaplanır ([dealFromMap]).
abstract final class DealState {
  static const String awaitingHandover = 'awaitingHandover';
  static const String onLoan = 'onLoan';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static bool isOpen(Object? status) =>
      status != completed && status != cancelled;
}

/// `earlyReturn.status` ve karşılık (`responses.status`) değerleri.
abstract final class AnswerState {
  static const String pending = 'pending';
  static const String negotiating = 'negotiating';
  static const String accepted = 'accepted';
  static const String rejected = 'rejected';
}

/// Karşılık kabul edilince işleme süre bilgisi yoksa kullanılan ödünç süresi.
const int kDefaultLoanDays = 7;

/// Teslim / iade kodunun geçerlilik süresi (5.21, ekrandaki sayaçla aynı).
const Duration kCodeLifetime = Duration(minutes: 5);

double? _double(Object? v) => v is num ? v.toDouble() : null;

int? _int(Object? v) => v is num ? v.toInt() : null;

Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};

List<String> _strings(Object? v) =>
    v is List ? [for (final x in v) if (x is String) x] : const [];

// ── Kabul anı: işlemin planı ───────────────────────────────────────────────

/// Kabul edilen karşılıktan açılacak işlemin bilgileri ([planDeal]).
class DealPlan {
  const DealPlan({
    required this.ownerId,
    required this.borrowerId,
    required this.title,
    required this.from,
    required this.to,
    required this.place,
    this.price,
    this.priceUnit,
  });

  /// Eşyanın sahibi (ödünç veren).
  final String ownerId;

  /// Ödünç alan.
  final String borrowerId;
  final String title;

  /// Planlanan teslim ve iade anı.
  final DateTime from;
  final DateTime to;
  final String place;
  final double? price;
  final PriceUnit? priceUnit;

  bool get isFree => price == null || price == 0;
}

/// Kabul anında işlemi planlar.
///
/// - **Kim kimden ödünç alıyor:** Bir *ilanda* eşyanın sahibi ilanı açan
///   kişidir, karşılık veren ödünç alır. Bir *ihtiyaçta* tersi: "Bende var"
///   diyen eşyanın sahibidir, ihtiyacı açan ödünç alır.
/// - **Süre, yer, ücret:** Karşılık belgesinde varsa (`days`, `place`,
///   `price`) oradan, yoksa ilandan (`maxLoanDays` ya da `availableFrom/To`,
///   `pickupPlace`, `price`). Hiçbiri yoksa [kDefaultLoanDays] gün.
/// - **Teslim anı:** İlan ileri bir tarihten itibaren müsaitse o tarih,
///   değilse [now].
DealPlan planDeal({
  required Map<String, dynamic> listing,
  required String listingOwnerId,
  required String responderId,
  Map<String, dynamic> response = const {},
  required DateTime now,
}) {
  final isNeed = listing['kind'] == ListingKind.ihtiyac.name;
  final availableFrom = dateOf(listing['availableFrom']);
  final availableTo = dateOf(listing['availableTo']);
  final from = availableFrom != null && availableFrom.isAfter(now)
      ? availableFrom
      : now;
  int? rangeDays;
  if (availableTo != null && availableTo.isAfter(from)) {
    rangeDays = availableTo.difference(from).inDays;
    if (rangeDays < 1) rangeDays = 1;
  }
  final days =
      _int(response['days']) ??
      _int(listing['maxLoanDays']) ??
      rangeDays ??
      kDefaultLoanDays;
  final responsePlace = response['place'];
  final place = responsePlace is String && responsePlace.isNotEmpty
      ? responsePlace
      : (listing['pickupPlace'] as String?) ?? '';
  final responsePrice = _double(response['price']);
  final price = responsePrice ?? _double(listing['price']);
  final unitName = responsePrice != null
      ? PriceUnit.daily.name
      : listing['priceUnit'];
  return DealPlan(
    ownerId: isNeed ? responderId : listingOwnerId,
    borrowerId: isNeed ? listingOwnerId : responderId,
    title: (listing['title'] as String?) ?? '',
    from: from,
    to: from.add(Duration(days: days)),
    place: place,
    price: price == 0 ? null : price,
    priceUnit: price == null || price == 0 || unitName == null
        ? null
        : enumByName(PriceUnit.values, unitName, PriceUnit.daily),
  );
}

/// Sohbetin `agreement` alanı (Kişi 4'ün "Anlaşma özeti" kartı okur).
Map<String, Object?> agreementToMap(DealPlan p) => {
  'place': p.place,
  'from': Timestamp.fromDate(p.from),
  'to': Timestamp.fromDate(p.to),
  'price': p.isFree ? null : p.price,
};

/// Yeni `deals` belgesi. [names] kısa adlar ("Mert Y."), [fullNames] ad soyad.
Map<String, Object?> newDealToMap({
  required DealPlan plan,
  required String listingId,
  required String chatId,
  required Map<String, String> names,
  required Map<String, String> fullNames,
}) => {
  'listingId': listingId,
  'chatId': chatId,
  'title': plan.title,
  'ownerId': plan.ownerId,
  'borrowerId': plan.borrowerId,
  'members': [plan.ownerId, plan.borrowerId],
  'names': names,
  'fullNames': fullNames,
  // Satış kaldırıldı (ekip kararı); alan şemayla uyum için duruyor.
  'mode': ListingMode.lend.name,
  'status': DealState.awaitingHandover,
  'agreedAt': FieldValue.serverTimestamp(),
  'handoverAt': Timestamp.fromDate(plan.from),
  'dueAt': Timestamp.fromDate(plan.to),
  'returnedAt': null,
  'place': plan.place,
  'price': plan.isFree ? null : plan.price,
  'priceUnit': plan.isFree ? null : plan.priceUnit?.name,
  'payment': PaymentMethod.cash.name,
  'reminderOn': true,
  'reviewedBy': <String>[],
  'createdAt': FieldValue.serverTimestamp(),
};

// ── İşlem okuma ────────────────────────────────────────────────────────────

/// Belgedeki üyelerden karşı taraf (bulunamazsa boş).
String dealPeerOf(Map<String, dynamic> d, String myUid) {
  for (final m in _strings(d['members'])) {
    if (m != myUid) return m;
  }
  return '';
}

/// `deals/{id}` → [Deal], [myUid] gözünden. [peerRating] karşı tarafın
/// `users.ratingAvg` değeri (önbellekten). Ödünçteyken iade anı geçtiyse
/// durum [DealStatus.overdue] olur.
Deal dealFromMap(
  String id,
  Map<String, dynamic> d,
  String myUid, {
  double peerRating = 0,
  DateTime? now,
}) {
  final peer = dealPeerOf(d, myUid);
  final names = _map(d['names']);
  final fullNames = _map(d['fullNames']);
  final peerName = (names[peer] as String?) ?? '';
  final agreedAt = dateOf(d['agreedAt']) ?? dateOf(d['createdAt']);
  final handoverAt = dateOf(d['handoverAt']) ?? agreedAt ?? DateTime.now();
  final dueAt = dateOf(d['dueAt']) ?? handoverAt;
  final raw = d['status'];
  var status = enumByName(
    DealStatus.values,
    raw,
    DealStatus.awaitingHandover,
  );
  if (status == DealStatus.onLoan && (now ?? DateTime.now()).isAfter(dueAt)) {
    status = DealStatus.overdue;
  }
  final price = _double(d['price']);
  final unit = d['priceUnit'];
  final early = _map(d['earlyReturn']);
  final earlyAt = dateOf(early['at']);
  final given = _map(_map(d['givenReviews'])[myUid]);
  return Deal(
    id: id,
    title: (d['title'] as String?) ?? '',
    peerId: peer,
    peerName: peerName,
    peerFullName: (fullNames[peer] as String?) ?? peerName,
    peerRating: peerRating,
    direction: d['ownerId'] == myUid
        ? LoanDirection.lent
        : LoanDirection.borrowed,
    status: status,
    agreedAt: agreedAt ?? handoverAt,
    handoverAt: handoverAt,
    dueAt: dueAt,
    returnedAt: dateOf(d['returnedAt']),
    place: (d['place'] as String?) ?? '',
    price: price == 0 ? null : price,
    priceUnit: unit == null
        ? null
        : enumByName(PriceUnit.values, unit, PriceUnit.daily),
    payment: enumByName(
      PaymentMethod.values,
      d['payment'],
      PaymentMethod.cash,
    ),
    // Yalnızca bekleyen istek gösterilir (cevaplanınca alan silinir).
    earlyReturn: earlyAt != null && early['status'] == AnswerState.pending
        ? EarlyReturnRequest(
            at: earlyAt,
            place: (early['place'] as String?) ?? '',
          )
        : null,
    reminderOn: d['reminderOn'] != false,
    myReview: given.isEmpty ? null : myReviewFromMap(given),
    listingId: (d['listingId'] as String?) ?? '',
    chatId: (d['chatId'] as String?) ?? '',
  );
}

/// 5.09 · Erken iade isteği.
Map<String, Object?> earlyReturnToMap(EarlyReturnRequest r, String byUid) => {
  'at': Timestamp.fromDate(r.at),
  'place': r.place,
  'status': AnswerState.pending,
  'by': byUid,
};

// ── Teslim / iade kodu (5.18–5.21) ─────────────────────────────────────────

/// İşlem durumuna göre kodun onaylayacağı adım.
CodeStep codeStepFor(Object? status) =>
    status == DealState.awaitingHandover ? CodeStep.handover : CodeStep.giveBack;

Map<String, Object?> codeToMap({
  required String value,
  required CodeStep step,
  required String byUid,
  required DateTime now,
}) => {
  'value': value,
  'step': step.name,
  'by': byUid,
  'expiresAt': Timestamp.fromDate(now.add(kCodeLifetime)),
};

/// Okutulan / yazılan kod geçerli mi? Kodu karşı taraf üretmiş olmalı (kişi
/// kendi kodunu onaylayamaz), süresi dolmamış ve adım işlem durumuna uygun
/// olmalı. Geçerliyse onaylanan adım, değilse null.
CodeStep? checkCode(
  Map<String, dynamic> deal, {
  required String code,
  required String myUid,
  required DateTime now,
}) {
  final c = _map(deal['code']);
  if (c.isEmpty) return null;
  if (c['value'] != code.trim()) return null;
  final by = c['by'];
  if (by == null || by == myUid) return null;
  if (!_strings(deal['members']).contains(myUid)) return null;
  final expires = dateOf(c['expiresAt']);
  if (expires == null || now.isAfter(expires)) return null;
  final step = codeStepFor(deal['status']);
  if (c['step'] != step.name) return null;
  if (!DealState.isOpen(deal['status'])) return null;
  return step;
}

/// Onaylanan adımdan sonra işlem belgesine yazılanlar: teslimde süre teslim
/// anından yeniden başlar, iadede işlem kapanır. Kod her durumda silinir.
Map<String, Object?> codeStepUpdate(
  Map<String, dynamic> deal,
  CodeStep step,
  DateTime now,
) {
  if (step == CodeStep.handover) {
    final from = dateOf(deal['handoverAt']);
    final to = dateOf(deal['dueAt']);
    var days = from != null && to != null ? to.difference(from).inDays : 0;
    if (days < 1) days = kDefaultLoanDays;
    return {
      'status': DealState.onLoan,
      'handoverAt': Timestamp.fromDate(now),
      'dueAt': Timestamp.fromDate(now.add(Duration(days: days))),
      'code': FieldValue.delete(),
    };
  }
  return {
    'status': DealState.completed,
    'returnedAt': Timestamp.fromDate(now),
    'earlyReturn': FieldValue.delete(),
    'code': FieldValue.delete(),
  };
}

// ── Değerlendirme (5.03, 5.06, 5.13, 5.23) ─────────────────────────────────

/// Değerlendirmenin belge kimliği: kişi bir işlemi bir kez değerlendirir.
String reviewDocId(String dealId, String authorUid) => '${dealId}_$authorUid';

Map<String, Object?> reviewToMap({
  required String dealId,
  required String authorUid,
  required String authorName,
  required String targetUid,
  required ReviewerRole role,
  required String itemPhrase,
  required MyReview review,
}) => {
  'dealId': dealId,
  'authorUid': authorUid,
  'authorName': authorName,
  'targetUid': targetUid,
  'stars': review.stars,
  'tags': [for (final t in review.tags) t.name],
  'text': review.text,
  'role': role.name,
  'itemPhrase': itemPhrase,
  'createdAt': FieldValue.serverTimestamp(),
};

/// İşlem belgesindeki `givenReviews.{uid}` (5.13'te kendi yorumum).
Map<String, Object?> myReviewToMap(MyReview r) => {
  'stars': r.stars,
  'text': r.text,
  'tags': [for (final t in r.tags) t.name],
};

Set<ReviewTag> _tags(Object? v) => {
  for (final name in _strings(v))
    for (final t in ReviewTag.values)
      if (t.name == name) t,
};

MyReview myReviewFromMap(Map<String, dynamic> d) => MyReview(
  stars: _int(d['stars']) ?? 0,
  text: (d['text'] as String?) ?? '',
  tags: _tags(d['tags']),
);

Review reviewFromMap(Map<String, dynamic> d) => Review(
  authorName: (d['authorName'] as String?) ?? '',
  stars: (_int(d['stars']) ?? 0).clamp(0, 5).toInt(),
  role: enumByName(ReviewerRole.values, d['role'], ReviewerRole.lent),
  itemPhrase: (d['itemPhrase'] as String?) ?? '',
  date: dateOf(d['createdAt']) ?? DateTime.now(),
  text: (d['text'] as String?) ?? '',
);

/// Yorumlardan özet: ortalama, adet, 5 → 1 dağılım, etiket sayıları.
ReviewSummary summaryOf(Iterable<Map<String, dynamic>> reviews) {
  final distribution = List<int>.filled(5, 0);
  final tags = <ReviewTag, int>{};
  var sum = 0;
  var count = 0;
  for (final r in reviews) {
    final stars = _int(r['stars']) ?? 0;
    if (stars < 1 || stars > 5) continue;
    count++;
    sum += stars;
    distribution[5 - stars]++;
    for (final t in _tags(r['tags'])) {
      tags[t] = (tags[t] ?? 0) + 1;
    }
  }
  return ReviewSummary(
    average: count == 0 ? 0 : sum / count,
    count: count,
    distribution: distribution,
    tagCounts: tags,
  );
}

/// Profildeki sayılar. İşlem: tamamlananlar. Zamanında iade: kişinin ödünç
/// alıp tamamladığı işlemlerden geç kalmadan iade ettiklerinin yüzdesi (hiç
/// yoksa 0).
ProfileStats statsOf(Iterable<Deal> deals, ReviewSummary summary) {
  final done = deals.where((d) => d.status == DealStatus.completed).toList();
  final borrowed = done.where((d) => d.isBorrowed).toList();
  final onTime = borrowed.where((d) => d.returnedLateDays == 0).length;
  return ProfileStats(
    rating: double.parse(summary.average.toStringAsFixed(1)),
    ratingCount: summary.count,
    transactions: done.length,
    onTimeRate: borrowed.isEmpty ? 0 : (onTime * 100 / borrowed.length).round(),
  );
}

/// `users/{uid}` puan alanları (kişinin kendi uygulaması yazar; başkasının
/// belgesine yazmak kurallara aykırı).
Map<String, Object?> statsToMap(ProfileStats s) => {
  'ratingAvg': s.rating,
  'ratingCount': s.ratingCount,
  'transactions': s.transactions,
  'onTimeRate': s.onTimeRate,
};

/// Belgedeki puan alanları [s] ile aynı mı? (Gereksiz yazma olmasın.)
bool statsMatch(Map<String, dynamic>? user, ProfileStats s) =>
    user != null &&
    _double(user['ratingAvg']) == s.rating &&
    _int(user['ratingCount']) == s.ratingCount &&
    _int(user['transactions']) == s.transactions &&
    _int(user['onTimeRate']) == s.onTimeRate;

// ── Profil bilgileri (5.02) ────────────────────────────────────────────────

ProfileDetails detailsFromMap(Map<String, dynamic> d, AppUser user) {
  final photo = d['photoUrl'];
  return ProfileDetails(
    displayName: (d['displayName'] as String?) ?? user.displayName,
    department: (d['department'] as String?) ?? user.department,
    bio: (d['bio'] as String?) ?? user.bio,
    deliveryPoints: _strings(d['deliveryPoints']),
    photoPath: photo is String && photo.isNotEmpty ? photo : null,
  );
}

/// [photoUrl] veri dizisi (`data:image/jpeg;base64,...`); null ise alana
/// dokunulmaz.
Map<String, Object?> detailsToMap(
  ProfileDetails d, {
  required String shortName,
  String? photoUrl,
}) => {
  'displayName': d.displayName.trim(),
  'shortName': shortName,
  'department': d.department.trim(),
  'bio': d.bio.trim(),
  'deliveryPoints': d.deliveryPoints,
  'photoUrl': ?photoUrl,
};

// ── İhtiyaçlarım ve karşılıklar (5.15, 5.16) ───────────────────────────────

/// İhtiyacın süresi (gün): `maxLoanDays`, yoksa müsaitlik aralığı, yoksa 1.
int needDaysOf(Map<String, dynamic> listing) {
  final max = _int(listing['maxLoanDays']);
  if (max != null && max > 0) return max;
  final from = dateOf(listing['availableFrom']);
  final to = dateOf(listing['availableTo']);
  if (from != null && to != null && to.isAfter(from)) {
    final days = to.difference(from).inDays;
    return days < 1 ? 1 : days;
  }
  return 1;
}

/// Karşılık hâlâ cevap bekliyor mu? (Kabul / ret edilenler listelenmez.)
bool isOpenResponse(Map<String, dynamic> r) {
  final s = r['status'];
  return s != AnswerState.accepted && s != AnswerState.rejected;
}

/// `listings/{id}/responses/{uid}` → [NeedResponse]. Gün, ücret ve yer
/// karşılıkta yoksa ihtiyaçtan gelir.
NeedResponse needResponseFromMap(
  String id,
  Map<String, dynamic> r,
  Map<String, dynamic> need, {
  double peerRating = 0,
  String? peerFullName,
}) {
  final name = (r['responderName'] as String?) ?? '';
  final note = r['note'];
  final place = r['place'];
  final needPlace = need['pickupPlace'];
  final price = _double(r['price']);
  return NeedResponse(
    id: id,
    peerName: name,
    peerFullName: peerFullName ?? name,
    peerRating: peerRating,
    status: r['status'] == AnswerState.negotiating
        ? ResponseStatus.negotiating
        : ResponseStatus.fresh,
    days: _int(r['days']) ?? needDaysOf(need),
    price: price == 0 ? null : price,
    place: place is String && place.isNotEmpty
        ? place
        : (needPlace is String && needPlace.isNotEmpty ? needPlace : null),
    note: note is String ? note : ((r['text'] as String?) ?? ''),
    // Karşılık belgesinin kimliği karşılık verenin uid'si.
    peerId: (r['responderId'] as String?) ?? id,
    chatId: (r['chatId'] as String?) ?? '',
  );
}

// ── Şikâyet (5.04 ⋯, 5.14) ─────────────────────────────────────────────────

abstract final class ReportKind {
  static const String user = 'user';
  static const String deal = 'deal';
}

Map<String, Object?> reportToMap({
  required String kind,
  required String reporterUid,
  required String targetUid,
  String dealId = '',
  required String reason,
  required String description,
  List<String> photos = const [],
}) => {
  'kind': kind,
  'reporterUid': reporterUid,
  'targetUid': targetUid,
  'dealId': dealId,
  'reason': reason,
  'description': description.trim(),
  'photos': photos,
  'createdAt': FieldValue.serverTimestamp(),
};

// ── Başka profil (5.04–5.06) ───────────────────────────────────────────────

/// `users/{uid}` + yorumlar → [PublicProfile]. İlanlar ve ihtiyaçlar ekranda
/// `ListingRepository`'den gelir; burada boş.
PublicProfile publicProfileFromMap({
  required String name,
  required Map<String, dynamic> user,
  required Iterable<Map<String, dynamic>> reviews,
  String communityShort = '',
  String uid = '',
}) {
  final list = [for (final r in reviews) reviewFromMap(r)]
    ..sort((a, b) => b.date.compareTo(a.date));
  final summary = summaryOf(reviews);
  final fullName = (user['displayName'] as String?) ?? name;
  return PublicProfile(
    name: name,
    fullName: fullName.isEmpty ? name : fullName,
    department: (user['department'] as String?) ?? '',
    communityShort: communityShort,
    rating: summary.count == 0
        ? (_double(user['ratingAvg']) ?? 0)
        : double.parse(summary.average.toStringAsFixed(1)),
    transactions: _int(user['transactions']) ?? 0,
    bio: (user['bio'] as String?) ?? '',
    items: const [],
    needs: const [],
    summary: summary,
    reviews: list,
    uid: uid,
  );
}
