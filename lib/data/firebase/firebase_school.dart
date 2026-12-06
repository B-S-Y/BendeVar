import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import '../school_directory.dart';
import 'firebase_mappers.dart';

/// Okul topluluğuna katılır; yoksa açar. İki kişi aynı anda kayıt olsa da
/// topluluk çift açılmasın diye belge kimliği okul kimliğidir ve işlem
/// transaction içinde yapılır (şemadan tek sapma, DEVIATIONS.md).
///
/// Üyelik üç yere birden yazılır: members belgesi, users.communityIds ve
/// memberCount. Zaten üyeyse hiçbir şey değişmez.
Future<Community> joinSchoolCommunity({
  required FirebaseFirestore firestore,
  required String uid,
  required String schoolId,
  required Future<SchoolDirectory> Function() loadSchools,
}) async {
  final directory = SchoolDirectory.cached ?? await loadSchools();
  final school = directory.find(schoolId);
  final id = school?.id ?? schoolId;

  final cRef = firestore.collection(FirePaths.communities).doc(id);
  final mRef = cRef.collection(FirePaths.members).doc(uid);
  final uRef = firestore.collection(FirePaths.users).doc(uid);
  final fallbackName = schoolCommunityOf(schoolId, school: school).name;

  final name = await firestore.runTransaction<String>((tx) async {
    final community = await tx.get(cRef);
    final member = await tx.get(mRef);
    final String docName;
    if (!community.exists) {
      docName = fallbackName;
      tx.set(
        cRef,
        schoolCommunityToMap(
          schoolId: id,
          name: docName,
          createdAt: FieldValue.serverTimestamp(),
        ),
      );
      tx.set(
        mRef,
        memberToMap(
          role: MemberRole.member,
          joinedAt: FieldValue.serverTimestamp(),
        ),
      );
    } else {
      docName = (community.data()?['name'] as String?) ?? fallbackName;
      if (!member.exists) {
        tx.update(cRef, {'memberCount': FieldValue.increment(1)});
        tx.set(
          mRef,
          memberToMap(
            role: MemberRole.member,
            joinedAt: FieldValue.serverTimestamp(),
          ),
        );
      }
    }
    tx.set(uRef, {
      'communityIds': FieldValue.arrayUnion([id]),
    }, SetOptions(merge: true));
    return docName;
  });
  return schoolCommunityOf(id, school: school, docName: name);
}
