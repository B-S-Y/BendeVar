import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';
import 'message_alerts.dart';

enum MessageFilter { all, unread }

class MessagesViewModel extends ChangeNotifier {
  MessagesViewModel(this._repo) {
    _chats = _repo.current;
    _sub = _repo.watchChats().listen((c) {
      _chats = c;
      notifyListeners();
    });
  }

  final ChatRepository _repo;
  StreamSubscription<List<Chat>>? _sub;
  List<Chat> _chats = const [];
  MessageFilter _filter = MessageFilter.all;

  MessageFilter get filter => _filter;
  int get unreadCount => _chats.where((c) => c.unread > 0).length;

  List<Chat> get visible => _filter == MessageFilter.all
      ? _chats
      : _chats.where((c) => c.unread > 0).toList();

  void setFilter(MessageFilter f) {
    _filter = f;
    notifyListeners();
  }

  /// İlan/ihtiyaç sahibiyle sohbet başlatır, sohbet kimliğini döndürür
  /// (Ana Sayfa "Bende Var", detay "Ödünç iste" / "Satın al").
  Future<String> startChat(Listing listing, String firstMessage) async {
    final chat = await _repo.startChat(
      peerId: listing.ownerId,
      listingId: listing.id,
      peerName: listing.ownerName,
      listingTitle: listing.title,
      listingKind: listing.kind,
      firstMessage: firstMessage,
    );
    return chat.id;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

class ChatViewModel extends ChangeNotifier {
  ChatViewModel(this._repo, this.chatId) {
    MessageAlerts.openChatId = chatId;
    _chat = _repo.byId(chatId);
    _repo.markRead(chatId);
    _sub = _repo.watchChats().listen((_) {
      _chat = _repo.byId(chatId);
      // Sohbet açıkken gelen mesaj hemen okunmuş sayılır.
      if ((_chat?.unread ?? 0) > 0) _repo.markRead(chatId);
      notifyListeners();
    });
  }

  final ChatRepository _repo;
  final String chatId;
  StreamSubscription<List<Chat>>? _sub;
  Chat? _chat;

  Chat? get chat => _chat;

  /// Boş mesaj gönderilmez.
  Future<bool> send(String text) async {
    final t = text.trim();
    if (t.isEmpty) return false;
    await _repo.sendMessage(chatId, t);
    return true;
  }

  /// Gelen karşılığı kabul / ret (yalnızca karşı taraftan gelen, bekleyen).
  Future<void> respond(Message m, {required bool accept}) async {
    if (m.fromMe || !m.isPending) return;
    await _repo.respond(chatId, m.id, accept: accept);
  }

  /// Bildir: MVP'de sunucu yok; seçilen neden kaydedilmiş sayılır.
  Future<void> report(int reasonIndex) async {}

  Future<void> block() => _repo.blockPeer(chatId);

  Future<void> delete() => _repo.removeChat(chatId);

  @override
  void dispose() {
    _sub?.cancel();
    if (MessageAlerts.openChatId == chatId) MessageAlerts.openChatId = null;
    super.dispose();
  }
}

class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel(this._repo, [this._chats]) {
    _items = _repo.current;
    _sub = _repo.watchNotifications().listen((n) {
      _items = n;
      notifyListeners();
    });
  }

  final NotificationRepository _repo;
  final ChatRepository? _chats;
  StreamSubscription<List<AppNotification>>? _sub;
  List<AppNotification> _items = const [];

  int get unreadCount => _items.where((n) => !n.isRead).length;

  /// Yaklaşan iadeler: gecikmiş ve yaklaşan.
  List<AppNotification> get returns => _items
      .where(
        (n) =>
            n.type == NotificationType.overdue ||
            n.type == NotificationType.dueSoon,
      )
      .toList();

  List<AppNotification> today(DateTime now) =>
      _others.where((n) => _sameDay(n.createdAt, now)).toList();

  List<AppNotification> thisWeek(DateTime now) =>
      _others.where((n) => !_sameDay(n.createdAt, now)).toList();

  Iterable<AppNotification> get _others => _items.where(
    (n) =>
        n.type != NotificationType.overdue &&
        n.type != NotificationType.dueSoon,
  );

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> markAllRead() => _repo.markAllRead();
  Future<void> markRead(String id) => _repo.markRead(id);

  /// "İade ettim": kart kalkar, karşı taraf onaylayacak.
  Future<void> markReturned(String id) => _repo.markReturned(id);

  /// Bildirimin sohbeti (ya da bildirimdeki kişiyle sohbet) varsa id'si,
  /// yoksa null.
  String? chatIdFor(AppNotification n) {
    final chats = _chats;
    if (chats == null) return null;
    if (n.chatId.isNotEmpty && chats.byId(n.chatId) != null) return n.chatId;
    return chats.chatIdForPeer(n.peerName);
  }

  /// "Mesaj at": kişiyle sohbet varsa onu, yoksa ilk mesajsız yeni bir sohbet
  /// açar (`openDirectChat`). Açılamazsa (kişi bilinmiyor) null.
  Future<String?> openChatFor(AppNotification n) async {
    final existing = chatIdFor(n);
    if (existing != null) return existing;
    final chats = _chats;
    if (chats == null) return null;
    try {
      final chat = await chats.openDirectChat(
        peerName: n.peerName,
        peerId: n.peerId,
        listingTitle: n.itemTitle,
      );
      return chat.id;
    } on StateError {
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
