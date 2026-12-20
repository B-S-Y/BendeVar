import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../repositories/repositories.dart';
import 'deal_writer.dart';
import 'firebase_chat_mappers.dart';
import 'firebase_listing_mappers.dart' show ListingPaths;
import 'firebase_mappers.dart' show FirePaths;
import 'notification_writer.dart';

/// Sohbetler (Firestore `chats`). Arayüz eşzamanlı okuma ister (`current`,
/// `byId`, `chatIdForPeer`); bu yüzden sohbetler ve mesajları canlı dinlenip
/// bellekte tutulur, her değişiklik `watchChats` akışına yansır.
///
/// - Kullanıcının sohbetleri: `members` dizisinde uid'si olanlar.
/// - Her sohbetin mesajları ayrı dinlenir (son [messageLimit] mesaj).
/// - Engellenenler (`users/{uid}/blocked`) ve kullanıcının sildiği sohbetler
///   (`hiddenFor`) listede gösterilmez.
///
/// Yazmalar beklenmez: Firestore değişikliği hemen yerelde gösterir, ağ yoksa
/// sıraya alır. Hatalar yalnızca günlüğe yazılır.
class FirebaseChatRepository implements ChatRepository {
  FirebaseChatRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    NotificationWriter? notifications,
    DealWriter? dealWriter,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance {
    _notify = notifications ?? NotificationWriter(firestore: _db);
    _dealWriter = dealWriter ?? DealWriter(firestore: _db);
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  late final NotificationWriter _notify;
  late final DealWriter _dealWriter;

  /// Bir sohbette bellekte tutulan en çok mesaj.
  static const int messageLimit = 200;

  /// Sohbet varlığını sunucudan sorarken en uzun bekleme.
  static const Duration readTimeout = Duration(seconds: 10);

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _meSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _blockedSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatSub;
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _messageSubs = {};

  final StreamController<List<Chat>> _ctrl =
      StreamController<List<Chat>>.broadcast();

  String _uid = '';
  String _myName = '';
  bool _chatsLoaded = false;
  Set<String> _blocked = {};
  Map<String, Map<String, dynamic>> _docs = {};
  final Map<String, List<Message>> _messages = {};
  List<Chat> _items = const [];

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection(ChatPaths.chats);

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection(FirePaths.users).doc(uid);

  static void _logError(Object e) => debugPrint('[chats] hata: $e');

  // ── Oturum ve dinleyiciler ────────────────────────────────────────────────

  void _onAuth(User? user) {
    final uid = user?.uid ?? '';
    if (uid == _uid) return;
    _stopAll();
    _uid = uid;
    if (uid.isEmpty) return;
    _myName = user?.displayName ?? '';
    _meSub = _userRef(uid).snapshots().listen((snap) {
      final name = snap.data()?['shortName'];
      if (name is String && name.isNotEmpty) _myName = name;
    }, onError: _logError);
    _blockedSub = _userRef(
      uid,
    ).collection(FirePaths.blocked).snapshots().listen((snap) {
      _blocked = {for (final d in snap.docs) d.id};
      _rebuild();
    }, onError: _logError);
    _chatSub = _chats.where('members', arrayContains: uid).snapshots().listen((
      snap,
    ) {
      _chatsLoaded = true;
      _docs = {for (final d in snap.docs) d.id: d.data()};
      _syncMessageListeners();
      _rebuild();
    }, onError: _logError);
  }

  void _syncMessageListeners() {
    for (final id in _messageSubs.keys.toList()) {
      if (!_docs.containsKey(id)) {
        _messageSubs.remove(id)?.cancel();
        _messages.remove(id);
      }
    }
    for (final id in _docs.keys) {
      _messageSubs.putIfAbsent(
        id,
        () => _chats
            .doc(id)
            .collection(ChatPaths.messages)
            .orderBy('sentAt')
            .limitToLast(messageLimit)
            .snapshots()
            .listen((snap) {
              final list = [
                for (final d in snap.docs) messageFromMap(d.id, d.data(), _uid),
              ]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
              _messages[id] = list;
              _rebuild();
            }, onError: _logError),
      );
    }
  }

  void _stopAll() {
    _meSub?.cancel();
    _blockedSub?.cancel();
    _chatSub?.cancel();
    for (final s in _messageSubs.values) {
      s.cancel();
    }
    _meSub = _blockedSub = _chatSub = null;
    _messageSubs.clear();
    _messages.clear();
    _docs = {};
    _blocked = {};
    _chatsLoaded = false;
    _myName = '';
    _rebuild();
  }

  void _rebuild() {
    final list = <Chat>[];
    for (final e in _docs.entries) {
      final data = e.value;
      if (isHiddenFor(data, _uid)) continue;
      if (_blocked.contains(peerOf(data, _uid))) continue;
      final msgs = _messages[e.key];
      // Mesajlar gelmeden sohbet gösterilmez (`Chat.last` boş listede çalışmaz).
      if (msgs == null || msgs.isEmpty) continue;
      list.add(chatFromMap(e.key, data, _uid, List.unmodifiable(msgs)));
    }
    // Son yazışma en üstte.
    list.sort((a, b) => b.last.sentAt.compareTo(a.last.sentAt));
    _items = List.unmodifiable(list);
    if (!_ctrl.isClosed) _ctrl.add(_items);
  }

  /// Uygulama kapanırken dinleyicileri bırakır.
  Future<void> dispose() async {
    await _authSub?.cancel();
    _stopAll();
    await _ctrl.close();
  }

  // ── Okuma ─────────────────────────────────────────────────────────────────

  @override
  List<Chat> get current => _items;

  @override
  Stream<List<Chat>> watchChats() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Chat? byId(String id) {
    for (final c in _items) {
      if (c.id == id) return c;
    }
    // `openDirectChat` ile açılıp henüz mesajı olmayan sohbet listede yok
    // (`Chat.last`), ama sohbet ekranı açılabilsin.
    final data = _docs[id];
    if (data == null ||
        isHiddenFor(data, _uid) ||
        _blocked.contains(peerOf(data, _uid))) {
      return null;
    }
    return chatFromMap(
      id,
      data,
      _uid,
      List.unmodifiable(_messages[id] ?? const <Message>[]),
    );
  }

  @override
  String? chatIdForPeer(String peerName) {
    for (final c in _items) {
      if (c.peerName == peerName) return c.id;
    }
    return null;
  }

  // ── Yazma ─────────────────────────────────────────────────────────────────

  /// Yazmayı bekletmeden başlatır; hata günlüğe yazılır.
  void _fire(Future<void> write) {
    unawaited(write.catchError(_logError));
  }

  @override
  Future<void> sendMessage(String chatId, String text) async {
    final data = _docs[chatId];
    if (_uid.isEmpty || data == null) return;
    final peer = peerOf(data, _uid);
    final ref = _chats.doc(chatId);
    final batch = _db.batch()
      ..set(
        ref.collection(ChatPaths.messages).doc(),
        messageToMap(senderId: _uid, text: text),
      )
      ..update(ref, {
        'lastText': text,
        'lastSenderId': _uid,
        'lastAt': FieldValue.serverTimestamp(),
        if (peer.isNotEmpty) 'unread.$peer': FieldValue.increment(1),
        // Yeni mesajla silinmiş sohbet iki tarafta da geri gelir.
        'hiddenFor': <String>[],
      });
    _fire(batch.commit());
    // Sohbet başına tek "yeni mesaj" bildirimi; her mesajda güncellenir.
    _fire(
      _notify.send(
        id: 'msg_$chatId',
        toUid: peer,
        type: NotificationType.message,
        fromUid: _uid,
        fromName: _myName,
        itemTitle: (data['listingTitle'] as String?) ?? '',
        messageText: text,
        chatId: chatId,
      ),
    );
  }

  @override
  Future<void> markRead(String chatId) async {
    final data = _docs[chatId];
    if (_uid.isEmpty || data == null || unreadFor(data, _uid) == 0) return;
    _fire(_chats.doc(chatId).update({'unread.$_uid': 0}));
  }

  @override
  Future<void> respond(
    String chatId,
    String messageId, {
    required bool accept,
  }) async {
    final data = _docs[chatId];
    if (_uid.isEmpty || data == null) return;
    if (accept) {
      // Kabul anı (Kişi 5 · DealWriter): ödünç işlemi, anlaşma özeti, mesaj,
      // ilan ve karşılık durumu tek seferde yazılır.
      _fire(
        _dealWriter
            .accept(chatId: chatId, accepterUid: _uid, messageId: messageId)
            .then((_) {}),
      );
    } else {
      _fire(
        _chats.doc(chatId).collection(ChatPaths.messages).doc(messageId).update(
          {'status': ResponseState.rejected},
        ),
      );
    }
    if (!accept) return;
    _fire(
      _notify.send(
        toUid: peerOf(data, _uid),
        type: NotificationType.accepted,
        fromUid: _uid,
        fromName: _myName,
        itemTitle: (data['listingTitle'] as String?) ?? '',
        chatId: chatId,
      ),
    );
  }

  @override
  Future<void> removeChat(String chatId) async {
    if (_uid.isEmpty || !_docs.containsKey(chatId)) return;
    _fire(
      _chats.doc(chatId).update({
        'hiddenFor': FieldValue.arrayUnion([_uid]),
      }),
    );
  }

  @override
  Future<void> blockPeer(String chatId) async {
    final data = _docs[chatId];
    if (_uid.isEmpty || data == null) return;
    final peer = peerOf(data, _uid);
    if (peer.isNotEmpty) {
      final names = data['names'] is Map ? data['names'] as Map : const {};
      final communityName = await _schoolNameOf(peer);
      _fire(
        _userRef(_uid)
            .collection(FirePaths.blocked)
            .doc(peer)
            .set(
              blockedEntryToMap(
                name: (names[peer] as String?) ?? '',
                communityName: communityName,
              ),
            ),
      );
    }
    await removeChat(chatId);
  }

  /// Engellenenler listesinde gösterilen topluluk: kişinin okul topluluğu
  /// (`users/{uid}.schoolId` → `communities/{schoolId}.name`). Okunamazsa boş.
  Future<String> _schoolNameOf(String uid) async {
    try {
      final user = await _userRef(uid).get().timeout(readTimeout);
      final schoolId = user.data()?['schoolId'];
      if (schoolId is! String || schoolId.isEmpty) return '';
      final community = await _db
          .collection(FirePaths.communities)
          .doc(schoolId)
          .get()
          .timeout(readTimeout);
      return (community.data()?['name'] as String?) ?? '';
    } on Object catch (e) {
      _logError(e);
      return '';
    }
  }

  /// Bu ilan için iki kişinin sohbeti zaten var mı? Dinleyici yüklendiyse
  /// bellekten, değilse sunucudan bakılır.
  Future<Map<String, dynamic>?> _existing(String id) async {
    if (_chatsLoaded) return _docs[id];
    try {
      final snap = await _chats.doc(id).get().timeout(readTimeout);
      return snap.data();
    } on Object catch (e) {
      _logError(e);
      return null;
    }
  }

  @override
  Future<Chat> openDirectChat({
    required String peerName,
    String peerId = '',
    String listingTitle = '',
    ListingKind listingKind = ListingKind.ilan,
    String listingId = '',
  }) async {
    if (_uid.isEmpty || peerId.isEmpty || peerId == _uid) {
      throw StateError('openDirectChat: oturum ya da kişi yok');
    }
    // Eşya verilmediyse (başka profil → Mesaj) kişiyle var olan bir sohbet.
    if (listingId.isEmpty) {
      for (final e in _docs.entries) {
        if (peerOf(e.value, _uid) != peerId) continue;
        if (isHiddenFor(e.value, _uid)) continue;
        return chatFromMap(
          e.key,
          e.value,
          _uid,
          List.unmodifiable(_messages[e.key] ?? const <Message>[]),
        );
      }
    }
    final id = chatDocId(listingId, _uid, peerId);
    final ref = _chats.doc(id);
    final old = await _existing(id);
    if (old != null) {
      if (isHiddenFor(old, _uid)) {
        _fire(
          ref.update({
            'hiddenFor': FieldValue.arrayRemove([_uid]),
          }),
        );
      }
      return chatFromMap(id, old, _uid, _messages[id] ?? const []);
    }
    // İlk mesajsız sohbet: karşılık balonu, "Yanıt verenler" kaydı ve
    // bildirim yok; okunmamış sayısı iki tarafta 0. İlk mesaj
    // [sendMessage] ile gider.
    final map = newChatToMap(
      myUid: _uid,
      myName: _myName,
      peerUid: peerId,
      peerName: peerName,
      listingId: listingId,
      listingTitle: listingTitle,
      listingKind: listingKind,
      firstText: '',
    )..['unread'] = {_uid: 0, peerId: 0};
    _fire(ref.set(map));
    return Chat(
      id: id,
      peerId: peerId,
      listingId: listingId,
      peerName: peerName,
      peerInitials: initialsOf(peerName),
      peerTone: toneFor(peerName),
      listingTitle: listingTitle,
      listingKind: listingKind,
      messages: const [],
    );
  }

  @override
  Future<Chat> startChat({
    required String peerName,
    required String listingTitle,
    required ListingKind listingKind,
    required String firstMessage,
    String peerId = '',
    String listingId = '',
  }) async {
    if (_uid.isEmpty || peerId.isEmpty || peerId == _uid) {
      throw StateError('startChat: oturum ya da ilan sahibi yok');
    }
    final id = chatDocId(listingId, _uid, peerId);
    final ref = _chats.doc(id);
    final old = await _existing(id);
    if (old != null) {
      // Daha önce silindiyse kullanıcının listesine geri gelir.
      if (isHiddenFor(old, _uid)) {
        _fire(
          ref.update({
            'hiddenFor': FieldValue.arrayRemove([_uid]),
          }),
        );
      }
      return chatFromMap(id, old, _uid, _messages[id] ?? const []);
    }

    final batch = _db.batch()
      ..set(
        ref,
        newChatToMap(
          myUid: _uid,
          myName: _myName,
          peerUid: peerId,
          peerName: peerName,
          listingId: listingId,
          listingTitle: listingTitle,
          listingKind: listingKind,
          firstText: firstMessage,
        ),
      )
      ..set(
        ref.collection(ChatPaths.messages).doc(),
        messageToMap(
          senderId: _uid,
          text: firstMessage,
          kind: MessageKind.response,
        ),
      );
    // İlan sahibinin "Yanıt verenler" listesi (Kişi 3 okur).
    if (listingId.isNotEmpty) {
      batch.set(
        _db
            .collection(ListingPaths.listings)
            .doc(listingId)
            .collection(ListingPaths.responses)
            .doc(_uid),
        listingResponseToMap(
          responderId: _uid,
          responderName: _myName,
          text: firstMessage,
          chatId: id,
        ),
      );
    }
    _fire(batch.commit());
    _fire(
      _notify.send(
        id: 'resp_$id',
        toUid: peerId,
        type: NotificationType.response,
        fromUid: _uid,
        fromName: _myName,
        itemTitle: listingTitle,
        messageText: firstMessage,
        chatId: id,
      ),
    );
    return Chat(
      id: id,
      peerId: peerId,
      listingId: listingId,
      peerName: peerName,
      peerInitials: initialsOf(peerName),
      peerTone: toneFor(peerName),
      listingTitle: listingTitle,
      listingKind: listingKind,
      messages: [
        Message(
          id: 'pending',
          text: firstMessage,
          sentAt: DateTime.now(),
          fromMe: true,
          kind: MessageKind.response,
        ),
      ],
    );
  }
}
