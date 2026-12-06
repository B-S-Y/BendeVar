/// Türkçe seed verisi. İçerik kullanıcı içeriği sayıldığı için çevrilmez.
library;

import '../models/models.dart';

/// Örnek (sahte) veri anahtarı. Uygulama varsayılan olarak BOŞ başlar:
/// ilan, mesaj, bildirim, ödünç, işlem, yorum ve puan örnekleri yoktur.
/// Örnek veriyle çalıştırmak için: `flutter run --dart-define=SAMPLE_DATA=true`.
/// Testler `MockSeed.enabled = true` yapar (test_helpers.dart).
abstract final class MockSeed {
  static bool enabled = const bool.fromEnvironment('SAMPLE_DATA');
}

const Community mockCommunity = Community(
  id: 'yildiz',
  name: 'Yıldız Teknik Üniversitesi',
  shortName: 'YTÜ',
);

const AppUser mockUser = AppUser(
  id: 'u-elif',
  displayName: 'Elif Yıldırım',
  shortName: 'Elif Y.',
  email: 'elif.yildirim@std.yildiz.edu.tr',
  community: mockCommunity,
  department: 'Matematik Mühendisliği',
  bio: 'Kitap ve kamp malzemelerim paylaşıma açık. Davutpaşa yurdundayım.',
  rating: 4.8,
  transactions: 23,
  onTimeRate: 96,
);

/// Örnek kişilerin profil resimleri (DiceBear Notionists, CC0). Listede
/// olmayan kişide baş harfli renkli avatar gösterilir.
const Map<String, String> mockAvatars = {
  'Mert Y.': 'assets/avatars/mert.png',
  'Zeynep A.': 'assets/avatars/zeynep_a.png',
  'Zeynep T.': 'assets/avatars/zeynep_t.png',
  'Oğuz E.': 'assets/avatars/oguz.png',
  'Selin T.': 'assets/avatars/selin.png',
  'Burak Ö.': 'assets/avatars/burak.png',
  'Deniz K.': 'assets/avatars/deniz.png',
  'Can D.': 'assets/avatars/can.png',
  'Ali R.': 'assets/avatars/ali.png',
  'Ayşe K.': 'assets/avatars/ayse.png',
  'Elif Y.': 'assets/avatars/elif.png',
};

DateTime _ago({int minutes = 0, int hours = 0, int days = 0}) => DateTime.now()
    .subtract(Duration(minutes: minutes, hours: hours, days: days));

List<Listing> seedListings() => [
  // 3.14 · Giriş yapan kullanıcının kendi ilanı (sahip görünümünü denemek için).
  Listing(
    id: 'own1',
    kind: ListingKind.ilan,
    title: 'Fizik 1 soru bankası',
    category: ListingCategory.book,
    condition: ListingCondition.lightlyUsed,
    mode: ListingMode.lend,
    price: 20,
    priceUnit: PriceUnit.daily,
    ownerName: 'Elif Y.',
    ownerId: 'u-elif',
    postedAt: _ago(days: 6),
    description: 'Çözümlü soru bankası, temiz kullanıldı.',
    availableFrom: DateTime(DateTime.now().year, 11, 10),
    availableTo: DateTime(DateTime.now().year, 11, 24),
    photos: const [''],
    pickupPlace: 'Kütüphane girişi',
  ),
  Listing(
    id: 'l1',
    favoriteCount: 12,
    kind: ListingKind.ilan,
    title: 'Casio fx-991EX hesap makinesi',
    category: ListingCategory.electronics,
    condition: ListingCondition.lightlyUsed,
    mode: ListingMode.lend,
    ownerName: 'Mert Y.',
    ownerId: 'u-mert',
    postedAt: _ago(hours: 2),
    description: 'Sınav haftası için ödünç verebilirim.',
    availableFrom: DateTime(DateTime.now().year, 11, 10),
    availableTo: DateTime(DateTime.now().year, 11, 24),
  ),
  Listing(
    id: 'l2',
    favoriteCount: 7,
    kind: ListingKind.ilan,
    title: 'Calculus ders kitabı',
    category: ListingCategory.book,
    condition: ListingCondition.used,
    mode: ListingMode.sell,
    price: 150,
    ownerName: 'Zeynep A.',
    ownerId: 'u-zeynep-a',
    postedAt: _ago(days: 1),
  ),
  Listing(
    id: 'l3',
    favoriteCount: 4,
    kind: ListingKind.ilan,
    title: 'Yoga matı',
    category: ListingCategory.sports,
    condition: ListingCondition.lightlyUsed,
    mode: ListingMode.lend,
    ownerName: 'Oğuz E.',
    ownerId: 'u-oguz',
    postedAt: _ago(days: 1, hours: 3),
  ),
  Listing(
    id: 'l4',
    favoriteCount: 2,
    kind: ListingKind.ilan,
    title: 'Uzatma kablosu',
    category: ListingCategory.dorm,
    condition: ListingCondition.lightlyUsed,
    mode: ListingMode.lend,
    ownerName: 'Selin T.',
    ownerId: 'u-selin',
    postedAt: _ago(days: 1, hours: 5),
  ),
  Listing(
    id: 'l5',
    favoriteCount: 9,
    kind: ListingKind.ilan,
    title: 'Arduino başlangıç seti',
    category: ListingCategory.electronics,
    condition: ListingCondition.brandNew,
    mode: ListingMode.sell,
    price: 300,
    ownerName: 'Burak Ö.',
    ownerId: 'u-burak',
    postedAt: _ago(days: 2),
  ),
  Listing(
    id: 'l6',
    favoriteCount: 3,
    kind: ListingKind.ilan,
    title: 'Kamp sandalyesi',
    category: ListingCategory.sports,
    condition: ListingCondition.lightlyUsed,
    mode: ListingMode.lend,
    ownerName: 'Deniz K.',
    ownerId: 'u-deniz',
    postedAt: _ago(days: 3),
  ),
  Listing(
    id: 'l7',
    favoriteCount: 1,
    kind: ListingKind.ilan,
    title: 'Basketbol topu',
    category: ListingCategory.sports,
    condition: ListingCondition.used,
    mode: ListingMode.lend,
    ownerName: 'Can D.',
    ownerId: 'u-can',
    postedAt: _ago(days: 4),
  ),
  // Satılmış, favorilerde duran ilan (2.19 · Favorilerim).
  Listing(
    id: 'l8',
    favoriteCount: 3,
    kind: ListingKind.ilan,
    title: 'Bisiklet kaskı',
    category: ListingCategory.sports,
    condition: ListingCondition.used,
    mode: ListingMode.sell,
    price: 250,
    ownerName: 'Ali R.',
    ownerId: 'u-ali',
    postedAt: _ago(days: 12),
    soldAt: DateTime(DateTime.now().year, 11, 6),
    isFavorite: true,
    favoritedAt: _ago(days: 7),
  ),
  Listing(
    id: 'n1',
    favoriteCount: 5,
    kind: ListingKind.ihtiyac,
    title: 'Thomas Calculus 1. cilt',
    category: ListingCategory.book,
    mode: ListingMode.lend,
    ownerName: 'Ayşe K.',
    ownerId: 'u-ayse',
    postedAt: _ago(hours: 5),
    description: 'Final haftası için 2 haftalığına ödünç alabilirim.',
    urgency: Urgency.thisWeek,
  ),
  Listing(
    id: 'n2',
    favoriteCount: 8,
    kind: ListingKind.ihtiyac,
    title: 'Lehim istasyonu',
    category: ListingCategory.electronics,
    mode: ListingMode.lend,
    price: 30,
    priceUnit: PriceUnit.daily,
    ownerName: 'Mert Y.',
    ownerId: 'u-mert',
    postedAt: _ago(days: 1),
    urgency: Urgency.urgent,
  ),
  Listing(
    id: 'n3',
    favoriteCount: 2,
    kind: ListingKind.ihtiyac,
    title: 'Su ısıtıcısı',
    category: ListingCategory.dorm,
    mode: ListingMode.lend,
    ownerName: 'Selin T.',
    ownerId: 'u-selin',
    postedAt: _ago(days: 2),
    urgency: Urgency.flexible,
  ),
  Listing(
    id: 'n4',
    favoriteCount: 1,
    kind: ListingKind.ihtiyac,
    title: 'Voleybol topu',
    category: ListingCategory.sports,
    mode: ListingMode.lend,
    ownerName: 'Burak Ö.',
    ownerId: 'u-burak',
    postedAt: _ago(days: 3),
    urgency: Urgency.flexible,
  ),
];

List<Chat> seedChats() => [
  Chat(
    id: 'c1',
    peerName: 'Mert Y.',
    peerInitials: 'MY',
    peerTone: AvatarTone.info,
    listingTitle: 'Fizik 1 soru bankası',
    listingKind: ListingKind.ilan,
    unread: 1,
    messages: [
      Message(
        id: 'm1',
        text: 'Bir haftalığına alabilir miyim?',
        sentAt: _ago(minutes: 30),
        fromMe: false,
        kind: MessageKind.response,
      ),
    ],
  ),
  Chat(
    id: 'c2',
    peerName: 'Ayşe K.',
    peerInitials: 'AK',
    peerTone: AvatarTone.error,
    listingTitle: 'Thomas Calculus 1. cilt',
    listingKind: ListingKind.ihtiyac,
    unread: 1,
    messages: [
      Message(
        id: 'm2',
        text: 'Yarın 12’de olur mu?',
        sentAt: _ago(hours: 1, minutes: 50),
        fromMe: false,
      ),
    ],
  ),
  Chat(
    id: 'c3',
    peerName: 'Oğuz E.',
    peerInitials: 'OE',
    peerTone: AvatarTone.success,
    listingTitle: 'Yoga matı',
    listingKind: ListingKind.ilan,
    agreement: Agreement(
      place: 'Kütüphane',
      from: DateTime(DateTime.now().year, 11, 3),
      to: DateTime(DateTime.now().year, 11, 10),
      price: null,
    ),
    messages: [
      Message(
        id: 'm3',
        text: 'Bir haftalığına alabilir miyim?',
        sentAt: _ago(days: 3, hours: 2),
        fromMe: true,
        kind: MessageKind.response,
        accepted: true,
      ),
      Message(id: 'm4', text: 'Anlaştık', sentAt: _ago(days: 3), fromMe: false),
    ],
  ),
  Chat(
    id: 'c4',
    peerName: 'Zeynep A.',
    peerInitials: 'ZA',
    peerTone: AvatarTone.warning,
    listingTitle: 'Masa lambası',
    listingKind: ListingKind.ilan,
    messages: [
      Message(
        id: 'm5',
        text: 'Lambayı yarın getiririm',
        sentAt: _ago(days: 1, hours: 1),
        fromMe: false,
      ),
    ],
  ),
];

List<AppNotification> seedNotifications() => [
  AppNotification(
    id: 'b1',
    type: NotificationType.overdue,
    createdAt: _ago(days: 1),
    peerName: 'Oğuz E.',
    peerInitials: 'OE',
    peerTone: AvatarTone.success,
    itemTitle: 'Yoga matı',
    daysLate: 1,
  ),
  AppNotification(
    id: 'b2',
    type: NotificationType.dueSoon,
    createdAt: _ago(hours: 6),
    peerName: 'Zeynep A.',
    peerInitials: 'ZA',
    peerTone: AvatarTone.warning,
    itemTitle: 'Masa lambası',
    isRead: true,
  ),
  AppNotification(
    id: 'b3',
    type: NotificationType.response,
    createdAt: _ago(minutes: 30),
    peerName: 'Mert Y.',
    peerInitials: 'MY',
    peerTone: AvatarTone.info,
    itemTitle: 'Fizik 1 soru bankası',
  ),
  AppNotification(
    id: 'b4',
    type: NotificationType.message,
    createdAt: _ago(hours: 1, minutes: 50),
    peerName: 'Ayşe K.',
    peerInitials: 'AK',
    peerTone: AvatarTone.error,
    messageText: 'Yarın 12’de kütüphanede olur mu?',
  ),
  AppNotification(
    id: 'b5',
    type: NotificationType.accepted,
    createdAt: _ago(days: 3),
    peerName: 'Oğuz E.',
    peerInitials: 'OE',
    peerTone: AvatarTone.success,
    itemTitle: 'Yoga matı',
    isRead: true,
  ),
];

List<Loan> seedLoans() => [
  Loan(
    id: 'o1',
    title: 'Darbeli matkap',
    peerName: 'Can D.',
    direction: LoanDirection.borrowed,
    status: LoanStatus.overdue,
    date: DateTime(DateTime.now().year, 11, 7),
    daysLate: 1,
  ),
  Loan(
    id: 'o2',
    title: 'Grafik hesap makinesi',
    peerName: 'Zeynep T.',
    direction: LoanDirection.borrowed,
    status: LoanStatus.onLoan,
    date: DateTime(DateTime.now().year, 11, 14),
  ),
  Loan(
    id: 'o3',
    title: 'Kamp sandalyesi',
    peerName: 'Deniz K.',
    direction: LoanDirection.borrowed,
    status: LoanStatus.awaitingHandover,
    date: DateTime(DateTime.now().year, 11, 21, 14),
  ),
  Loan(
    id: 'o4',
    title: 'Calculus ders kitabı',
    peerName: 'Ayşe K.',
    direction: LoanDirection.lent,
    status: LoanStatus.onLoan,
    date: DateTime(DateTime.now().year, 11, 18),
  ),
  Loan(
    id: 'o5',
    title: 'Uzatma kablosu',
    peerName: 'Selin T.',
    direction: LoanDirection.lent,
    status: LoanStatus.returned,
    date: DateTime(DateTime.now().year, 10, 30),
  ),
  Loan(
    id: 'o6',
    title: 'Yoga matı',
    peerName: 'Mert Y.',
    direction: LoanDirection.lent,
    status: LoanStatus.returned,
    date: DateTime(DateTime.now().year, 10, 12),
  ),
];

// ── Giriş için mock hesaplar (sadece bunlar giriş yapabilir) ──

/// Test hesabı için okul (diğer okullar `assets/data/tr_universities.json`).
const Community mockMarmara = Community(
  id: 'marmara',
  name: 'Marmara Üniversitesi',
  shortName: 'MÜ',
);

/// Mock kayıtlı hesap. Hepsinin şifresi [mockPassword].
class MockAccount {
  const MockAccount({
    required this.email,
    required this.user,
    this.verified = true,
    this.password = mockPassword,
  });

  final String email;
  final String password;
  final bool verified;
  final AppUser user;
}

const String mockPassword = 'sifre123';

AppUser _teamUser(String id, String short, Community community) => AppUser(
  id: id,
  displayName: short,
  shortName: short,
  email: '',
  community: community,
  department: '',
  bio: '',
  rating: 0,
  transactions: 0,
  onTimeRate: 0,
);

/// Ekip test hesapları + farklı okuldan bir hesap. Elif, mevcut [mockUser]
/// verisiyle açılır (profil/ödünç mock'ları ona bağlı).
final List<MockAccount> mockAccounts = [
  MockAccount(
    email: 'eda@std.yildiz.edu.tr',
    user: _teamUser('u-eda', 'Eda H.', mockCommunity),
  ),
  MockAccount(
    email: 'emine@yildiz.edu.tr',
    user: _teamUser('u-emine', 'Emine B.', mockCommunity),
  ),
  const MockAccount(email: 'elif@std.yildiz.edu.tr', user: mockUser),
  MockAccount(
    email: 'sudem@yildiz.edu.tr',
    verified: false, // doğrulanmamış hesap (1.04)
    user: _teamUser('u-sudem', 'Sudem Y.', mockCommunity),
  ),
  MockAccount(
    email: 'sena@std.yildiz.edu.tr',
    user: _teamUser('u-sena', 'Sena G.', mockCommunity),
  ),
  MockAccount(
    email: 'test@std.marmara.edu.tr',
    user: _teamUser('u-test', 'Test M.', mockMarmara),
  ),
];

/// 3.14 / 3.15 · Örnek yanıtlar: yalnızca belirli iki kayıtta (sahibin
/// görünümünü denemek için) ve yeni açılanlarda boş.
List<ListingResponse> seedResponses(Listing? l) {
  if (l == null) return const [];
  DateTime ago({int minutes = 0, int hours = 0}) =>
      DateTime.now().subtract(Duration(minutes: minutes, hours: hours));
  if (l.id == 'own1') {
    return [
      ListingResponse(
        id: 'r1',
        name: 'Mert Y.',
        text:
            'Merhaba Elif, fizik 1 soru bankanla ilgileniyorum, ihtiyacım var.',
        at: ago(minutes: 20),
      ),
      ListingResponse(
        id: 'r2',
        name: 'Zeynep A.',
        text: 'Vize haftası için 1 haftalığına alabilir miyim?',
        at: ago(hours: 2),
      ),
    ];
  }
  if (l.kind == ListingKind.ihtiyac && l.title == 'Calculus ders kitabı') {
    return [
      ListingResponse(
        id: 'r3',
        name: 'Mert Y.',
        text: 'Merhaba Ayşe, aradığın calculus ders kitabı bende var. Ne zaman uygun olursun?',
        at: ago(minutes: 35),
      ),
      ListingResponse(
        id: 'r4',
        name: 'Can D.',
        text: 'Bende 2. baskısı var, işini görürse yarın getirebilirim.',
        at: ago(hours: 1),
      ),
    ];
  }
  return const [];
}
