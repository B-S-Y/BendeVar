import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_mappers.dart' show dateOf, enumByName;

/// Sohbet ve bildirim koleksiyonları (Kişi 4). Kullanıcı belgesi yolu
/// `FirePaths.users` (Kişi 1).
///
/// - `chats/{chatId}`: members, names, listingId, listingTitle, listingKind,
///   lastText, lastSenderId, lastAt, unread {uid: n}, hiddenFor [uid],
///   agreement {place, from, to, price}, createdAt
/// - `chats/{chatId}/messages/{id}`: senderId, text, kind, status, sentAt
/// - `users/{uid}/notifications/{id}`: type, fromUid, fromName, itemTitle,
///   messageText, daysLate, chatId, isRead, createdAt
abstract final class ChatPaths {
  static const String chats = 'chats';
  static const String messages = 'messages';
  static const String notifications = 'notifications';
}

/// Karşılık mesajının durumu (`messages.status`).
abstract final class ResponseState {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String rejected = 'rejected';
}

/// Aynı ilan için aynı iki kişinin tek sohbeti olur: kimlik ilandan ve iki
/// uid'den (sıralı) türetilir, böylece sorgu ve dizin gerekmez.
String chatDocId(String listingId, String uidA, String uidB) {
  final pair = [uidA, uidB]..sort();
  final item = listingId.isEmpty ? 'direct' : listingId;
  return '${item}_${pair[0]}_${pair[1]}';
}

/// Belgedeki üyelerden karşı tarafın uid'si (bulunamazsa boş).
String peerOf(Map<String, dynamic> chat, String myUid) {
  final members = List<String>.from(chat['members'] as List? ?? const []);
  return members.firstWhere((m) => m != myUid, orElse: () => '');
}

/// Kullanıcı sohbeti kendi listesinden sildiyse true.
bool isHiddenFor(Map<String, dynamic> chat, String uid) =>
    (chat['hiddenFor'] as List? ?? const []).contains(uid);

int unreadFor(Map<String, dynamic> chat, String uid) {
  final map = chat['unread'];
  if (map is! Map) return 0;
  final v = map[uid];
  return v is num ? v.toInt() : 0;
}

/// Yeni sohbet belgesi. İlk mesajı gönderen [myUid]; karşı tarafta 1 okunmamış.
Map<String, Object?> newChatToMap({
  required String myUid,
  required String myName,
  required String peerUid,
  required String peerName,
  required String listingId,
  required String listingTitle,
  required ListingKind listingKind,
  required String firstText,
}) => {
  'members': [myUid, peerUid],
  'names': {myUid: myName, peerUid: peerName},
  'listingId': listingId,
  'listingTitle': listingTitle,
  'listingKind': listingKind.name,
  'lastText': firstText,
  'lastSenderId': myUid,
  'lastAt': FieldValue.serverTimestamp(),
  'unread': {myUid: 0, peerUid: 1},
  'hiddenFor': <String>[],
  'createdAt': FieldValue.serverTimestamp(),
};

/// Mesaj belgesi. Karşılık mesajı "bekleniyor" durumuyla başlar.
Map<String, Object?> messageToMap({
  required String senderId,
  required String text,
  MessageKind kind = MessageKind.text,
}) => {
  'senderId': senderId,
  'text': text,
  'kind': kind.name,
  if (kind == MessageKind.response) 'status': ResponseState.pending,
  'sentAt': FieldValue.serverTimestamp(),
};

Message messageFromMap(String id, Map<String, dynamic> d, String myUid) {
  final status = d['status'];
  return Message(
    id: id,
    text: (d['text'] as String?) ?? '',
    // Sunucu saati henüz yazılmadıysa (gönderim sürerken) şimdiki an.
    sentAt: dateOf(d['sentAt']) ?? DateTime.now(),
    fromMe: d['senderId'] == myUid,
    kind: enumByName(MessageKind.values, d['kind'], MessageKind.text),
    accepted: status == ResponseState.accepted,
    rejected: status == ResponseState.rejected,
  );
}

Agreement? agreementFromMap(Object? value) {
  if (value is! Map) return null;
  final from = dateOf(value['from']);
  final to = dateOf(value['to']);
  if (from == null || to == null) return null;
  final price = value['price'];
  return Agreement(
    place: (value['place'] as String?) ?? '',
    from: from,
    to: to,
    price: price is num ? price.toDouble() : null,
  );
}

/// Sohbet belgesi + yüklenmiş mesajları → [Chat].
Chat chatFromMap(
  String id,
  Map<String, dynamic> d,
  String myUid,
  List<Message> messages,
) {
  final peer = peerOf(d, myUid);
  final names = d['names'] is Map ? d['names'] as Map : const {};
  final peerName = (names[peer] as String?) ?? '';
  return Chat(
    id: id,
    peerId: peer,
    listingId: (d['listingId'] as String?) ?? '',
    dealId: (d['dealId'] as String?) ?? '',
    peerName: peerName,
    peerInitials: initialsOf(peerName),
    peerTone: toneFor(peerName),
    listingTitle: (d['listingTitle'] as String?) ?? '',
    listingKind: enumByName(
      ListingKind.values,
      d['listingKind'],
      ListingKind.ilan,
    ),
    messages: messages,
    unread: unreadFor(d, myUid),
    agreement: agreementFromMap(d['agreement']),
  );
}

/// Bildirim belgesi (bkz. `NotificationWriter`).
Map<String, Object?> notificationToMap({
  required NotificationType type,
  required String fromUid,
  required String fromName,
  String itemTitle = '',
  String messageText = '',
  int daysLate = 0,
  String chatId = '',
}) => {
  'type': type.name,
  'fromUid': fromUid,
  'fromName': fromName,
  'itemTitle': itemTitle,
  'messageText': messageText,
  'daysLate': daysLate,
  'chatId': chatId,
  'isRead': false,
  'createdAt': FieldValue.serverTimestamp(),
};

AppNotification notificationFromMap(String id, Map<String, dynamic> d) {
  final name = (d['fromName'] as String?) ?? '';
  final overdueDays = d['daysLate'];
  return AppNotification(
    id: id,
    type: enumByName(
      NotificationType.values,
      d['type'],
      NotificationType.message,
    ),
    createdAt: dateOf(d['createdAt']) ?? DateTime.now(),
    peerId: (d['fromUid'] as String?) ?? '',
    peerName: name,
    peerInitials: initialsOf(name),
    peerTone: toneFor(name),
    itemTitle: (d['itemTitle'] as String?) ?? '',
    messageText: (d['messageText'] as String?) ?? '',
    daysLate: overdueDays is num ? overdueDays.toInt() : 0,
    chatId: (d['chatId'] as String?) ?? '',
    isRead: d['isRead'] == true,
  );
}

/// `listings/{id}/responses/{uid}`: Kişi 3'ün `responseFromMap`'i okur
/// (responderName, text, createdAt).
Map<String, Object?> listingResponseToMap({
  required String responderId,
  required String responderName,
  required String text,
  required String chatId,
}) => {
  'responderId': responderId,
  'responderName': responderName,
  'text': text,
  'chatId': chatId,
  'createdAt': FieldValue.serverTimestamp(),
};

/// `users/{uid}/blocked/{peerUid}`: Kişi 1'in Engellenenler ekranı
/// (`blockedFromMap`) name ve communityName okur, blockedAt'e göre sıralar.
Map<String, Object?> blockedEntryToMap({
  required String name,
  required String communityName,
}) => {
  'name': name,
  'communityName': communityName,
  'blockedAt': FieldValue.serverTimestamp(),
};
