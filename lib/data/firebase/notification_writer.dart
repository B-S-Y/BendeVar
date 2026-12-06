import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/models.dart';
import 'firebase_chat_mappers.dart';
import 'firebase_mappers.dart' show FirePaths;

/// Bildirim gönderme (ortak). Sunucu kodu (Cloud Functions) olmadığı için
/// bildirimi olayı yapan kişinin uygulaması karşı tarafın
/// `users/{toUid}/notifications` koleksiyonuna yazar. Bildirimler ekranı
/// (Kişi 4) bu belgeleri okur, bu yüzden her modül doğrudan Firestore'a değil
/// bu sınıfla göndermeli:
///
/// - Yeni mesaj, karşılık, kabul: Kişi 4 (`FirebaseChatRepository`).
/// - İade yaklaşıyor / gecikti: Kişi 5, `NotificationType.dueSoon` /
///   `overdue`, gecikmede [daysLate] dolu.
///
/// [id] verilirse aynı belge üzerine yazılır (ör. bir sohbet için tek "yeni
/// mesaj" bildirimi); verilmezse yeni belge açılır.
class NotificationWriter {
  NotificationWriter({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<void> send({
    required String toUid,
    required NotificationType type,
    required String fromUid,
    required String fromName,
    String itemTitle = '',
    String messageText = '',
    int daysLate = 0,
    String chatId = '',
    String? id,
  }) async {
    // Kendine bildirim gönderilmez.
    if (toUid.isEmpty || toUid == fromUid) return;
    final col = _db
        .collection(FirePaths.users)
        .doc(toUid)
        .collection(ChatPaths.notifications);
    final data = notificationToMap(
      type: type,
      fromUid: fromUid,
      fromName: fromName,
      itemTitle: itemTitle,
      messageText: messageText,
      daysLate: daysLate,
      chatId: chatId,
    );
    if (id == null) {
      await col.add(data);
    } else {
      await col.doc(id).set(data);
    }
  }
}
