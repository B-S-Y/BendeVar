import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/settings_models.dart';
import '../repositories/repositories.dart';
import 'firebase_mappers.dart';

/// Bildirim tercihleri: users/{uid}/private/settings.
/// Engellenenler: users/{uid}/blocked/{blockedUid} (sohbetteki Engelle de
/// aynı yola yazar).
class FirebaseSettingsRepository implements SettingsRepository {
  FirebaseSettingsRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection(FirePaths.users).doc(uid);

  DocumentReference<Map<String, dynamic>> _prefsRef(String uid) =>
      _user(uid).collection(FirePaths.private).doc(FirePaths.settingsDoc);

  @override
  Future<NotificationPrefs> notificationPrefs(String userId) async {
    final snap = await _prefsRef(userId).get();
    return prefsFromMap(snap.data());
  }

  @override
  Future<void> saveNotificationPrefs(String userId, NotificationPrefs prefs) =>
      _prefsRef(userId).set(prefsToMap(prefs), SetOptions(merge: true));

  @override
  Future<List<BlockedUser>> blockedUsers(String userId) async {
    final snap = await _user(userId).collection(FirePaths.blocked).get();
    // En son engellenen üstte. blockedAt'i olmayan belge sona düşer.
    final docs = snap.docs.toList()
      ..sort((a, b) {
        final x = dateOf(a.data()['blockedAt']);
        final y = dateOf(b.data()['blockedAt']);
        if (x == null && y == null) return 0;
        if (x == null) return 1;
        if (y == null) return -1;
        return y.compareTo(x);
      });
    return [for (final d in docs) blockedFromMap(d.id, d.data())];
  }

  @override
  Future<void> unblock(String userId, String id) =>
      _user(userId).collection(FirePaths.blocked).doc(id).delete();
}
