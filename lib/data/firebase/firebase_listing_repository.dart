import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/photo_data.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'firebase_listing_mappers.dart';
import 'firebase_mappers.dart';

/// İlanlar ve ihtiyaçlar (Firestore `listings`). Arayüz eşzamanlı okuma ister
/// (`current`, `byId`, `responsesFor`); bu yüzden belgeler canlı dinlenip
/// bellekte tutulur, her değişiklik `watchListings` akışına yansır.
///
/// Akış: oturum açan kullanıcının `users/{uid}.communityIds` listesi dinlenir;
/// ilanlar bu topluluklara göre sorgulanır (`communityIds` kesişimi). Favoriler
/// `users/{uid}/favorites` altından birleştirilir.
class FirebaseListingRepository implements ListingRepository {
  FirebaseListingRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance {
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Yayınlama / kaydetme için en uzun bekleme (ağ yoksa "Yayınlanamadı").
  static const Duration writeTimeout = Duration(seconds: 15);

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _listingSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _favSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _responseSubs = {};

  final StreamController<List<Listing>> _ctrl =
      StreamController<List<Listing>>.broadcast();

  String _uid = '';
  List<String> _communityIds = const [];
  Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> _docs = {};
  Map<String, FavoriteMark> _favorites = {};
  final Map<String, List<ListingResponse>> _responses = {};

  List<Listing> _items = const [];

  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection(ListingPaths.listings);

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection(FirePaths.users).doc(_uid);

  static void _logError(Object e) =>
      debugPrint('[listings] dinleyici hatası: $e');

  // ── Oturum ve dinleyiciler ────────────────────────────────────────────────

  void _onAuth(User? user) {
    final uid = user?.uid ?? '';
    if (uid == _uid) return;
    _stopAll();
    _uid = uid;
    if (uid.isEmpty) return;
    _userSub = _userRef.snapshots().listen((snap) {
      final ids = communityIdsOf(snap.data());
      if (_sameIds(ids, _communityIds)) return;
      _communityIds = ids;
      _listenListings();
    }, onError: _logError);
    _favSub = _userRef.collection(ListingPaths.favorites).snapshots().listen((
      snap,
    ) {
      _favorites = {
        for (final d in snap.docs)
          d.id: FavoriteMark(dateOf(d.data()['addedAt'])),
      };
      _rebuild();
    }, onError: _logError);
  }

  static bool _sameIds(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);

  void _listenListings() {
    _listingSub?.cancel();
    _listingSub = null;
    if (_communityIds.isEmpty) {
      _docs = {};
      _rebuild();
      return;
    }
    // Durum süzgeci istemcide: aynı sorguda `arrayContainsAny` + eşitlik bileşik
    // dizin ister.
    _listingSub = _listings
        .where(
          'communityIds',
          arrayContainsAny: _communityIds.take(kMaxCommunityQuery).toList(),
        )
        .snapshots()
        .listen((snap) {
          _docs = {for (final d in snap.docs) d.id: d};
          _rebuild();
        }, onError: _logError);
  }

  void _stopAll() {
    _userSub?.cancel();
    _listingSub?.cancel();
    _favSub?.cancel();
    for (final s in _responseSubs.values) {
      s.cancel();
    }
    _userSub = _listingSub = _favSub = null;
    _responseSubs.clear();
    _responses.clear();
    _docs = {};
    _favorites = {};
    _communityIds = const [];
    _rebuild();
  }

  void _rebuild() {
    final list = <Listing>[];
    for (final d in _docs.values) {
      final data = d.data();
      if (!isVisibleStatus(data['status'])) continue;
      list.add(
        listingFromMap(d.id, data, mark: _favorites[d.id]),
      );
    }
    list.sort((a, b) => b.postedAt.compareTo(a.postedAt));
    _items = List.unmodifiable(list);
    if (!_ctrl.isClosed) _ctrl.add(_items);
  }

  // ── Okuma ─────────────────────────────────────────────────────────────────

  @override
  List<Listing> get current => _items;

  @override
  Stream<List<Listing>> watchListings() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Listing? byId(String id) {
    for (final l in _items) {
      if (l.id == id) return l;
    }
    return null;
  }

  @override
  Future<String> nextId() async => _listings.doc().id;

  @override
  List<ListingResponse> responsesFor(String id) {
    if (!_responseSubs.containsKey(id) && _uid.isNotEmpty) {
      _responseSubs[id] = _listings
          .doc(id)
          .collection(ListingPaths.responses)
          .snapshots()
          .listen((snap) {
            final list = [
              for (final d in snap.docs) responseFromMap(d.id, d.data()),
            ]..sort((a, b) => b.at.compareTo(a.at));
            _responses[id] = list;
            if (!_ctrl.isClosed) _ctrl.add(_items);
          }, onError: _logError);
    }
    return _responses[id] ?? const [];
  }

  // ── Yazma ─────────────────────────────────────────────────────────────────

  String get _writer {
    if (_uid.isEmpty) throw const PublishException();
    return _uid;
  }

  @override
  Future<Listing> add(Listing listing) async {
    final uid = _writer;
    final ids = communityIdsForListing(
      listing.sharedCommunityIds,
      _communityIds,
    );
    if (ids.isEmpty) throw const PublishException();
    final withPhotos = await _withEncodedPhotos(listing);
    try {
      await _listings
          .doc(listing.id)
          .set(
            listingToMap(
              withPhotos,
              ownerId: uid,
              communityIds: ids,
              create: true,
            ),
          )
          .timeout(writeTimeout);
    } on FirebaseException {
      throw const PublishException();
    } on TimeoutException {
      throw const PublishException();
    }
    return withPhotos;
  }

  @override
  Future<Listing?> update(Listing listing) async {
    final uid = _writer;
    final old = _docs[listing.id];
    if (old == null) return null;
    final ids = communityIdsForListing(
      listing.sharedCommunityIds,
      _communityIds,
    );
    final withPhotos = await _withEncodedPhotos(listing);
    try {
      await _listings
          .doc(listing.id)
          .update(listingToMap(withPhotos, ownerId: uid, communityIds: ids))
          .timeout(writeTimeout);
    } on FirebaseException {
      throw const PublishException();
    } on TimeoutException {
      throw const PublishException();
    }
    return withPhotos;
  }

  /// Fotoğraf yollarını belgeye konacak veri dizilerine çevirir (Storage yok).
  /// Okunamayan dosya ya da belge sınırını aşan toplam boyut → yayınlanamaz.
  Future<Listing> _withEncodedPhotos(Listing l) async {
    if (l.photos.isEmpty) return l;
    try {
      final encoded = [
        for (final p in l.photos)
          if (p.isNotEmpty) await PhotoData.encode(p),
      ];
      final total = encoded.fold<int>(0, (n, p) => n + p.length);
      if (total > PhotoData.maxTotalChars) throw const PublishException();
      return l.copyWith(photos: encoded);
    } on FileSystemException {
      throw const PublishException();
    }
  }

  @override
  Future<void> unpublish(String id) async {
    _writer;
    await _listings.doc(id).update({'status': ListingStatus.unpublished});
  }

  // ── Favoriler ─────────────────────────────────────────────────────────────

  @override
  Future<void> toggleFavorite(String id) async {
    final item = byId(id);
    if (item == null) return;
    await setFavorite(id, !item.isFavorite);
  }

  @override
  Future<void> setFavorite(String id, bool value, {DateTime? at}) async {
    final uid = _writer;
    final item = byId(id);
    if (item == null || item.isFavorite == value) return;
    final fav = _db
        .collection(FirePaths.users)
        .doc(uid)
        .collection(ListingPaths.favorites)
        .doc(id);
    final batch = _db.batch();
    if (value) {
      batch.set(fav, {
        'addedAt': at == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(at),
      });
    } else {
      batch.delete(fav);
    }
    batch.update(_listings.doc(id), {
      'favoriteCount': FieldValue.increment(value ? 1 : -1),
    });
    await batch.commit();
  }

  /// Uygulama kapanırken dinleyicileri bırakır.
  Future<void> dispose() async {
    await _authSub?.cancel();
    _stopAll();
    await _ctrl.close();
  }
}
