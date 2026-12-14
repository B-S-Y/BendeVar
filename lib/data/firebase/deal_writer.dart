import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart' show ListingKind;
import 'firebase_chat_mappers.dart' show ChatPaths, ResponseState, peerOf;
import 'firebase_listing_mappers.dart' show ListingPaths, ListingStatus;
import 'firebase_mappers.dart' show FirePaths;
import 'firebase_profile_mappers.dart';

/// Kabul anı (ortak · Kişi 4 ve Kişi 5). Bir karşılık kabul edilince ödünç
/// işlemi buradan açılır; iki yol da bu sınıfı çağırır:
///
/// - Sohbette karşılık kartındaki "Kabul et" (`FirebaseChatRepository.respond`)
/// - Profil → İhtiyaçlarım → "Kabul et" (`FirebaseProfileRepository.acceptResponse`)
///
/// Tek bir WriteBatch ile yazılanlar (şema taslağı, "Kabul anı"):
/// 1. `deals/{yeni}`: işlem (bkz. [planDeal])
/// 2. `chats/{id}`: `agreement` (Anlaşma özeti kartı) ve `dealId`
/// 3. `chats/{id}/messages/{karşılık}`: `status = accepted`
/// 4. `listings/{id}`: ihtiyaçsa `status = closed` (ilan yayında kalır)
/// 5. `listings/{id}/responses/{uid}`: `status = accepted`
///
/// Kabul eden her zaman ilanın / ihtiyacın sahibidir (karşılığı o alır); 4. ve
/// 5. adımlar yalnızca o zaman yazılır.
class DealWriter {
  DealWriter({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Ağ yoksa okumaların en uzun beklemesi.
  static const Duration readTimeout = Duration(seconds: 10);

  /// [chatId] sohbetindeki karşılığı [accepterUid] adına kabul eder ve işlemin
  /// kimliğini döndürür. [messageId] verilmezse sohbetteki bekleyen karşılık
  /// mesajı aranır. Sohbette açık bir işlem zaten varsa yenisi açılmaz (iki kez
  /// basılırsa ya da iki yoldan kabul edilirse), var olanın kimliği döner.
  Future<String> accept({
    required String chatId,
    required String accepterUid,
    String? messageId,
    DateTime? now,
  }) async {
    final chatRef = _db.collection(ChatPaths.chats).doc(chatId);
    final chatSnap = await chatRef.get().timeout(readTimeout);
    final chat = chatSnap.data();
    if (chat == null) throw StateError('accept: sohbet yok ($chatId)');

    final msgId = messageId ?? await _pendingResponseId(chatRef);

    // Aynı sohbette açık işlem varsa yalnızca mesajın durumu güncellenir.
    final oldDealId = chat['dealId'];
    if (oldDealId is String && oldDealId.isNotEmpty) {
      final old = await _db
          .collection(ProfilePaths.deals)
          .doc(oldDealId)
          .get()
          .timeout(readTimeout);
      if (old.exists && DealState.isOpen(old.data()?['status'])) {
        if (msgId != null) {
          await chatRef.collection(ChatPaths.messages).doc(msgId).update({
            'status': ResponseState.accepted,
          });
        }
        return oldDealId;
      }
    }

    final listingId = (chat['listingId'] as String?) ?? '';
    final listingRef = listingId.isEmpty
        ? null
        : _db.collection(ListingPaths.listings).doc(listingId);
    final listing =
        (await listingRef?.get().timeout(readTimeout))?.data() ??
        <String, dynamic>{
          'title': chat['listingTitle'],
          'kind': chat['listingKind'],
          'ownerId': accepterUid,
        };
    final listingOwner = (listing['ownerId'] as String?) ?? accepterUid;
    // Karşılığı veren: sohbetteki diğer kişi (sahibin gözünden).
    final responder = peerOf(chat, listingOwner);
    if (responder.isEmpty) throw StateError('accept: karşı taraf yok');
    final isOwner = listingOwner == accepterUid;

    final responseRef = listingRef
        ?.collection(ListingPaths.responses)
        .doc(responder);
    final response = isOwner
        ? (await responseRef?.get().timeout(readTimeout))?.data()
        : null;

    final plan = planDeal(
      listing: listing,
      listingOwnerId: listingOwner,
      responderId: responder,
      response: response ?? const {},
      now: now ?? DateTime.now(),
    );

    final names = <String, String>{};
    final chatNames = chat['names'];
    if (chatNames is Map) {
      for (final e in chatNames.entries) {
        if (e.key is String && e.value is String) {
          names[e.key as String] = e.value as String;
        }
      }
    }
    final fullNames = await _fullNames([plan.ownerId, plan.borrowerId], names);

    final dealRef = _db.collection(ProfilePaths.deals).doc();
    final batch = _db.batch()
      ..set(
        dealRef,
        newDealToMap(
          plan: plan,
          listingId: listingId,
          chatId: chatId,
          names: names,
          fullNames: fullNames,
        ),
      )
      ..update(chatRef, {
        'agreement': agreementToMap(plan),
        'dealId': dealRef.id,
      });
    if (msgId != null) {
      batch.update(chatRef.collection(ChatPaths.messages).doc(msgId), {
        'status': ResponseState.accepted,
      });
    }
    if (isOwner && listingRef != null) {
      if (listing['kind'] == ListingKind.ihtiyac.name) {
        batch.update(listingRef, {'status': ListingStatus.closed});
      }
      if (response != null && responseRef != null) {
        batch.update(responseRef, {'status': AnswerState.accepted});
      }
    }
    await batch.commit();
    return dealRef.id;
  }

  /// Sohbetteki bekleyen karşılık mesajı (en yenisi). İki eşitlik süzgeci
  /// bileşik dizin istemez; sıralama burada yapılır.
  Future<String?> _pendingResponseId(
    DocumentReference<Map<String, dynamic>> chatRef,
  ) async {
    final snap = await chatRef
        .collection(ChatPaths.messages)
        .where('kind', isEqualTo: 'response')
        .where('status', isEqualTo: ResponseState.pending)
        .limit(10)
        .get()
        .timeout(readTimeout);
    if (snap.docs.isEmpty) return null;
    final docs = snap.docs.toList()
      ..sort((a, b) {
        final x = a.data()['sentAt'];
        final y = b.data()['sentAt'];
        if (x is Timestamp && y is Timestamp) return y.compareTo(x);
        return 0;
      });
    return docs.first.id;
  }

  /// Ad soyadlar `users/{uid}.displayName`'den (okunamazsa kısa ad).
  Future<Map<String, String>> _fullNames(
    List<String> uids,
    Map<String, String> fallback,
  ) async {
    final out = <String, String>{};
    for (final uid in uids) {
      String? name;
      try {
        final snap = await _db
            .collection(FirePaths.users)
            .doc(uid)
            .get()
            .timeout(readTimeout);
        name = snap.data()?['displayName'] as String?;
      } catch (_) {
        name = null;
      }
      out[uid] = name != null && name.isNotEmpty ? name : (fallback[uid] ?? '');
    }
    return out;
  }
}
