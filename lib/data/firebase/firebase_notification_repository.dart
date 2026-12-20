import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../repositories/repositories.dart';
import 'firebase_chat_mappers.dart';
import 'firebase_mappers.dart' show FirePaths;

/// Bildirimler: `users/{uid}/notifications` (en yeni üstte, son [limit]).
/// Belgeleri yazan taraf `NotificationWriter`; burada okunur, okundu
/// işaretlenir ve silinir.
class FirebaseNotificationRepository implements NotificationRepository {
  FirebaseNotificationRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance {
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Bellekte tutulan en çok bildirim.
  static const int limit = 100;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  final StreamController<List<AppNotification>> _ctrl =
      StreamController<List<AppNotification>>.broadcast();

  String _uid = '';
  List<AppNotification> _items = const [];

  CollectionReference<Map<String, dynamic>> get _col => _db
      .collection(FirePaths.users)
      .doc(_uid)
      .collection(ChatPaths.notifications);

  static void _logError(Object e) => debugPrint('[notifications] hata: $e');

  void _onAuth(User? user) {
    final uid = user?.uid ?? '';
    if (uid == _uid) return;
    _sub?.cancel();
    _sub = null;
    _uid = uid;
    _emit(const []);
    if (uid.isEmpty) return;
    _sub = _col
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .listen((snap) {
          final list = [
            for (final d in snap.docs)
              // Sıradan mesajlar listede tutulmaz (telefon bildirimi + Mesajlar
              // sekmesi rozeti); eski `msg_…` belgeleri de gizlenir.
              if (d.data()['type'] != NotificationType.message.name)
                notificationFromMap(d.id, d.data()),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _emit(list);
        }, onError: _logError);
  }

  void _emit(List<AppNotification> list) {
    _items = List.unmodifiable(list);
    if (!_ctrl.isClosed) _ctrl.add(_items);
  }

  /// Uygulama kapanırken dinleyicileri bırakır.
  Future<void> dispose() async {
    await _authSub?.cancel();
    await _sub?.cancel();
    await _ctrl.close();
  }

  @override
  List<AppNotification> get current => _items;

  @override
  Stream<List<AppNotification>> watchNotifications() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> markAllRead() async {
    if (_uid.isEmpty) return;
    final unread = _items.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final n in unread) {
      batch.update(_col.doc(n.id), {'isRead': true});
    }
    unawaited(batch.commit().catchError(_logError));
  }

  @override
  Future<void> markRead(String id) async {
    if (_uid.isEmpty) return;
    unawaited(_col.doc(id).update({'isRead': true}).catchError(_logError));
  }

  /// "İade ettim": kart kalkar. İadenin onayı (QR) Kişi 5'in akışında.
  @override
  Future<void> markReturned(String id) async {
    if (_uid.isEmpty) return;
    unawaited(_col.doc(id).delete().catchError(_logError));
  }
}
