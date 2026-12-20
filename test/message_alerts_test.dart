import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/data/firebase/firebase_chat_mappers.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/data/repositories/repositories.dart';
import 'package:bende_var/features/messages/viewmodel/message_alerts.dart';
import 'package:bende_var/features/messages/viewmodel/messages_view_models.dart';

/// Yalnızca akış ve okuma; öbür metotlar kullanılmaz.
class _FakeChats implements ChatRepository {
  final StreamController<List<Chat>> ctrl =
      StreamController<List<Chat>>.broadcast();
  List<Chat> items = const [];

  void emit(List<Chat> list) {
    items = list;
    ctrl.add(list);
  }

  @override
  List<Chat> get current => items;

  @override
  Stream<List<Chat>> watchChats() => ctrl.stream;

  @override
  Chat? byId(String id) {
    for (final c in items) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<void> markRead(String chatId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Chat _chat(String id, List<Message> messages, {int unread = 0}) => Chat(
  id: id,
  peerName: 'Mert Y.',
  peerInitials: 'MY',
  peerTone: AvatarTone.info,
  listingTitle: 'Kamp sandalyesi',
  listingKind: ListingKind.ilan,
  messages: messages,
  unread: unread,
);

Message _msg(String id, DateTime at, {bool fromMe = false}) =>
    Message(id: id, text: 'mesaj $id', sentAt: at, fromMe: fromMe);

void main() {
  final start = DateTime(2026, 12, 20, 22);
  late _FakeChats chats;
  late List<String> shown;
  late MessageAlerts alerts;

  setUp(() {
    chats = _FakeChats();
    shown = [];
    MessageAlerts.openChatId = null;
    alerts = MessageAlerts(
      chats,
      now: () => start,
      show: (c, m) async => shown.add('${c.id}:${m.id}'),
    )..start();
  });

  tearDown(() => alerts.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('yeni gelen mesajda bildirim, eski mesajda yok', () async {
    final old = _msg('m1', start.subtract(const Duration(hours: 1)));
    chats.emit([_chat('c1', [old])]);
    await settle();
    expect(shown, isEmpty);

    final fresh = _msg('m2', start.add(const Duration(minutes: 1)));
    chats.emit([_chat('c1', [old, fresh])]);
    await settle();
    expect(shown, ['c1:m2']);

    // Aynı mesaj tekrar gelirse ikinci bildirim yok.
    chats.emit([_chat('c1', [old, fresh])]);
    await settle();
    expect(shown, ['c1:m2']);
  });

  test('kendi mesajım ve açık sohbet için bildirim yok', () async {
    final at = start.add(const Duration(minutes: 1));
    chats.emit([_chat('c1', [_msg('m1', at, fromMe: true)])]);
    await settle();
    expect(shown, isEmpty);

    MessageAlerts.openChatId = 'c2';
    chats.emit([_chat('c2', [_msg('m2', at)])]);
    await settle();
    expect(shown, isEmpty);
  });

  test('Mesajlar bildirimi kapalıysa gösterilmez', () async {
    alerts.dispose();
    alerts = MessageAlerts(
      chats,
      now: () => start,
      enabled: () async => false,
      show: (c, m) async => shown.add(c.id),
    )..start();
    chats.emit([
      _chat('c1', [_msg('m1', start.add(const Duration(minutes: 1)))]),
    ]);
    await settle();
    expect(shown, isEmpty);
  });

  test('sohbet ekranı açıkken açık sohbet işaretlenir, kapanınca kalkar', () {
    final vm = ChatViewModel(chats, 'c9');
    expect(MessageAlerts.openChatId, 'c9');
    vm.dispose();
    expect(MessageAlerts.openChatId, isNull);
  });

  test('sohbet belgesindeki dealId okunur', () {
    final c = chatFromMap('c1', {
      'members': ['me', 'mert'],
      'dealId': 'd1',
    }, 'me', const []);
    expect(c.dealId, 'd1');
    expect(chatFromMap('c2', {'members': ['me']}, 'me', const []).dealId, '');
  });
}
