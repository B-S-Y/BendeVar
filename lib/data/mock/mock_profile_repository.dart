import 'dart:async';
import 'dart:math';

import '../models/models.dart';
import '../models/profile_models.dart';
import '../repositories/profile_repository.dart';
import 'mock_data.dart';

/// Bellekte profil ve işlem verisi (Kişi 5). Tarihler bugüne göre kurulur;
/// içerik (eşya, kişi, yer) kullanıcı içeriği sayılır ve çevrilmez.
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository({DateTime Function()? clock})
    : _now = clock ?? DateTime.now {
    // Örnek veri kapalıyken (varsayılan) işlem ve ihtiyaç listesi boş başlar.
    _deals = MockSeed.enabled ? List.of(_seedDeals(_now())) : <Deal>[];
    _needs = MockSeed.enabled ? List.of(_seedNeeds()) : <MyNeed>[];
  }

  static const Duration _latency = Duration(milliseconds: 200);

  /// Teslim noktası seçenekleri (5.02, 5.09).
  static const List<String> _points = [
    'Kütüphane önü',
    'Yemekhane',
    'Davutpaşa yurdu',
  ];

  final DateTime Function() _now;
  final StreamController<void> _ctrl = StreamController<void>.broadcast();
  final Map<String, ProfileDetails> _details = {};
  final Random _random = Random();
  late List<Deal> _deals;
  late List<MyNeed> _needs;
  int _seq = 0;

  void _emit() => _ctrl.add(null);

  @override
  Stream<void> watch() => _ctrl.stream;

  // ── 5.01 / 5.02 ──

  @override
  Future<ProfileDetails> details(AppUser user) async {
    await Future<void>.delayed(_latency);
    return _details[user.id] ??
        ProfileDetails.fromUser(user).copyWith(
          deliveryPoints: MockSeed.enabled
              ? const ['Kütüphane önü', 'Yemekhane']
              : const [],
        );
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    await Future<void>.delayed(_latency);
    _details[userId] = details;
    _emit();
  }

  @override
  Future<List<String>> deliveryPointOptions() async => _points;

  @override
  Future<List<ProfilePending>> pending() async {
    await Future<void>.delayed(_latency);
    final now = _now();
    return [
      for (final n in _needs)
        if (!n.closed &&
            n.responses.any((r) => r.status == ResponseStatus.fresh))
          ProfilePending(
            kind: PendingProfileKind.newResponses,
            itemTitle: n.title,
            count: n.responses
                .where((r) => r.status == ResponseStatus.fresh)
                .length,
          ),
      for (final d in _deals)
        if (d.status == DealStatus.overdue)
          ProfilePending(
            kind: PendingProfileKind.overdue,
            itemTitle: d.title,
            daysLate: d.daysLate(now),
            targetId: d.id,
          ),
      for (final d in _deals)
        if (d.isBorrowed && d.status == DealStatus.awaitingHandover)
          ProfilePending(
            kind: PendingProfileKind.handover,
            itemTitle: d.title,
            when: d.handoverAt,
            targetId: d.id,
          ),
    ];
  }

  /// Mock: sayılar kullanıcı modelinden ([AppUser]) gelir.
  @override
  Future<ProfileStats?> stats() async => null;

  @override
  bool get sampleScan => true;

  // ── 5.03 ──

  @override
  Future<ReviewSummary> mySummary() async {
    await Future<void>.delayed(_latency);
    if (!MockSeed.enabled) {
      return const ReviewSummary(
        average: 0,
        count: 0,
        distribution: [0, 0, 0, 0, 0],
      );
    }
    return const ReviewSummary(
      average: 4.8,
      count: 18,
      distribution: [15, 2, 1, 0, 0],
      tagCounts: {
        ReviewTag.onTime: 12,
        ReviewTag.careful: 9,
        ReviewTag.goodCommunication: 7,
      },
    );
  }

  @override
  Future<List<Review>> myReviews() async {
    await Future<void>.delayed(_latency);
    if (!MockSeed.enabled) return <Review>[];
    final y = _now().year;
    return [
      Review(
        authorName: 'Zeynep T.',
        stars: 5,
        role: ReviewerRole.lent,
        itemPhrase: 'Valizini',
        date: DateTime(y, 10, 28),
        text: 'Valizi tertemiz ve söylediği saatte geri getirdi, teşekkürler!',
      ),
      Review(
        authorName: 'Can D.',
        stars: 4,
        role: ReviewerRole.borrowed,
        itemPhrase: 'Matkabını',
        date: DateTime(y, 10, 15),
        text: 'İletişimi çok iyiydi, buluşma noktasına zamanında geldi.',
      ),
      Review(
        authorName: 'Mert Y.',
        stars: 5,
        role: ReviewerRole.borrowed,
        itemPhrase: 'Hesap makinesini',
        date: DateTime(y, 10, 2),
        text:
            'Zamanında geri getirdi, günlük ücreti de IBAN ile hemen gönderdi.',
      ),
    ];
  }

  // ── 5.04–5.06 ──

  static const Map<String, (String, String, double, int, String)> _people = {
    'Zeynep T.': (
      'Zeynep Tunç',
      'Endüstri Mühendisliği',
      4.9,
      31,
      'Kampa çok giderim; çadır ve kask paylaşabilirim.',
    ),
    'Can D.': ('Can Demir', 'Makine Mühendisliği', 4.7, 14, ''),
    'Deniz K.': ('Deniz Kaya', 'Bilgisayar Mühendisliği', 4.8, 22, ''),
    'Burak S.': ('Burak Sezer', 'İnşaat Mühendisliği', 4.6, 9, ''),
    'Mert Y.': ('Mert Yılmaz', 'Elektrik Mühendisliği', 4.5, 17, ''),
    'Ece A.': ('Ece Arslan', 'Mimarlık', 4.9, 6, ''),
    'Ali R.': ('Ali Rıza', 'Fizik', 4.4, 3, ''),
  };

  @override
  Future<PublicProfile> publicProfile(String name) async {
    await Future<void>.delayed(_latency);
    final p = MockSeed.enabled ? _people[name] : null;
    if (name == 'Zeynep T.' && p != null) {
      final y = _now().year;
      return PublicProfile(
        name: name,
        fullName: p.$1,
        department: p.$2,
        communityShort: 'YTÜ',
        rating: p.$3,
        transactions: p.$4,
        bio: p.$5,
        items: const [
          PublicItem(title: 'Kamp çadırı (2 kişilik)', dailyPrice: 50),
          PublicItem(title: 'Bisiklet kaskı'),
          PublicItem(title: 'Grafik hesap makinesi', dailyPrice: 20),
          PublicItem(title: 'French press'),
        ],
        needs: const [
          PublicNeed(
            title: 'Laptop standı lazım',
            days: 3,
            urgency: Urgency.thisWeek,
          ),
          PublicNeed(title: 'Uzatma kablosu', days: 1, urgency: Urgency.urgent),
        ],
        summary: const ReviewSummary(
          average: 4.9,
          count: 27,
          distribution: [24, 2, 1, 0, 0],
        ),
        reviews: [
          Review(
            authorName: 'Elif Y.',
            stars: 5,
            role: ReviewerRole.borrowed,
            itemPhrase: 'Kamp çadırını',
            date: DateTime(y, 10, 20),
            text: 'Çadır eksiksiz ve temizdi, çok yardımcı oldu.',
          ),
          Review(
            authorName: 'Burak S.',
            stars: 5,
            role: ReviewerRole.borrowed,
            itemPhrase: 'Hesap makinesini',
            date: DateTime(y, 10, 3),
            text: 'Hızlı ve güvenilir, tavsiye ederim.',
          ),
        ],
      );
    }
    final rating = p?.$3 ?? 0;
    return PublicProfile(
      name: name,
      fullName: p?.$1 ?? name,
      department: p?.$2 ?? '',
      communityShort: 'YTÜ',
      rating: rating,
      transactions: p?.$4 ?? 0,
      bio: p?.$5 ?? '',
      items: const [],
      needs: const [],
      summary: ReviewSummary(
        average: rating,
        count: 0,
        distribution: const [0, 0, 0, 0, 0],
      ),
      reviews: const [],
    );
  }

  // ── 5.07–5.14, 5.17 ──

  @override
  Future<List<Deal>> deals() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_deals);
  }

  @override
  Future<Deal?> deal(String id) async {
    await Future<void>.delayed(_latency);
    return _byId(id);
  }

  Deal? _byId(String id) {
    for (final d in _deals) {
      if (d.id == id) return d;
    }
    return null;
  }

  void _replace(Deal next) {
    final i = _deals.indexWhere((d) => d.id == next.id);
    if (i < 0) return;
    _deals[i] = next;
    _emit();
  }

  @override
  Future<void> requestEarlyReturn(String id, EarlyReturnRequest request) async {
    await Future<void>.delayed(_latency);
    final d = _byId(id);
    if (d != null) _replace(d.copyWith(earlyReturn: request));
  }

  @override
  Future<void> answerEarlyReturn(String id, {required bool accept}) async {
    await Future<void>.delayed(_latency);
    final d = _byId(id);
    final r = d?.earlyReturn;
    if (d == null || r == null) return;
    _replace(
      accept
          ? d.copyWith(dueAt: r.at, place: r.place, clearEarlyReturn: true)
          : d.copyWith(clearEarlyReturn: true),
    );
  }

  @override
  Future<void> sendReminder(String id) async {
    await Future<void>.delayed(_latency);
  }

  @override
  Future<void> reportIssue(
    String id,
    IssueKind kind,
    String description, {
    List<String> photos = const [],
  }) async {
    await Future<void>.delayed(_latency);
  }

  /// Mock: engellenen adlar (Ayarlar'daki mock liste ayrı tutulur).
  final Set<String> blocked = {};

  @override
  Future<void> blockUser(String name) async {
    await Future<void>.delayed(_latency);
    blocked.add(name);
  }

  @override
  Future<void> reportUser(
    String name,
    UserReportReason reason,
    String description,
  ) async {
    await Future<void>.delayed(_latency);
  }

  @override
  Future<String> issueCode(String id) async {
    await Future<void>.delayed(_latency);
    return List.generate(6, (_) => _random.nextInt(10)).join();
  }

  /// Mock: 6 haneli her kod geçerli sayılır (karşı tarafın ekranı yok).
  @override
  Future<CodeStep> confirmCode(String id, String code) async {
    await Future<void>.delayed(_latency);
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const InvalidCodeException();
    }
    return _advance(id);
  }

  @override
  Future<CodeStep> peerConfirmed(String id) async {
    await Future<void>.delayed(_latency);
    return _advance(id);
  }

  /// Teslim bekleniyorsa teslim edilir; ödünçteyse iade edilip kapanır.
  CodeStep _advance(String id) {
    final d = _byId(id);
    if (d == null) return CodeStep.giveBack;
    final now = _now();
    if (d.status == DealStatus.awaitingHandover) {
      final days = d.durationDays;
      _replace(
        d.copyWith(
          status: DealStatus.onLoan,
          handoverAt: now,
          dueAt: now.add(Duration(days: days)),
        ),
      );
      return CodeStep.handover;
    }
    _replace(
      d.copyWith(
        status: DealStatus.completed,
        returnedAt: now,
        clearEarlyReturn: true,
      ),
    );
    return CodeStep.giveBack;
  }

  @override
  Future<void> rate(String id, MyReview review) async {
    await Future<void>.delayed(_latency);
    final d = _byId(id);
    if (d != null) _replace(d.copyWith(myReview: review));
  }

  // ── 5.15 / 5.16 ──

  @override
  Future<List<MyNeed>> needs() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_needs);
  }

  @override
  Future<String> acceptResponse(String needId, String responseId) async {
    await Future<void>.delayed(_latency);
    final i = _needs.indexWhere((n) => n.id == needId);
    if (i < 0) throw StateError('need');
    final need = _needs[i];
    final r = need.responses.firstWhere((x) => x.id == responseId);
    final now = _now();
    final handover = DateTime(now.year, now.month, now.day + 2, 14);
    final deal = Deal(
      id: 'd-new-${_seq++}',
      title: need.title,
      peerName: r.peerName,
      peerFullName: r.peerFullName,
      peerRating: r.peerRating,
      direction: LoanDirection.borrowed,
      status: DealStatus.awaitingHandover,
      agreedAt: now,
      handoverAt: handover,
      dueAt: handover.add(Duration(days: r.days)),
      place: r.place ?? _points.first,
      price: r.price,
      priceUnit: r.isFree ? null : PriceUnit.daily,
    );
    _deals.insert(0, deal);
    _needs[i] = need.copyWith(closed: true);
    _emit();
    return deal.id;
  }

  @override
  Future<void> rejectResponse(String needId, String responseId) async {
    await Future<void>.delayed(_latency);
    final i = _needs.indexWhere((n) => n.id == needId);
    if (i < 0) return;
    final need = _needs[i];
    _needs[i] = need.copyWith(
      responses: need.responses.where((r) => r.id != responseId).toList(),
    );
    _emit();
  }

  // ── Seed ──

  static DateTime _day(
    DateTime now,
    int offset, [
    int hour = 12,
    int min = 0,
  ]) => DateTime(now.year, now.month, now.day + offset, hour, min);

  static List<Deal> _seedDeals(DateTime now) => [
    // Aldıklarım (5.07)
    Deal(
      id: 'd1',
      title: 'Darbeli matkap',
      peerName: 'Can D.',
      peerFullName: 'Can Demir',
      peerRating: 4.7,
      direction: LoanDirection.borrowed,
      status: DealStatus.overdue,
      agreedAt: _day(now, -9),
      handoverAt: _day(now, -8),
      dueAt: _day(now, -1, 18),
      place: 'Kütüphane önü',
    ),
    Deal(
      id: 'd2',
      title: 'Grafik hesap makinesi',
      peerName: 'Zeynep T.',
      peerFullName: 'Zeynep Tunç',
      peerRating: 4.9,
      direction: LoanDirection.borrowed,
      status: DealStatus.onLoan,
      agreedAt: _day(now, -6),
      handoverAt: _day(now, -5),
      dueAt: _day(now, 6, 18),
      place: 'Kütüphane önü',
      price: 20,
      priceUnit: PriceUnit.daily,
      payment: PaymentMethod.iban,
    ),
    Deal(
      id: 'd3',
      title: 'Yoga matı',
      peerName: 'Deniz K.',
      peerFullName: 'Deniz Kaya',
      peerRating: 4.8,
      direction: LoanDirection.borrowed,
      status: DealStatus.awaitingHandover,
      agreedAt: _day(now, -1),
      handoverAt: _day(now, 2, 14),
      dueAt: _day(now, 5, 14),
      place: 'Kütüphane önü',
    ),
    // Verdiklerim (5.08)
    Deal(
      id: 'd4',
      title: 'Kamp çadırı',
      peerName: 'Deniz K.',
      peerFullName: 'Deniz Kaya',
      peerRating: 4.8,
      direction: LoanDirection.lent,
      status: DealStatus.onLoan,
      agreedAt: _day(now, -4),
      handoverAt: _day(now, -3),
      dueAt: _day(now, 0, 18),
      place: 'Kütüphane önü',
      price: 50,
      priceUnit: PriceUnit.daily,
    ),
    Deal(
      id: 'd5',
      title: 'Masa lambası',
      peerName: 'Burak S.',
      peerFullName: 'Burak Sezer',
      peerRating: 4.6,
      direction: LoanDirection.lent,
      status: DealStatus.onLoan,
      agreedAt: _day(now, -4),
      handoverAt: _day(now, -3),
      dueAt: _day(now, 4, 18),
      place: 'Yemekhane önü',
      price: 10,
      priceUnit: PriceUnit.daily,
      earlyReturn: EarlyReturnRequest(
        at: _day(now, 1, 12),
        place: 'Yemekhane önü',
      ),
    ),
    Deal(
      id: 'd6',
      title: 'Bisiklet kaskı',
      peerName: 'Mert Y.',
      peerFullName: 'Mert Yılmaz',
      peerRating: 4.5,
      direction: LoanDirection.lent,
      status: DealStatus.awaitingHandover,
      agreedAt: _day(now, -1),
      handoverAt: _day(now, 3, 12, 30),
      dueAt: _day(now, 10, 12, 30),
      place: 'Kütüphane önü',
    ),
    // Geçmiş (5.13, 5.17)
    Deal(
      id: 'h1',
      title: 'Darbeli matkap',
      peerName: 'Can D.',
      peerFullName: 'Can Demir',
      peerRating: 4.7,
      direction: LoanDirection.borrowed,
      status: DealStatus.completed,
      agreedAt: _day(now, -30),
      handoverAt: _day(now, -29),
      dueAt: _day(now, -23),
      returnedAt: _day(now, -22),
      place: 'Kütüphane önü',
      myReview: const MyReview(
        stars: 4,
        text: 'İletişimi iyiydi, iade biraz gecikti.',
        tags: {ReviewTag.careful, ReviewTag.goodCommunication},
      ),
    ),
    Deal(
      id: 'h2',
      title: 'Valiz',
      peerName: 'Zeynep T.',
      peerFullName: 'Zeynep Tunç',
      peerRating: 4.9,
      direction: LoanDirection.borrowed,
      status: DealStatus.completed,
      agreedAt: _day(now, -36),
      handoverAt: _day(now, -35),
      dueAt: _day(now, -32),
      returnedAt: _day(now, -32),
      place: 'Davutpaşa yurdu',
    ),
    Deal(
      id: 'h3',
      title: 'Grafik hesap makinesi',
      peerName: 'Mert Y.',
      peerFullName: 'Mert Yılmaz',
      peerRating: 4.5,
      direction: LoanDirection.lent,
      status: DealStatus.completed,
      agreedAt: _day(now, -60),
      handoverAt: _day(now, -59),
      dueAt: _day(now, -56),
      returnedAt: _day(now, -56),
      place: 'Kütüphane önü',
      price: 20,
      priceUnit: PriceUnit.daily,
      payment: PaymentMethod.iban,
    ),
    Deal(
      id: 'h4',
      title: 'French press',
      peerName: 'Ece A.',
      peerFullName: 'Ece Arslan',
      peerRating: 4.9,
      direction: LoanDirection.lent,
      status: DealStatus.completed,
      agreedAt: _day(now, -70),
      handoverAt: _day(now, -69),
      dueAt: _day(now, -66),
      returnedAt: _day(now, -66),
      place: 'Yemekhane',
    ),
    Deal(
      id: 'h5',
      title: 'Çalışma lambası',
      peerName: 'Ali R.',
      peerFullName: 'Ali Rıza',
      peerRating: 4.4,
      direction: LoanDirection.borrowed,
      status: DealStatus.cancelled,
      agreedAt: _day(now, -75),
      handoverAt: _day(now, -74),
      dueAt: _day(now, -70),
      place: 'Kütüphane önü',
    ),
  ];

  static List<MyNeed> _seedNeeds() => const [
    MyNeed(
      id: 'n1',
      title: 'Kamp sandalyesi',
      days: 3,
      responses: [
        NeedResponse(
          id: 'r1',
          peerName: 'Deniz K.',
          peerFullName: 'Deniz Kaya',
          peerRating: 4.8,
          status: ResponseStatus.fresh,
          days: 3,
          place: 'Kütüphane önü',
          note: 'Hafta sonu kullanmıyorum, rahatça alabilirsin.',
        ),
        NeedResponse(
          id: 'r2',
          peerName: 'Mert Y.',
          peerFullName: 'Mert Yılmaz',
          peerRating: 4.5,
          status: ResponseStatus.negotiating,
          days: 3,
          price: 20,
          note: '',
        ),
        NeedResponse(
          id: 'r3',
          peerName: 'Ali R.',
          peerFullName: 'Ali Rıza',
          peerRating: 4.4,
          status: ResponseStatus.fresh,
          days: 2,
          place: 'Yemekhane',
          note: 'Bende iki tane var, birini verebilirim.',
        ),
      ],
    ),
    MyNeed(id: 'n2', title: 'Projeksiyon cihazı', days: 1, responses: []),
  ];
}
