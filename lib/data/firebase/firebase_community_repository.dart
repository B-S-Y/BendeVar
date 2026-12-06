import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/text_search.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../school_directory.dart';
import 'firebase_mappers.dart';
import 'firebase_school.dart';

/// Topluluklar (Firestore). Üyelik yazımı her zaman tek WriteBatch:
/// members belgesi + users.communityIds + memberCount.
class FirebaseCommunityRepository implements CommunityRepository {
  FirebaseCommunityRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Future<SchoolDirectory> Function()? loadSchools,
    Random? random,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _loadSchools = loadSchools ?? SchoolDirectory.loadShared,
       _random = random ?? Random.secure();

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final Future<SchoolDirectory> Function() _loadSchools;
  final Random _random;

  /// Arama için çekilen en çok herkese açık topluluk sayısı.
  static const int searchFetchLimit = 200;

  /// `whereIn` / `whereDocumentId` parça boyutu.
  static const int _idChunk = 10;

  /// Silmede bir batch'e konan en çok işlem (sınır 500).
  static const int _batchSize = 400;

  String _schoolId = '';

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const CommunityException(CommunityFailure.unknown);
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _communities =>
      _db.collection(FirePaths.communities);

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection(FirePaths.users).doc(uid);

  DocumentReference<Map<String, dynamic>> _memberRef(String id, String uid) =>
      _communities.doc(id).collection(FirePaths.members).doc(uid);

  Future<Set<String>> _myIds() async {
    final snap = await _userRef(_uid).get();
    return communityIdsOf(snap.data()).toSet();
  }

  @override
  Future<Community?> findBySchool(String schoolId) async {
    final directory = SchoolDirectory.cached ?? await _loadSchools();
    final school = directory.find(schoolId);
    if (school != null) return schoolCommunityOf(schoolId, school: school);
    final doc = await _communities.doc(schoolId).get();
    final data = doc.data();
    if (data == null || data['isSchool'] != true) return null;
    return schoolCommunityOf(schoolId, docName: data['name'] as String?);
  }

  @override
  Future<Community> joinOrCreate(String schoolId) => joinSchoolCommunity(
    firestore: _db,
    uid: _uid,
    schoolId: schoolId,
    loadSchools: _loadSchools,
  );

  @override
  Future<List<CommunityInfo>> myCommunities({
    required String userId,
    required Community school,
  }) async {
    _schoolId = school.id;
    var ids = await _myIds();
    if (!ids.contains(school.id)) {
      // Okul topluluğuna otomatik üyelik.
      await joinSchoolCommunity(
        firestore: _db,
        uid: userId,
        schoolId: school.id,
        loadSchools: _loadSchools,
      );
      ids = {...ids, school.id};
    }
    final found = <String, Map<String, dynamic>>{};
    final list = ids.toList();
    for (var i = 0; i < list.length; i += _idChunk) {
      final chunk = list.sublist(i, min(i + _idChunk, list.length));
      final snap = await _communities
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      for (final d in snap.docs) {
        found[d.id] = d.data();
      }
    }
    // Silinmiş toplulukların kimliği kullanıcıda kalmış olabilir: temizle.
    final stale = ids.difference(found.keys.toSet());
    if (stale.isNotEmpty) {
      await _userRef(userId).set({
        'communityIds': FieldValue.arrayRemove(stale.toList()),
      }, SetOptions(merge: true));
    }
    final joinedAt = <String, DateTime?>{};
    await Future.wait(
      found.keys.map((id) async {
        final m = await _memberRef(id, userId).get();
        joinedAt[id] = dateOf(m.data()?['joinedAt']);
      }),
    );
    final result = [
      for (final e in found.entries)
        communityInfoFromMap(
          e.key,
          e.value,
          joined: true,
          uid: userId,
          joinedAt: joinedAt[e.key],
        ),
    ];
    result.sort((a, b) => a.isSchool == b.isSchool ? 0 : (a.isSchool ? -1 : 1));
    return result;
  }

  @override
  Future<List<CommunityInfo>> search(String query) async {
    if (query.trim().isEmpty) return const [];
    final uid = _uid;
    final mine = await _myIds();
    // Firestore Türkçe arama yapamaz: görünür toplulukları çekip uygulamada
    // süzeriz.
    final open = await _communities
        .where('visibility', isEqualTo: CommunityVisibility.open.name)
        .limit(searchFetchLimit)
        .get();
    final school = _schoolId.isEmpty
        ? null
        : await _communities
              .where(
                'visibility',
                isEqualTo: CommunityVisibility.schoolOnly.name,
              )
              .where('schoolId', isEqualTo: _schoolId)
              .limit(searchFetchLimit)
              .get();
    final docs = {
      for (final d in [...open.docs, ...?school?.docs]) d.id: d,
    };
    return [
      for (final d in docs.values)
        if (TextSearch.matches((d.data()['name'] as String?) ?? '', query))
          communityInfoFromMap(
            d.id,
            d.data(),
            joined: mine.contains(d.id),
            uid: uid,
          ),
    ];
  }

  /// Üyelik yazımı: tek WriteBatch (members + communityIds + memberCount).
  Future<void> _addMember(
    String id,
    String uid, {
    String role = MemberRole.member,
  }) {
    final batch = _db.batch();
    batch.set(
      _memberRef(id, uid),
      memberToMap(role: role, joinedAt: FieldValue.serverTimestamp()),
    );
    batch.set(_userRef(uid), {
      'communityIds': FieldValue.arrayUnion([id]),
    }, SetOptions(merge: true));
    batch.update(_communities.doc(id), {
      'memberCount': FieldValue.increment(1),
    });
    return batch.commit();
  }

  Future<CommunityInfo> _reload(String id, String uid) async {
    final doc = await _communities.doc(id).get();
    final data = doc.data();
    if (data == null) throw const CommunityException(CommunityFailure.unknown);
    final m = await _memberRef(id, uid).get();
    return communityInfoFromMap(
      id,
      data,
      joined: m.exists,
      uid: uid,
      joinedAt: dateOf(m.data()?['joinedAt']),
    );
  }

  @override
  Future<CommunityInfo> join(String id) async {
    final uid = _uid;
    final doc = await _communities.doc(id).get();
    final data = doc.data();
    if (data == null) throw const CommunityException(CommunityFailure.unknown);
    if ((await _memberRef(id, uid).get()).exists) return _reload(id, uid);
    // Okula özel topluluğa yalnızca aynı okulun üyeleri katılır.
    if (data['visibility'] == CommunityVisibility.schoolOnly.name &&
        data['schoolId'] != _schoolId) {
      throw const CommunityException(CommunityFailure.unknown);
    }
    await _addMember(id, uid);
    return _reload(id, uid);
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>> _byCode(
    String code,
  ) async {
    final key = code.trim();
    if (key.isEmpty) {
      throw const CommunityException(CommunityFailure.invalidCode);
    }
    final snap = await _communities
        .where('inviteCode', isEqualTo: key)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) {
      throw const CommunityException(CommunityFailure.invalidCode);
    }
    return snap.docs.first;
  }

  @override
  Future<CommunityInfo> previewByCode(String code) async {
    final uid = _uid;
    final doc = await _byCode(code);
    if ((await _memberRef(doc.id, uid).get()).exists) {
      throw const CommunityException(CommunityFailure.alreadyMember);
    }
    return communityInfoFromMap(doc.id, doc.data(), uid: uid);
  }

  @override
  Future<CommunityInfo> joinByCode(String code) async {
    final uid = _uid;
    final doc = await _byCode(code);
    if ((await _memberRef(doc.id, uid).get()).exists) {
      throw const CommunityException(CommunityFailure.alreadyMember);
    }
    await _addMember(doc.id, uid);
    return _reload(doc.id, uid);
  }

  /// 6 haneli rakam; başka toplulukta kullanılmayan kod bulunana kadar dener.
  Future<String> _newCode() async {
    final hi = pow(10, kInviteCodeLength).toInt();
    final lo = hi ~/ 10;
    for (var i = 0; i < 10; i++) {
      final code = '${lo + _random.nextInt(hi - lo)}';
      final used = await _communities
          .where('inviteCode', isEqualTo: code)
          .limit(1)
          .get();
      if (used.docs.isEmpty) return code;
    }
    throw const CommunityException(CommunityFailure.unknown);
  }

  @override
  Future<CommunityInfo> create({
    required String name,
    required String description,
    required CommunityVisibility visibility,
  }) async {
    final uid = _uid;
    final ref = _communities.doc();
    final code = visibility == CommunityVisibility.secret
        ? await _newCode()
        : null;
    final batch = _db.batch();
    batch.set(
      ref,
      communityToMap(
        name: name.trim(),
        description: description.trim(),
        visibility: visibility,
        schoolId: visibility == CommunityVisibility.schoolOnly
            ? _schoolId
            : null,
        founderUid: uid,
        inviteCode: code,
        createdAt: FieldValue.serverTimestamp(),
      ),
    );
    batch.set(
      ref.collection(FirePaths.members).doc(uid),
      memberToMap(
        role: MemberRole.founder,
        joinedAt: FieldValue.serverTimestamp(),
      ),
    );
    batch.set(_userRef(uid), {
      'communityIds': FieldValue.arrayUnion([ref.id]),
    }, SetOptions(merge: true));
    await batch.commit();
    return _reload(ref.id, uid);
  }

  @override
  Future<bool> isNameAvailable(String name) async {
    final snap = await _communities
        .where('nameLower', isEqualTo: TextSearch.normalize(name))
        .limit(1)
        .get();
    return snap.docs.isEmpty;
  }

  @override
  Future<CommunityInfo> setVisibility(
    String id,
    CommunityVisibility next,
  ) async {
    final uid = _uid;
    final doc = await _communities.doc(id).get();
    final data = doc.data();
    if (data == null || data['isSchool'] == true || data['founderUid'] != uid) {
      throw const CommunityException(CommunityFailure.unknown);
    }
    final code = next == CommunityVisibility.secret
        ? ((data['inviteCode'] as String?) ?? await _newCode())
        : null;
    await _communities.doc(id).update({
      'visibility': next.name,
      'inviteCode': code ?? FieldValue.delete(),
      'schoolId': next == CommunityVisibility.schoolOnly
          ? _schoolId
          : FieldValue.delete(),
    });
    return _reload(id, uid);
  }

  @override
  Future<void> leave(String id) async {
    final uid = _uid;
    final doc = await _communities.doc(id).get();
    final data = doc.data();
    if (data == null || data['isSchool'] == true) return;
    final member = _memberRef(id, uid);
    if (!(await member.get()).exists) return;
    final batch = _db.batch();
    batch.delete(member);
    batch.set(_userRef(uid), {
      'communityIds': FieldValue.arrayRemove([id]),
    }, SetOptions(merge: true));
    batch.update(_communities.doc(id), {
      'memberCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }

  /// Kurucu siler: üye belgeleri ve topluluk gider, kendi listesinden düşer.
  /// Öbür üyelerin users.communityIds'i istemciden temizlenemez; onlar bir
  /// sonraki `myCommunities` çağrısında kendiliğinden temizlenir.
  @override
  Future<void> delete(String id) async {
    final uid = _uid;
    final doc = await _communities.doc(id).get();
    final data = doc.data();
    if (data == null) return;
    if (data['founderUid'] != uid || data['isSchool'] == true) {
      throw const CommunityException(CommunityFailure.unknown);
    }
    final members = await _communities
        .doc(id)
        .collection(FirePaths.members)
        .get();
    final refs = members.docs.map((d) => d.reference).toList();
    for (var i = 0; i < refs.length; i += _batchSize) {
      final batch = _db.batch();
      for (final r in refs.sublist(i, min(i + _batchSize, refs.length))) {
        batch.delete(r);
      }
      await batch.commit();
    }
    final batch = _db.batch();
    batch.delete(_communities.doc(id));
    batch.set(_userRef(uid), {
      'communityIds': FieldValue.arrayRemove([id]),
    }, SetOptions(merge: true));
    await batch.commit();
  }
}
