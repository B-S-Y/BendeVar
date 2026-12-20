/// Veri modelleri. Terminoloji: ilan = listing, ihtiyaç = need.
library;

enum ListingKind { ilan, ihtiyac }

enum ListingMode { lend, sell }

enum ListingCategory { book, electronics, dorm, sports, other }

enum ListingCondition { brandNew, lightlyUsed, used }

enum Urgency { urgent, thisWeek, flexible }

enum PriceUnit { daily, weekly, total }

class Community {
  const Community({
    required this.id,
    required this.name,
    required this.shortName,
    this.nameEn,
  });
  final String id;

  /// Türkçe ad (varsayılan).
  final String name;
  final String shortName;

  /// İngilizce ad; yoksa [name] gösterilir.
  final String? nameEn;

  /// Seçili dile göre ad (`en` → [nameEn], diğerleri [name]). Veri çevrilmez,
  /// okulun kendi iki adı kullanılır.
  String localizedName(String languageCode) =>
      languageCode == 'en' ? (nameEn ?? name) : name;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.shortName,
    required this.email,
    required this.community,
    required this.department,
    required this.bio,
    required this.rating,
    required this.transactions,
    required this.onTimeRate,
  });

  final String id;
  final String displayName;

  /// "Mert Y." biçimi.
  final String shortName;
  final String email;
  final Community community;
  final String department;
  final String bio;
  final double rating;
  final int transactions;
  final int onTimeRate;

  AppUser copyWith({
    String? bio,
    double? rating,
    int? transactions,
    int? onTimeRate,
  }) => AppUser(
    id: id,
    displayName: displayName,
    shortName: shortName,
    email: email,
    community: community,
    department: department,
    bio: bio ?? this.bio,
    rating: rating ?? this.rating,
    transactions: transactions ?? this.transactions,
    onTimeRate: onTimeRate ?? this.onTimeRate,
  );

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    final a = parts.first.isEmpty ? '' : parts.first.substring(0, 1);
    final b = parts.length > 1 ? parts.last.substring(0, 1) : '';
    return (a + b).toUpperCase();
  }
}

class Listing {
  const Listing({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    required this.mode,
    required this.ownerName,
    required this.ownerId,
    required this.postedAt,
    this.condition,
    this.price,
    this.priceUnit,
    this.description = '',
    this.availableFrom,
    this.availableTo,
    this.urgency,
    this.communityShort = 'YTÜ',
    this.isFavorite = false,
    this.favoritedAt,
    this.favoriteCount = 0,
    this.soldAt,
    this.ownerAvatar,
    this.maxLoanDays,
    this.pickupPlace = '',
    this.photos = const [],
    this.sharedCommunityIds = const [],
  });

  final String id;
  final ListingKind kind;
  final String title;
  final ListingCategory category;
  final ListingMode mode;
  final String ownerName;

  /// İlan sahibinin kimliği ([AppUser.id]; Firebase'de Auth uid'si).
  final String ownerId;
  final DateTime postedAt;

  /// Yalnızca ilanlarda.
  final ListingCondition? condition;

  /// null veya 0 = ücretsiz.
  final double? price;
  final PriceUnit? priceUnit;
  final String description;
  final DateTime? availableFrom;
  final DateTime? availableTo;

  /// Yalnızca ihtiyaçlarda.
  final Urgency? urgency;
  final String communityShort;
  final bool isFavorite;

  /// Favorilere eklenme anı (Favorilerim'de en son eklenen en üstte).
  final DateTime? favoritedAt;

  /// Toplulukta kaç kişinin favoriledi ("En çok favorilenen" sıralaması).
  final int favoriteCount;

  /// Satıldıysa satış tarihi. Satılan ilan Ana Sayfa'da görünmez; favorilerde
  /// soluk ve "SATILDI" etiketiyle kalır (2.19).
  final DateTime? soldAt;

  bool get isSold => soldAt != null;

  /// İlan sahibinin profil resmi (asset yolu); yoksa baş harfli avatar.
  final String? ownerAvatar;

  /// 3.02 · En uzun ödünç süresi (gün); boşsa sınır yok. Yalnızca ilanlarda.
  final int? maxLoanDays;

  /// 3.02 · Teslim yeri (ör. "Kütüphane girişi"); boş olabilir.
  final String pickupPlace;

  /// 3.02 · Eklenen fotoğrafların dosya yolları (yalnızca ilanlarda). Boş yol,
  /// mock verideki yer tutucu fotoğraftır.
  final List<String> photos;

  int get photoCount => photos.length;

  /// Kapak fotoğrafı: yalnızca ilanlarda ve gerçek dosya yolu varsa.
  String? get coverPhoto =>
      kind == ListingKind.ilan && photos.isNotEmpty && photos.first.isNotEmpty
      ? photos.first
      : null;

  /// 3.02/3.11 · Paylaşılan toplulukların kimlikleri (`CommunityInfo.id`).
  final List<String> sharedCommunityIds;

  bool get isFree => price == null || price == 0;

  /// [clearPrice]: ücretsize dönünce fiyatı temizler.
  Listing copyWith({
    bool? isFavorite,
    DateTime? favoritedAt,
    bool clearFavoritedAt = false,
    int? favoriteCount,
    String? ownerAvatar,
    String? title,
    ListingCategory? category,
    ListingMode? mode,
    ListingCondition? condition,
    double? price,
    PriceUnit? priceUnit,
    bool clearPrice = false,
    String? description,
    DateTime? availableFrom,
    DateTime? availableTo,
    Urgency? urgency,
    int? maxLoanDays,
    bool clearMaxLoanDays = false,
    String? pickupPlace,
    List<String>? photos,
    List<String>? sharedCommunityIds,
    String? communityShort,
  }) => Listing(
    id: id,
    kind: kind,
    title: title ?? this.title,
    category: category ?? this.category,
    mode: mode ?? this.mode,
    ownerName: ownerName,
    ownerId: ownerId,
    postedAt: postedAt,
    condition: condition ?? this.condition,
    price: clearPrice ? null : (price ?? this.price),
    priceUnit: clearPrice ? null : (priceUnit ?? this.priceUnit),
    description: description ?? this.description,
    availableFrom: availableFrom ?? this.availableFrom,
    availableTo: availableTo ?? this.availableTo,
    urgency: urgency ?? this.urgency,
    maxLoanDays: clearMaxLoanDays ? null : (maxLoanDays ?? this.maxLoanDays),
    pickupPlace: pickupPlace ?? this.pickupPlace,
    photos: photos ?? this.photos,
    sharedCommunityIds: sharedCommunityIds ?? this.sharedCommunityIds,
    communityShort: communityShort ?? this.communityShort,
    isFavorite: isFavorite ?? this.isFavorite,
    favoritedAt: clearFavoritedAt ? null : (favoritedAt ?? this.favoritedAt),
    favoriteCount: favoriteCount ?? this.favoriteCount,
    soldAt: soldAt,
    ownerAvatar: ownerAvatar ?? this.ownerAvatar,
  );
}

/// 3.14 / 3.15 · Sahibin görünümünde "İhtiyacım Var" / "Bende Var" diyenler.
enum ListingResponseStatus { pending }

class ListingResponse {
  const ListingResponse({
    required this.id,
    required this.name,
    required this.text,
    required this.at,
    this.status = ListingResponseStatus.pending,
  });

  final String id;
  final String name;
  final String text;
  final DateTime at;
  final ListingResponseStatus status;
}

enum MessageKind { text, response }

class Message {
  const Message({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.fromMe,
    this.kind = MessageKind.text,
    this.accepted = false,
    this.rejected = false,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool fromMe;
  final MessageKind kind;

  /// `response` mesajlarında "Kabul edildi" durumu.
  final bool accepted;

  /// `response` mesajlarında "Reddedildi" durumu.
  final bool rejected;

  /// Karşılık henüz yanıtlanmadı ("Bekleniyor").
  bool get isPending => kind == MessageKind.response && !accepted && !rejected;

  Message copyWith({bool? accepted, bool? rejected}) => Message(
    id: id,
    text: text,
    sentAt: sentAt,
    fromMe: fromMe,
    kind: kind,
    accepted: accepted ?? this.accepted,
    rejected: rejected ?? this.rejected,
  );
}

class Agreement {
  const Agreement({
    required this.place,
    required this.from,
    required this.to,
    required this.price,
  });

  final String place;
  final DateTime from;
  final DateTime to;

  /// null = ücretsiz.
  final double? price;
}

class Chat {
  const Chat({
    required this.id,
    required this.peerName,
    required this.peerInitials,
    required this.peerTone,
    required this.listingTitle,
    required this.listingKind,
    required this.messages,
    this.unread = 0,
    this.agreement,
    this.peerId = '',
    this.listingId = '',
    this.dealId = '',
  });

  final String id;

  /// Kabulden sonra açılan ödünç işlemi (Kişi 5, `/deals/:id`); yoksa boş.
  final String dealId;

  /// Karşı tarafın kimliği (Firebase'de uid). Mock örneklerde boş olabilir.
  final String peerId;

  /// Sohbetin açıldığı ilan/ihtiyaç ([Listing.id]); bilinmiyorsa boş.
  final String listingId;
  final String peerName;
  final String peerInitials;
  final AvatarTone peerTone;
  final String listingTitle;
  final ListingKind listingKind;
  final List<Message> messages;
  final int unread;
  final Agreement? agreement;

  Message get last => messages.last;

  Chat copyWith({List<Message>? messages, int? unread}) => Chat(
    id: id,
    peerName: peerName,
    peerInitials: peerInitials,
    peerTone: peerTone,
    listingTitle: listingTitle,
    listingKind: listingKind,
    messages: messages ?? this.messages,
    unread: unread ?? this.unread,
    agreement: agreement,
    peerId: peerId,
    listingId: listingId,
    dealId: dealId,
  );
}

/// Avatar zemin rengi; renk eşlemesi UI'da tema üzerinden yapılır.
enum AvatarTone { info, error, success, warning }

/// "Mert Y." → "MY", "Ayşe" → "A".
String initialsOf(String name) {
  final parts = name
      .replaceAll('.', ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  final a = parts.first.substring(0, 1);
  final b = parts.length > 1 ? parts.last.substring(0, 1) : '';
  return (a + b).toUpperCase();
}

/// Ada göre hep aynı avatar rengi.
AvatarTone toneFor(String name) {
  var h = 0;
  for (final code in name.codeUnits) {
    h = (h * 31 + code) & 0x7fffffff;
  }
  return AvatarTone.values[h % AvatarTone.values.length];
}

enum NotificationType { overdue, dueSoon, response, message, accepted }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.peerName,
    required this.peerInitials,
    required this.peerTone,
    this.itemTitle = '',
    this.messageText = '',
    this.daysLate = 0,
    this.isRead = false,
    this.peerId = '',
    this.chatId = '',
  });

  final String id;

  /// Bildirimi doğuran kişinin kimliği (Firebase'de uid); mock'ta boş olabilir.
  final String peerId;

  /// Bildirim bir sohbete aitse kimliği; dokununca o sohbet açılır.
  final String chatId;
  final NotificationType type;
  final DateTime createdAt;
  final String peerName;
  final String peerInitials;
  final AvatarTone peerTone;
  final String itemTitle;
  final String messageText;
  final int daysLate;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    createdAt: createdAt,
    peerName: peerName,
    peerInitials: peerInitials,
    peerTone: peerTone,
    itemTitle: itemTitle,
    messageText: messageText,
    daysLate: daysLate,
    isRead: isRead ?? this.isRead,
    peerId: peerId,
    chatId: chatId,
  );
}

enum LoanDirection { borrowed, lent }

enum LoanStatus { overdue, onLoan, awaitingHandover, returned }

class Loan {
  const Loan({
    required this.id,
    required this.title,
    required this.peerName,
    required this.direction,
    required this.status,
    required this.date,
    this.daysLate = 0,
  });

  final String id;
  final String title;
  final String peerName;
  final LoanDirection direction;
  final LoanStatus status;
  final DateTime date;
  final int daysLate;

  bool get isActive => status != LoanStatus.returned;
}

enum PendingKind { newResponses, overdue, handover }

class PendingItem {
  const PendingItem({
    required this.kind,
    required this.itemTitle,
    this.count = 0,
    this.when,
  });

  final PendingKind kind;
  final String itemTitle;
  final int count;

  /// Teslim zamanı (ör. "Cuma") mock içerik olarak tarih tutulur.
  final DateTime? when;
}
