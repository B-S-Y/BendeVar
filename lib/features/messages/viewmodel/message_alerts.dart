import 'dart:async';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// Yeni gelen mesajı yakalar ve telefona bildirim gösterilmesini ister.
///
/// - Yalnızca karşı taraftan gelen ve izleme başladıktan sonra yazılan son
///   mesaj için (açılışta eski mesajlar için bildirim çıkmaz).
/// - O an açık olan sohbet için bildirim çıkmaz ([openChatId]).
/// - Aynı mesaj için bir kez.
class MessageAlerts {
  MessageAlerts(
    this._chats, {
    required this.show,
    this.enabled,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ChatRepository _chats;

  /// Bildirimi gösterir (sohbet ve son mesajı).
  final Future<void> Function(Chat chat, Message message) show;

  /// Kullanıcı "Mesajlar" bildirimini kapattıysa false (Ayarlar → Bildirimler).
  final Future<bool> Function()? enabled;

  final DateTime Function() _now;

  /// Ekranda açık sohbet (ChatViewModel yazar).
  static String? openChatId;

  StreamSubscription<List<Chat>>? _sub;
  DateTime _since = DateTime.now();
  final Map<String, String> _seen = {};

  void start() {
    _since = _now();
    _sub?.cancel();
    _sub = _chats.watchChats().listen(_onChats);
  }

  void _onChats(List<Chat> list) {
    for (final c in list) {
      if (c.messages.isEmpty) continue;
      final last = c.last;
      if (_seen[c.id] == last.id) continue;
      _seen[c.id] = last.id;
      if (last.fromMe) continue;
      if (!last.sentAt.isAfter(_since)) continue;
      if (c.id == openChatId) continue;
      unawaited(_alert(c, last));
    }
  }

  Future<void> _alert(Chat chat, Message message) async {
    final check = enabled;
    if (check != null && !await check()) return;
    await show(chat, message);
  }

  /// Sohbet kimliğinden bildirim numarası (sohbet başına tek bildirim).
  static int idFor(String chatId) => chatId.hashCode & 0x7fffffff;

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
