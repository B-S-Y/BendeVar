import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/photo_data.dart';
import '../models/models.dart';
import '../models/profile_models.dart';
import '../repositories/profile_repository.dart';
import 'deal_writer.dart';
import 'firebase_chat_mappers.dart'
    show ChatPaths, ResponseState, blockedEntryToMap;
import 'firebase_listing_mappers.dart' show ListingPaths, ListingStatus;
import 'firebase_mappers.dart' show FirePaths, shortNameOf;
import 'firebase_profile_mappers.dart';
import 'notification_writer.dart';

/// Profil ve işlem yönetimi (Kişi 5 · 5.01–5.23) Firestore'da. Şema:
/// `docs/FIRESTORE_KISI5.md`.
///
/// Oturum açan kullanıcı için şunlar canlı dinlenip bellekte tutulur; her
/// değişiklik [watch] akışına bildirilir, ViewModel'ler yeniden yükler:
/// - `users/{uid}`: profil bilgileri ve puan alanları
/// - `deals`: `members` dizisinde uid'si olan işlemler (Ödünçlerim, Geçmiş,
///   Bekleyenler, işlem detayı)
/// - `reviews`: `targetUid` = uid olan yorumlar (Değerlendirmelerim)
/// - `listings`: kendi ihtiyaçları + her birinin `responses` alt koleksiyonu
///   (İhtiyaçlarım ve karşılıklar)
///
/// Sunucu kodu (Cloud Functions) olmadığı için:
/// - Puan / işlem / zamanında iade sayıları herkesin kendi uygulamasında
///   hesaplanıp kendi `users` belgesine yazılır (başkasının belgesine yazmak
///   kurallara aykırı).
/// - İade yaklaşıyor / gecikti bildirimlerini ödünç verenin uygulaması,
///   uygulama açıldığında `NotificationWriter` ile gönderir.
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    NotificationWriter? notifications,
    DealWriter? dealWriter,
    DateTime Function()? clock,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _now = clock ?? DateTime.now {
    _notify = notifications ?? NotificationWriter(firestore: _db);
    _dealWriter = dealWriter ?? DealWriter(firestore: _db);
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final DateTime Function() _now;
  late final NotificationWriter _notify;
  late final DealWriter _dealWriter;

  /// Teslim noktası seçenekleri (5.02, 5.09). Topluluğa özel liste şemada
  /// yok; kullanıcının kaydettikleri de eklenir.
  static const List<String> basePoints = [
    'Kütüphane önü',
    'Yemekhane',
    'Davutpaşa yurdu',
  ];

  /// Kota için sorgu sınırları (Spark: günde 50.000 okuma).
  static const int dealLimit = 200;
  static const int reviewLimit = 200;
  static const int needLimit = 30;

  /// Profil fotoğrafı belgede veri dizisi olarak durur; `users` belgesi çok
  /// yerden okunduğu için üst sınır ilan fotoğraflarından düşük.
  static const int maxPhotoChars = 400000;

  /// Sorun bildiriminde en çok fotoğraf (5.14).
  static const int maxReportPhotos = 3;

  /// İlk verinin gelmesini en çok bu kadar bekler (ağ yoksa boş liste döner;
  /// veri gelince [watch] ile yeniden yüklenir).
  static const Duration firstLoadWait = Duration(seconds: 4);
  static const Duration readTimeout = Duration(seconds: 10);
  static const Duration writeTimeout = Duration(seconds: 15);

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _meSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _dealSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reviewSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _needSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _responseSubs = {};

  final StreamController<void> _ctrl = StreamController<void>.broadcast();

  String _uid = '';
  Map<String, dynamic>? _me;
  Map<String, Map<String, dynamic>> _dealDocs = {};
  List<Map<String, dynamic>> _reviewDocs = const [];
  Map<String, Map<String, dynamic>> _needDocs = {};
  final Map<String, Map<String, Map<String, dynamic>>> _responseDocs = {};

  /// Karşı tarafların ad soyad ve puanı (`users` belgesinden, bir kez okunur).
  final Map<String, _Person> _people = {};
  final Set<String> _peopleLoading = {};

  /// Bu oturumda gönderilen hatırlatmalar (anlık çift gönderimi önler).
  final Set<String> _remindersSent = {};

  Completer<void> _dealsReady = Completer<void>();
  Completer<void> _reviewsReady = Completer<void>();
  Completer<void> _needsReady = Completer<void>();
  bool _dealsLoaded = false;
  bool _reviewsLoaded = false;

  CollectionReference<Map<String, dynamic>> get _deals =>
      _db.collection(ProfilePaths.deals);

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection(FirePaths.users).doc(uid);

  String get _myShortName {
    final n = _me?['shortName'];
    if (n is String && n.isNotEmpty) return n;
    return _auth.currentUser?.displayName ?? '';
  }

  static void _logError(Object e) => debugPrint('[profile] hata: $e');

  void _emit() {
    if (!_ctrl.isClosed) _ctrl.add(null);
  }

  /// Yazmayı bekletmeden başlatır; hata günlüğe yazılır.
  void _fire(Future<void> write) {
    unawaited(write.catchError(_logError));
  }

  static Future<void> _wait(Completer<void> c) =>
      c.future.timeout(firstLoadWait, onTimeout: () {});

  // ── Oturum ve dinleyiciler ────────────────────────────────────────────────

  void _onAuth(User? user) {
    final uid = user?.uid ?? '';
    if (uid == _uid) return;
    _stopAll();
    _uid = uid;
    if (uid.isEmpty) {
      _emit();
      return;
    }
    _meSub = _userRef(uid).snapshots().listen((snap) {
      _me = snap.data();
      _syncStats();
      _emit();
    }, onError: _logError);
    _dealSub = _deals
        .where('members', arrayContains: uid)
        .limit(dealLimit)
        .snapshots()
        .listen(
          (snap) {
            _dealDocs = {for (final d in snap.docs) d.id: d.data()};
            _dealsLoaded = true;
            if (!_dealsReady.isCompleted) _dealsReady.complete();
            _loadPeople([
              for (final d in _dealDocs.values) dealPeerOf(d, _uid),
            ]);
            _syncStats();
            _remindDue();
            _emit();
          },
          onError: (Object e) {
            _logError(e);
            if (!_dealsReady.isCompleted) _dealsReady.complete();
          },
        );
    _reviewSub = _db
        .collection(ProfilePaths.reviews)
        .where('targetUid', isEqualTo: uid)
        .limit(reviewLimit)
        .snapshots()
        .listen(
          (snap) {
            _reviewDocs = [for (final d in snap.docs) d.data()];
            _reviewsLoaded = true;
            if (!_reviewsReady.isCompleted) _reviewsReady.complete();
            _syncStats();
            _emit();
          },
          onError: (Object e) {
            _logError(e);
            if (!_reviewsReady.isCompleted) _reviewsReady.complete();
          },
        );
    // İki eşitlik süzgeci bileşik dizin istemez.
    _needSub = _db
        .collection(ListingPaths.listings)
        .where('ownerId', isEqualTo: uid)
        .where('kind', isEqualTo: ListingKind.ihtiyac.name)
        .limit(needLimit)
        .snapshots()
        .listen(
          (snap) {
            _needDocs = {for (final d in snap.docs) d.id: d.data()};
            if (!_needsReady.isCompleted) _needsReady.complete();
            _syncResponseListeners();
            _emit();
          },
          onError: (Object e) {
            _logError(e);
            if (!_needsReady.isCompleted) _needsReady.complete();
          },
        );
  }

  void _syncResponseListeners() {
    for (final id in _responseSubs.keys.toList()) {
      if (!_needDocs.containsKey(id)) {
        _responseSubs.remove(id)?.cancel();
        _responseDocs.remove(id);
      }
    }
    for (final id in _needDocs.keys) {
      _responseSubs.putIfAbsent(
        id,
        () => _db
            .collection(ListingPaths.listings)
            .doc(id)
            .collection(ListingPaths.responses)
            .snapshots()
            .listen((snap) {
              _responseDocs[id] = {for (final d in snap.docs) d.id: d.data()};
              _loadPeople([for (final d in snap.docs) d.id]);
              _emit();
            }, onError: _logError),
      );
    }
  }

  void _stopAll() {
    _meSub?.cancel();
    _dealSub?.cancel();
    _reviewSub?.cancel();
    _needSub?.cancel();
    for (final s in _responseSubs.values) {
      s.cancel();
    }
    _meSub = null;
    _dealSub = null;
    _reviewSub = null;
    _needSub = null;
    _responseSubs.clear();
    _responseDocs.clear();
    _me = null;
    _dealDocs = {};
    _reviewDocs = const [];
    _needDocs = {};
    _people.clear();
    _peopleLoading.clear();
    _remindersSent.clear();
    _dealsLoaded = false;
    _reviewsLoaded = false;
    _dealsReady = Completer<void>();
    _reviewsReady = Completer<void>();
    _needsReady = Completer<void>();
  }

  /// Uygulama kapanırken dinleyicileri bırakır.
  Future<void> dispose() async {
    await _authSub?.cancel();
    _stopAll();
    await _ctrl.close();
  }

  /// Karşı tarafların ad soyad ve puanını bir kez okur.
  void _loadPeople(Iterable<String> uids) {
    for (final uid in uids) {
      if (uid.isEmpty || uid == _uid) continue;
      if (_people.containsKey(uid) || !_peopleLoading.add(uid)) continue;
      unawaited(
        _userRef(uid)
            .get()
            .timeout(readTimeout)
            .then((snap) {
              _people[uid] = _Person.fromMap(snap.data());
              _emit();
            })
            .catchError((Object e) {
              _logError(e);
            })
            .whenComplete(() => _peopleLoading.remove(uid)),
      );
    }
  }

  double _ratingOf(String uid) => _people[uid]?.rating ?? 0;

  List<Deal> get _dealList {
    final now = _now();
    final list = [
      for (final e in _dealDocs.entries)
        dealFromMap(
          e.key,
          e.value,
          _uid,
          peerRating: _ratingOf(dealPeerOf(e.value, _uid)),
          now: now,
        ),
    ]..sort((a, b) => b.agreedAt.compareTo(a.agreedAt));
    return list;
  }

  /// Kendi puan alanlarımı yorumlarımdan ve işlemlerimden hesaplayıp yazar
  /// (yalnızca değiştiyse).
  void _syncStats() {
    if (!_dealsLoaded || !_reviewsLoaded || _me == null || _uid.isEmpty) {
      return;
    }
    final s = statsOf(_dealList, summaryOf(_reviewDocs));
    if (statsMatch(_me, s)) return;
    _fire(_userRef(_uid).set(statsToMap(s), SetOptions(merge: true)));
  }

  /// 5.12 · İade yaklaşıyor / gecikti bildirimleri. Ödünç verenin uygulaması
  /// gönderir; gönderildiği işlem belgesine (`remindersSent`) yazılır, böylece
  /// her açılışta tekrar gitmez. Gecikme bildirimi günde bir yenilenir.
  void _remindDue() {
    final now = _now();
    for (final e in _dealDocs.entries) {
      final d = e.value;
      if (d['ownerId'] != _uid || d['reminderOn'] == false) continue;
      if (d['status'] != DealState.onLoan) continue;
      final deal = dealFromMap(e.key, d, _uid, now: now);
      final borrower = (d['borrowerId'] as String?) ?? deal.peerId;
      final sent = d['remindersSent'] is Map
          ? d['remindersSent'] as Map
          : const {};
      final late = deal.daysLate(now);
      if (late > 0) {
        final key = 'overdue_${e.key}_$late';
        if (sent['overdue'] == late || !_remindersSent.add(key)) continue;
        _fire(
          _notify.send(
            id: 'overdue_${e.key}',
            toUid: borrower,
            type: NotificationType.overdue,
            fromUid: _uid,
            fromName: _myShortName,
            itemTitle: deal.title,
            daysLate: late,
            chatId: deal.chatId,
          ),
        );
        _fire(_deals.doc(e.key).update({'remindersSent.overdue': late}));
      } else if (deal.dueAt.difference(now) <= const Duration(days: 1)) {
        final key = 'due_${e.key}';
        if (sent['dueSoon'] == true || !_remindersSent.add(key)) continue;
        _fire(
          _notify.send(
            id: key,
            toUid: borrower,
            type: NotificationType.dueSoon,
            fromUid: _uid,
            fromName: _myShortName,
            itemTitle: deal.title,
            chatId: deal.chatId,
          ),
        );
        _fire(_deals.doc(e.key).update({'remindersSent.dueSoon': true}));
      }
    }
  }

  @override
  Stream<void> watch() => _ctrl.stream;

  @override
  bool get sampleScan => false;

  // ── 5.01 / 5.02 ──

  @override
  Future<ProfileDetails> details(AppUser user) async {
    if (user.id == _uid && _me != null) return detailsFromMap(_me!, user);
    try {
      final snap = await _userRef(user.id).get().timeout(readTimeout);
      return detailsFromMap(snap.data() ?? const {}, user);
    } catch (e) {
      _logError(e);
      return ProfileDetails.fromUser(user);
    }
  }

  @override
  Future<void> saveDetails(String userId, ProfileDetails details) async {
    if (userId != _uid || _uid.isEmpty) return;
    String? photoUrl;
    final path = details.photoPath;
    if (path != null && path.isNotEmpty && path != _me?['photoUrl']) {
      try {
        final data = await PhotoData.encode(path);
        if (data.length <= maxPhotoChars) {
          photoUrl = data;
        } else {
          debugPrint('[profile] fotoğraf çok büyük, kaydedilmedi');
        }
      } catch (e) {
        _logError(e);
      }
    }
    final name = details.displayName.trim();
    await _userRef(_uid)
        .set(
          detailsToMap(
            details,
            shortName: name.isEmpty ? _myShortName : shortNameOf(name),
            photoUrl: photoUrl,
          ),
          SetOptions(merge: true),
        )
        .timeout(writeTimeout);
  }

  @override
  Future<List<String>> deliveryPointOptions() async {
    final mine = _me == null
        ? const <String>[]
        : List<String>.from(
            (_me!['deliveryPoints'] as List?)?.whereType<String>() ??
                const <String>[],
          );
    return {...basePoints, ...mine}.toList();
  }

  @override
  Future<List<ProfilePending>> pending() async {
    await Future.wait([_wait(_dealsReady), _wait(_needsReady)]);
    final now = _now();
    final deals = _dealList;
    final needs = _needList;
    return [
      for (final n in needs)
        if (!n.closed &&
            n.responses.any((r) => r.status == ResponseStatus.fresh))
          ProfilePending(
            kind: PendingProfileKind.newResponses,
            itemTitle: n.title,
            count: n.responses
                .where((r) => r.status == ResponseStatus.fresh)
                .length,
          ),
      for (final d in deals)
        if (d.status == DealStatus.overdue)
          ProfilePending(
            kind: PendingProfileKind.overdue,
            itemTitle: d.title,
            daysLate: d.daysLate(now),
            targetId: d.id,
          ),
      for (final d in deals)
        if (d.isBorrowed && d.status == DealStatus.awaitingHandover)
          ProfilePending(
            kind: PendingProfileKind.handover,
            itemTitle: d.title,
            when: d.handoverAt,
            targetId: d.id,
          ),
    ];
  }

  @override
  Future<ProfileStats?> stats() async {
    await Future.wait([_wait(_dealsReady), _wait(_reviewsReady)]);
    if (_uid.isEmpty) return null;
    return statsOf(_dealList, summaryOf(_reviewDocs));
  }

  // ── 5.03 ──

  @override
  Future<ReviewSummary> mySummary() async {
    await _wait(_reviewsReady);
    return summaryOf(_reviewDocs);
  }

  @override
  Future<List<Review>> myReviews() async {
    await _wait(_reviewsReady);
    return [for (final r in _reviewDocs) reviewFromMap(r)]
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ── 5.04–5.06 ──

  /// Kısa addan kişinin uid'si: önce işlemlerdeki ve karşılıklardaki kişiler,
  /// sonra `users.shortName` sorgusu. Aynı kısa ada sahip iki kişi varsa ilki
  /// alınır (rota hâlâ adla çalışıyor; bkz. DEVIATIONS.md).
  Future<String> _uidByName(String name) async {
    for (final d in _dealDocs.values) {
      final names = d['names'];
      if (names is! Map) continue;
      for (final e in names.entries) {
        if (e.value == name && e.key != _uid) return e.key as String;
      }
    }
    for (final byNeed in _responseDocs.values) {
      for (final e in byNeed.entries) {
        if (e.value['responderName'] == name) return e.key;
      }
    }
    try {
      final snap = await _db
          .collection(FirePaths.users)
          .where('shortName', isEqualTo: name)
          .limit(1)
          .get()
          .timeout(readTimeout);
      if (snap.docs.isNotEmpty) return snap.docs.first.id;
    } catch (e) {
      _logError(e);
    }
    return '';
  }

  @override
  Future<PublicProfile> publicProfile(String name) async {
    final uid = await _uidByName(name);
    var user = <String, dynamic>{};
    var reviews = <Map<String, dynamic>>[];
    var communityShort = '';
    if (uid.isNotEmpty) {
      try {
        user = (await _userRef(uid).get().timeout(readTimeout)).data() ?? {};
        final snap = await _db
            .collection(ProfilePaths.reviews)
            .where('targetUid', isEqualTo: uid)
            .limit(50)
            .get()
            .timeout(readTimeout);
        reviews = [for (final d in snap.docs) d.data()];
        final school = user['schoolId'];
        if (school is String && school.isNotEmpty) {
          final c = await _db
              .collection(FirePaths.communities)
              .doc(school)
              .get()
              .timeout(readTimeout);
          communityShort = (c.data()?['shortName'] as String?) ?? '';
        }
      } catch (e) {
        _logError(e);
      }
    }
    return publicProfileFromMap(
      name: name,
      user: user,
      reviews: reviews,
      communityShort: communityShort,
      uid: uid,
    );
  }

  // ── 5.07–5.14, 5.17 ──

  @override
  Future<List<Deal>> deals() async {
    await _wait(_dealsReady);
    return List.unmodifiable(_dealList);
  }

  /// Bellekte yoksa (ör. sınırın dışında kalan eski işlem) belge okunur.
  Future<Map<String, dynamic>?> _dealDoc(String id) async {
    final cached = _dealDocs[id];
    if (cached != null) return cached;
    try {
      final snap = await _deals.doc(id).get().timeout(readTimeout);
      return snap.data();
    } catch (e) {
      _logError(e);
      return null;
    }
  }

  @override
  Future<Deal?> deal(String id) async {
    await _wait(_dealsReady);
    final d = await _dealDoc(id);
    if (d == null) return null;
    final peer = dealPeerOf(d, _uid);
    _loadPeople([peer]);
    return dealFromMap(id, d, _uid, peerRating: _ratingOf(peer), now: _now());
  }

  @override
  Future<void> requestEarlyReturn(String id, EarlyReturnRequest request) =>
      _deals
          .doc(id)
          .update({'earlyReturn': earlyReturnToMap(request, _uid)})
          .timeout(writeTimeout);

  @override
  Future<void> answerEarlyReturn(String id, {required bool accept}) async {
    final d = await _dealDoc(id);
    final early = d?['earlyReturn'];
    if (d == null || early is! Map) return;
    final at = early['at'];
    await _deals
        .doc(id)
        .update({
          if (accept && at is Timestamp) 'dueAt': at,
          if (accept && early['place'] is String) 'place': early['place'],
          'earlyReturn': FieldValue.delete(),
        })
        .timeout(writeTimeout);
  }

  @override
  Future<void> sendReminder(String id) async {
    final d = await _dealDoc(id);
    if (d == null) return;
    final deal = dealFromMap(id, d, _uid, now: _now());
    final late = deal.daysLate(_now());
    await _notify.send(
      toUid: deal.peerId,
      type: late > 0 ? NotificationType.overdue : NotificationType.dueSoon,
      fromUid: _uid,
      fromName: _myShortName,
      itemTitle: deal.title,
      daysLate: late,
      chatId: deal.chatId,
    );
  }

  /// Fotoğraf yollarını veri dizisine çevirir; toplam sınırı aşanlar atılır.
  Future<List<String>> _encodePhotos(List<String> paths) async {
    final out = <String>[];
    var total = 0;
    for (final p in paths.take(maxReportPhotos)) {
      if (p.isEmpty) continue;
      try {
        final data = await PhotoData.encode(p);
        if (total + data.length > PhotoData.maxTotalChars) break;
        total += data.length;
        out.add(data);
      } catch (e) {
        _logError(e);
      }
    }
    return out;
  }

  @override
  Future<void> reportIssue(
    String id,
    IssueKind kind,
    String description, {
    List<String> photos = const [],
  }) async {
    final d = await _dealDoc(id);
    await _db
        .collection(ProfilePaths.reports)
        .add(
          reportToMap(
            kind: ReportKind.deal,
            reporterUid: _uid,
            targetUid: d == null ? '' : dealPeerOf(d, _uid),
            dealId: id,
            reason: kind.name,
            description: description,
            photos: await _encodePhotos(photos),
          ),
        )
        .timeout(writeTimeout);
  }

  /// Sohbetteki "Engelle" ile aynı yol ve biçim (`users/{uid}/blocked/{peer}`):
  /// Kişi 1'in Engellenenler ekranı ve sohbet deposu buradan okur.
  @override
  Future<void> blockUser(String name) async {
    final target = await _uidByName(name);
    if (_uid.isEmpty || target.isEmpty || target == _uid) {
      throw StateError('blockUser: kişi bulunamadı');
    }
    var communityName = '';
    try {
      final user = await _userRef(target).get().timeout(readTimeout);
      final school = user.data()?['schoolId'];
      if (school is String && school.isNotEmpty) {
        final c = await _db
            .collection(FirePaths.communities)
            .doc(school)
            .get()
            .timeout(readTimeout);
        communityName = (c.data()?['name'] as String?) ?? '';
      }
    } catch (e) {
      _logError(e);
    }
    await _userRef(_uid)
        .collection(FirePaths.blocked)
        .doc(target)
        .set(blockedEntryToMap(name: name, communityName: communityName))
        .timeout(writeTimeout);
  }

  @override
  Future<void> reportUser(
    String name,
    UserReportReason reason,
    String description,
  ) async {
    final target = await _uidByName(name);
    await _db
        .collection(ProfilePaths.reports)
        .add(
          reportToMap(
            kind: ReportKind.user,
            reporterUid: _uid,
            targetUid: target,
            reason: reason.name,
            description: description,
          ),
        )
        .timeout(writeTimeout);
  }

  // ── 5.18–5.21 · Teslim / iade kodu ──

  final Random _random = Random.secure();

  @override
  Future<String> issueCode(String id) async {
    final d = await _dealDoc(id);
    final value = List.generate(6, (_) => _random.nextInt(10)).join();
    if (d == null) return value;
    final write = _deals.doc(id).update({
      'code': codeToMap(
        value: value,
        step: codeStepFor(d['status']),
        byUid: _uid,
        now: _now(),
      ),
    });
    // Ağ yoksa Firestore yazmayı sıraya alır; kod yine de gösterilir.
    try {
      await write.timeout(writeTimeout);
    } on TimeoutException {
      _fire(write);
    }
    return value;
  }

  @override
  Future<CodeStep> confirmCode(String id, String code) async {
    // Kodun son hâli için sunucudan okunur (önbellekte eski kod olabilir).
    Map<String, dynamic>? d;
    try {
      d = (await _deals.doc(id).get().timeout(readTimeout)).data();
    } catch (e) {
      _logError(e);
      d = _dealDocs[id];
    }
    if (d == null) throw const InvalidCodeException();
    final now = _now();
    final step = checkCode(d, code: code, myUid: _uid, now: now);
    if (step == null) throw const InvalidCodeException();
    await _deals.doc(id).update(codeStepUpdate(d, step, now)).timeout(
      writeTimeout,
    );
    return step;
  }

  /// Karşı taraf benim kodumu okutunca işlem belgesi değişir (durum ilerler,
  /// kod silinir); bu an beklenir. Kodun süresi dolarsa beklemek bırakılır
  /// (ekran kodu yeniler).
  @override
  Future<CodeStep> peerConfirmed(String id) {
    final start = _dealDocs[id]?['status'];
    final step = codeStepFor(start);
    final done = Completer<CodeStep>();
    bool advanced() {
      final now = _dealDocs[id]?['status'];
      return now != null && now != start;
    }

    if (advanced()) return Future.value(step);
    late final StreamSubscription<void> sub;
    final timer = Timer(kCodeLifetime + const Duration(minutes: 1), () {
      sub.cancel();
    });
    sub = _ctrl.stream.listen((_) {
      if (done.isCompleted || !advanced()) return;
      timer.cancel();
      sub.cancel();
      done.complete(step);
    });
    return done.future;
  }

  @override
  Future<void> rate(String id, MyReview review) async {
    final d = await _dealDoc(id);
    if (d == null || _uid.isEmpty) return;
    final peer = dealPeerOf(d, _uid);
    if (peer.isEmpty) return;
    final batch = _db.batch()
      ..set(
        _db.collection(ProfilePaths.reviews).doc(reviewDocId(id, _uid)),
        reviewToMap(
          dealId: id,
          authorUid: _uid,
          authorName: _myShortName,
          targetUid: peer,
          role: d['ownerId'] == _uid ? ReviewerRole.lent : ReviewerRole.borrowed,
          itemPhrase: (d['title'] as String?) ?? '',
          review: review,
        ),
      )
      ..update(_deals.doc(id), {
        'reviewedBy': FieldValue.arrayUnion([_uid]),
        'givenReviews.$_uid': myReviewToMap(review),
      });
    await batch.commit().timeout(writeTimeout);
  }

  // ── 5.15 / 5.16 ──

  List<MyNeed> get _needList {
    final entries = _needDocs.entries.toList()
      ..sort((a, b) {
        final x = a.value['postedAt'];
        final y = b.value['postedAt'];
        if (x is Timestamp && y is Timestamp) return y.compareTo(x);
        return 0;
      });
    return [
      for (final e in entries)
        if (e.value['status'] != ListingStatus.unpublished)
          _needOf(e.key, e.value),
    ];
  }

  MyNeed _needOf(String id, Map<String, dynamic> need) {
    final responses = _responseDocs[id] ?? const {};
    final accepted = responses.values.any(
      (r) => r['status'] == AnswerState.accepted,
    );
    return MyNeed(
      id: id,
      title: (need['title'] as String?) ?? '',
      days: needDaysOf(need),
      closed: need['status'] == ListingStatus.closed || accepted,
      responses: [
        for (final r in responses.entries)
          if (isOpenResponse(r.value))
            needResponseFromMap(
              r.key,
              r.value,
              need,
              peerRating: _ratingOf(r.key),
              peerFullName: _people[r.key]?.fullName,
            ),
      ],
    );
  }

  @override
  Future<List<MyNeed>> needs() async {
    await _wait(_needsReady);
    return List.unmodifiable(_needList);
  }

  @override
  Future<String> acceptResponse(String needId, String responseId) async {
    final r = _responseDocs[needId]?[responseId];
    final chatId = r?['chatId'];
    if (chatId is! String || chatId.isEmpty) {
      throw StateError('acceptResponse: karşılığın sohbeti yok');
    }
    final dealId = await _dealWriter.accept(
      chatId: chatId,
      accepterUid: _uid,
    );
    // Kişi 4'ün sohbetteki kabulüyle aynı bildirim.
    _fire(
      _notify.send(
        toUid: responseId,
        type: NotificationType.accepted,
        fromUid: _uid,
        fromName: _myShortName,
        itemTitle: (_needDocs[needId]?['title'] as String?) ?? '',
        chatId: chatId,
      ),
    );
    return dealId;
  }

  @override
  Future<void> rejectResponse(String needId, String responseId) async {
    final ref = _db
        .collection(ListingPaths.listings)
        .doc(needId)
        .collection(ListingPaths.responses)
        .doc(responseId);
    await ref.update({'status': AnswerState.rejected}).timeout(writeTimeout);
    // Sohbetteki karşılık kartı da "reddedildi" görünsün.
    final chatId = _responseDocs[needId]?[responseId]?['chatId'];
    if (chatId is! String || chatId.isEmpty) return;
    try {
      final msgs = await _db
          .collection(ChatPaths.chats)
          .doc(chatId)
          .collection(ChatPaths.messages)
          .where('kind', isEqualTo: 'response')
          .where('status', isEqualTo: ResponseState.pending)
          .limit(10)
          .get()
          .timeout(readTimeout);
      for (final m in msgs.docs) {
        _fire(m.reference.update({'status': ResponseState.rejected}));
      }
    } catch (e) {
      _logError(e);
    }
  }
}

/// Karşı tarafın `users` belgesinden gerekenler.
class _Person {
  const _Person({required this.fullName, required this.rating});

  factory _Person.fromMap(Map<String, dynamic>? d) => _Person(
    fullName: (d?['displayName'] as String?) ?? '',
    rating: (d?['ratingAvg'] as num?)?.toDouble() ?? 0,
  );

  final String fullName;
  final double rating;
}
