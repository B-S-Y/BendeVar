/// Profil ve işlem yönetimi modelleri (Kişi 5 · 5.01–5.23).
/// Terminoloji: ilan = listing, ihtiyaç = need, karşılık = response.
library;

import 'models.dart';

// ── Profil (5.01, 5.02) ──

/// Profilde düzenlenebilen bilgiler (5.02). Kurum e-postası düzenlenmez.
class ProfileDetails {
  const ProfileDetails({
    required this.displayName,
    required this.department,
    required this.bio,
    required this.deliveryPoints,
    this.photoPath,
  });

  final String displayName;
  final String department;
  final String bio;

  /// Seçili teslim noktaları (ör. "Kütüphane önü").
  final List<String> deliveryPoints;

  /// Profil fotoğrafının cihazdaki dosya yolu (yoksa baş harfler gösterilir).
  final String? photoPath;

  /// Kullanıcının kayıtlı bilgilerinden başlangıç değeri.
  factory ProfileDetails.fromUser(AppUser user) => ProfileDetails(
    displayName: user.displayName,
    department: user.department,
    bio: user.bio,
    deliveryPoints: const [],
  );

  ProfileDetails copyWith({
    String? displayName,
    String? department,
    String? bio,
    List<String>? deliveryPoints,
    String? photoPath,
  }) => ProfileDetails(
    displayName: displayName ?? this.displayName,
    department: department ?? this.department,
    bio: bio ?? this.bio,
    deliveryPoints: deliveryPoints ?? this.deliveryPoints,
    photoPath: photoPath ?? this.photoPath,
  );
}

// ── Değerlendirmeler (5.03, 5.06, 5.13, 5.23) ──

/// Değerlendirme etiketleri (5.23'te seçilir, 5.03'te sayılır).
enum ReviewTag { onTime, careful, goodCommunication, clean }

/// Yorum yazanın işlemdeki rolü: "… ödünç verdi" / "… ödünç aldı".
enum ReviewerRole { lent, borrowed }

class Review {
  const Review({
    required this.authorName,
    required this.stars,
    required this.role,
    required this.itemPhrase,
    required this.date,
    required this.text,
  });

  /// "Zeynep T." biçimi.
  final String authorName;
  final int stars;
  final ReviewerRole role;

  /// Mock içerik: "Valizini", "Matkabını" (çevrilmez).
  final String itemPhrase;
  final DateTime date;
  final String text;
}

class ReviewSummary {
  const ReviewSummary({
    required this.average,
    required this.count,
    required this.distribution,
    this.tagCounts = const {},
  });

  final double average;
  final int count;

  /// 5 → 1 yıldız sırasıyla adetler (uzunluk 5).
  final List<int> distribution;
  final Map<ReviewTag, int> tagCounts;
}

// ── Başka profil (5.04–5.06) ──

class PublicItem {
  const PublicItem({required this.title, this.dailyPrice, this.listingId});

  final String title;

  /// null = ücretsiz.
  final double? dailyPrice;

  /// Ana Sayfa'daki ilan kimliği; varsa detay açılır.
  final String? listingId;
}

class PublicNeed {
  const PublicNeed({
    required this.title,
    required this.days,
    required this.urgency,
  });

  final String title;
  final int days;
  final Urgency urgency;
}

class PublicProfile {
  const PublicProfile({
    required this.name,
    required this.fullName,
    required this.department,
    required this.communityShort,
    required this.rating,
    required this.transactions,
    required this.bio,
    required this.items,
    required this.needs,
    required this.summary,
    required this.reviews,
    this.uid = '',
  });

  /// "Zeynep T." biçimi (rota anahtarı).
  final String name;

  /// Kişinin kimliği (Firebase'de uid; "Mesaj" yeni sohbet açarken). Mock'ta
  /// boş.
  final String uid;
  final String fullName;
  final String department;
  final String communityShort;
  final double rating;
  final int transactions;
  final String bio;
  final List<PublicItem> items;
  final List<PublicNeed> needs;
  final ReviewSummary summary;
  final List<Review> reviews;
}

// ── Ödünç işlemleri (5.07–5.14, 5.17–5.22) ──

/// İşlem durumu. Benim tarafımdan bakılır ([Deal.direction]).
enum DealStatus {
  /// Anlaşıldı, eşya henüz teslim edilmedi.
  awaitingHandover,

  /// Eşya ödünçte.
  onLoan,

  /// İade tarihi geçti.
  overdue,

  /// İade edildi, işlem kapandı.
  completed,

  /// Teslimden önce iptal edildi.
  cancelled,
}

/// Ödeme biçimi (uygulamada ödeme yok: elden ya da IBAN).
enum PaymentMethod { cash, iban }

/// Ödünç alanın gönderdiği erken iade isteği (5.09 → 5.08).
class EarlyReturnRequest {
  const EarlyReturnRequest({required this.at, required this.place});

  final DateTime at;
  final String place;
}

/// Benim karşı tarafa verdiğim değerlendirme (5.13, 5.23).
class MyReview {
  const MyReview({required this.stars, required this.text, this.tags = const {}});

  final int stars;
  final String text;
  final Set<ReviewTag> tags;
}

class Deal {
  const Deal({
    required this.id,
    required this.title,
    required this.peerName,
    required this.peerFullName,
    required this.peerRating,
    required this.direction,
    required this.status,
    required this.agreedAt,
    required this.handoverAt,
    required this.dueAt,
    required this.place,
    this.returnedAt,
    this.price,
    this.priceUnit,
    this.payment = PaymentMethod.cash,
    this.earlyReturn,
    this.reminderOn = true,
    this.myReview,
    this.peerId = '',
    this.listingId = '',
    this.chatId = '',
  });

  final String id;
  final String title;

  /// "Can D." biçimi.
  final String peerName;

  /// Karşı tarafın kimliği (Firebase'de Auth uid'si; mock'ta boş).
  final String peerId;

  /// İşlemin açıldığı ilan / ihtiyaç ve sohbet (Firebase'de dolu).
  final String listingId;
  final String chatId;

  /// "Can Demir".
  final String peerFullName;
  final double peerRating;

  /// Ben ödünç mü aldım (borrowed) yoksa verdim mi (lent)?
  final LoanDirection direction;
  final DealStatus status;
  final DateTime agreedAt;

  /// Teslim zamanı (gerçekleşti ya da planlanan).
  final DateTime handoverAt;

  /// İade tarihi.
  final DateTime dueAt;

  /// Gerçek iade anı ([DealStatus.completed]).
  final DateTime? returnedAt;

  /// Teslim / iade yeri.
  final String place;

  /// null ya da 0 = ücretsiz.
  final double? price;
  final PriceUnit? priceUnit;
  final PaymentMethod payment;
  final EarlyReturnRequest? earlyReturn;

  /// İade hatırlatması açık mı (ödünç veren, 5.12).
  final bool reminderOn;
  final MyReview? myReview;

  bool get isFree => price == null || price == 0;
  bool get isBorrowed => direction == LoanDirection.borrowed;
  bool get isActive =>
      status != DealStatus.completed && status != DealStatus.cancelled;

  /// Anlaşmadaki ödünç süresi (gün).
  int get durationDays => _days(handoverAt, dueAt);

  /// [now] itibarıyla kaç gün gecikti (gecikmediyse 0).
  int daysLate(DateTime now) {
    if (!now.isAfter(dueAt)) return 0;
    final d = _days(dueAt, now);
    return d < 1 ? 1 : d;
  }

  /// İade ne kadar geç yapıldı (tamamlanan işlemde).
  int get returnedLateDays {
    final r = returnedAt;
    if (r == null || !r.isAfter(dueAt)) return 0;
    return _days(dueAt, r);
  }

  /// İade günü bugün mü?
  bool isDueToday(DateTime now) =>
      dueAt.year == now.year &&
      dueAt.month == now.month &&
      dueAt.day == now.day;

  static int _days(DateTime a, DateTime b) => DateTime(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime(a.year, a.month, a.day)).inDays;

  Deal copyWith({
    DealStatus? status,
    DateTime? handoverAt,
    DateTime? dueAt,
    DateTime? returnedAt,
    String? place,
    EarlyReturnRequest? earlyReturn,
    bool clearEarlyReturn = false,
    bool? reminderOn,
    MyReview? myReview,
  }) => Deal(
    id: id,
    title: title,
    peerName: peerName,
    peerFullName: peerFullName,
    peerRating: peerRating,
    direction: direction,
    status: status ?? this.status,
    agreedAt: agreedAt,
    handoverAt: handoverAt ?? this.handoverAt,
    dueAt: dueAt ?? this.dueAt,
    returnedAt: returnedAt ?? this.returnedAt,
    place: place ?? this.place,
    price: price,
    priceUnit: priceUnit,
    payment: payment,
    earlyReturn: clearEarlyReturn ? null : (earlyReturn ?? this.earlyReturn),
    reminderOn: reminderOn ?? this.reminderOn,
    myReview: myReview ?? this.myReview,
    peerId: peerId,
    listingId: listingId,
    chatId: chatId,
  );
}

/// Sorun bildirme nedenleri (5.14).
enum IssueKind { damaged, late, noShow, other }

/// Kullanıcıyı şikâyet etme nedenleri (5.04 ⋯ → Şikâyet et).
enum UserReportReason { inappropriate, fake, harassment, other }

/// QR ya da 6 haneli kodla onaylanan adım.
enum CodeStep {
  /// Eşyanın ilk teslimi (ödünç alan okutur).
  handover,

  /// İade (ödünç veren okutur).
  giveBack,
}

// ── İhtiyaçlarım ve karşılıklar (5.15, 5.16) ──

enum ResponseStatus { fresh, negotiating }

/// Bir ihtiyaca gelen karşılık.
class NeedResponse {
  const NeedResponse({
    required this.id,
    required this.peerName,
    required this.peerFullName,
    required this.peerRating,
    required this.status,
    required this.days,
    required this.note,
    this.price,
    this.place,
    this.peerId = '',
    this.chatId = '',
  });

  final String id;

  /// Karşılık verenin kimliği (Firebase'de uid; mock'ta boş).
  final String peerId;

  /// Karşılığın geldiği sohbet ("Mesaj", "Aç"); bilinmiyorsa boş.
  final String chatId;
  final String peerName;
  final String peerFullName;
  final double peerRating;
  final ResponseStatus status;
  final int days;

  /// null = ücretsiz; günlük ücret.
  final double? price;
  final String? place;
  final String note;

  bool get isFree => price == null || price == 0;
}

class MyNeed {
  const MyNeed({
    required this.id,
    required this.title,
    required this.days,
    required this.responses,
    this.closed = false,
  });

  final String id;
  final String title;
  final int days;
  final List<NeedResponse> responses;

  /// Anlaşmayla kapanan ihtiyaç.
  final bool closed;

  MyNeed copyWith({List<NeedResponse>? responses, bool? closed}) => MyNeed(
    id: id,
    title: title,
    days: days,
    responses: responses ?? this.responses,
    closed: closed ?? this.closed,
  );
}

// ── Profil özeti (5.01 Bekleyenler) ──

enum PendingProfileKind { newResponses, overdue, handover }

class ProfilePending {
  const ProfilePending({
    required this.kind,
    required this.itemTitle,
    this.count = 0,
    this.daysLate = 0,
    this.when,
    this.targetId,
  });

  final PendingProfileKind kind;
  final String itemTitle;
  final int count;
  final int daysLate;
  final DateTime? when;

  /// Dokununca açılacak işlem kimliği (karşılıklarda null).
  final String? targetId;
}

// ── Profil sayaçları (5.01: puan, işlem, zamanında iade) ──

/// Profilin üstündeki üç sayı. Firebase'de kişinin kendi değerlendirmelerinden
/// ve işlemlerinden hesaplanır; mock'ta `null` döner ve [AppUser] değerleri
/// gösterilir.
class ProfileStats {
  const ProfileStats({
    required this.rating,
    required this.ratingCount,
    required this.transactions,
    required this.onTimeRate,
  });

  final double rating;
  final int ratingCount;

  /// Tamamlanan işlem sayısı.
  final int transactions;

  /// Ödünç aldığı eşyaları zamanında iade etme yüzdesi (0–100).
  final int onTimeRate;
}
