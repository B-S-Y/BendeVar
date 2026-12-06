import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/data/firebase/firebase_chat_mappers.dart';
import 'package:bende_var/data/firebase/firebase_mappers.dart'
    show blockedFromMap;
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/messages/viewmodel/messages_view_models.dart';

void main() {
  group('sohbet kimliği', () {
    test('iki kişi ve ilan için aynı kimlik (sıra fark etmez)', () {
      expect(chatDocId('l1', 'b', 'a'), chatDocId('l1', 'a', 'b'));
      expect(chatDocId('l1', 'a', 'b'), 'l1_a_b');
      expect(chatDocId('l2', 'a', 'b'), isNot(chatDocId('l1', 'a', 'b')));
      expect(chatDocId('', 'a', 'b'), 'direct_a_b');
    });
  });

  group('sohbet belgesi', () {
    final at = DateTime(2026, 12, 6, 14, 30);
    Map<String, dynamic> doc() => {
      'members': ['me', 'mert'],
      'names': {'me': 'Elif Y.', 'mert': 'Mert Y.'},
      'listingId': 'l1',
      'listingTitle': 'Kamp sandalyesi',
      'listingKind': 'ihtiyac',
      'unread': {'me': 2, 'mert': 0},
      'hiddenFor': ['mert'],
      'agreement': {
        'place': 'Kütüphane önü',
        'from': Timestamp.fromDate(at),
        'to': Timestamp.fromDate(at.add(const Duration(days: 3))),
        'price': 50,
      },
    };

    test('karşı taraf, okunmamış ve gizleme', () {
      final d = doc();
      expect(peerOf(d, 'me'), 'mert');
      expect(peerOf(d, 'mert'), 'me');
      expect(unreadFor(d, 'me'), 2);
      expect(unreadFor(d, 'yok'), 0);
      expect(isHiddenFor(d, 'mert'), isTrue);
      expect(isHiddenFor(d, 'me'), isFalse);
    });

    test('chatFromMap alanları doldurur', () {
      final msg = Message(id: 'm1', text: 'merhaba', sentAt: at, fromMe: false);
      final c = chatFromMap('c1', doc(), 'me', [msg]);
      expect(c.id, 'c1');
      expect(c.peerId, 'mert');
      expect(c.peerName, 'Mert Y.');
      expect(c.peerInitials, 'MY');
      expect(c.listingId, 'l1');
      expect(c.listingKind, ListingKind.ihtiyac);
      expect(c.unread, 2);
      expect(c.agreement?.place, 'Kütüphane önü');
      expect(c.agreement?.price, 50);
      expect(c.last.text, 'merhaba');
    });

    test('eksik alanlar güvenli varsayılanla okunur', () {
      final c = chatFromMap('c2', {'members': ['me']}, 'me', const []);
      expect(c.peerId, '');
      expect(c.peerName, '');
      expect(c.listingKind, ListingKind.ilan);
      expect(c.unread, 0);
      expect(c.agreement, isNull);
    });

    test('yeni sohbette karşı tarafta 1 okunmamış', () {
      final m = newChatToMap(
        myUid: 'me',
        myName: 'Elif Y.',
        peerUid: 'mert',
        peerName: 'Mert Y.',
        listingId: 'l1',
        listingTitle: 'Kamp sandalyesi',
        listingKind: ListingKind.ilan,
        firstText: 'ödünç alabilir miyim?',
      );
      expect(m['members'], ['me', 'mert']);
      expect(m['unread'], {'me': 0, 'mert': 1});
      expect(m['listingKind'], 'ilan');
      expect(m['hiddenFor'], isEmpty);
      expect(m['lastAt'], isA<FieldValue>());
    });
  });

  group('mesaj', () {
    test('gönderen ve karşılık durumu', () {
      final at = DateTime(2026, 12, 6);
      final mine = messageFromMap('m1', {
        'senderId': 'me',
        'text': 'bende var',
        'kind': 'response',
        'status': 'accepted',
        'sentAt': Timestamp.fromDate(at),
      }, 'me');
      expect(mine.fromMe, isTrue);
      expect(mine.kind, MessageKind.response);
      expect(mine.accepted, isTrue);
      expect(mine.isPending, isFalse);
      expect(mine.sentAt, at);

      final theirs = messageFromMap('m2', {
        'senderId': 'mert',
        'text': 'olur',
        'kind': 'response',
        'status': 'pending',
      }, 'me');
      expect(theirs.fromMe, isFalse);
      expect(theirs.isPending, isTrue);
    });

    test('karşılık mesajı bekleniyor durumuyla yazılır', () {
      final r = messageToMap(
        senderId: 'me',
        text: 'bende var',
        kind: MessageKind.response,
      );
      expect(r['status'], ResponseState.pending);
      final t = messageToMap(senderId: 'me', text: 'selam');
      expect(t.containsKey('status'), isFalse);
      expect(t['kind'], 'text');
    });
  });

  group('bildirim', () {
    test('yazılan belge geri okunur', () {
      final m = notificationToMap(
        type: NotificationType.overdue,
        fromUid: 'mert',
        fromName: 'Mert Y.',
        itemTitle: 'Uzatma kablosu',
        daysLate: 2,
        chatId: 'c1',
      );
      expect(m['isRead'], isFalse);
      final n = notificationFromMap('n1', m);
      expect(n.type, NotificationType.overdue);
      expect(n.peerId, 'mert');
      expect(n.peerName, 'Mert Y.');
      expect(n.peerInitials, 'MY');
      expect(n.daysLate, 2);
      expect(n.chatId, 'c1');
      expect(n.isRead, isFalse);
    });

    test('bilinmeyen tür mesaj sayılır', () {
      final n = notificationFromMap('n2', {'type': 'yok'});
      expect(n.type, NotificationType.message);
      expect(n.peerName, '');
    });
  });

  test('Engelle belgesi Engellenenler ekranının okuduğu biçimde', () {
    final m = blockedEntryToMap(
      name: 'Mert Y.',
      communityName: 'Yıldız Teknik Üniversitesi',
    );
    expect(m['blockedAt'], isA<FieldValue>());
    final b = blockedFromMap('mert', Map<String, dynamic>.from(m));
    expect(b.id, 'mert');
    expect(b.name, 'Mert Y.');
    expect(b.communityName, 'Yıldız Teknik Üniversitesi');
  });

  test('ilan yanıtı Kişi 3\'ün okuduğu alanlarla yazılır', () {
    final m = listingResponseToMap(
      responderId: 'me',
      responderName: 'Elif Y.',
      text: 'bende var',
      chatId: 'c1',
    );
    expect(m['responderName'], 'Elif Y.');
    expect(m['text'], 'bende var');
    expect(m['createdAt'], isA<FieldValue>());
  });

  group('mock ile kimlikler', () {
    test('aynı kişi ve ilan için ikinci sohbet açılmaz (peerId)', () async {
      final repo = MockChatRepository();
      final a = await repo.startChat(
        peerId: 'u-test',
        listingId: 'test-l1',
        peerName: 'Deneme K.',
        listingTitle: 'Deneme eşyası',
        listingKind: ListingKind.ilan,
        firstMessage: 'ödünç almak istiyorum',
      );
      final b = await repo.startChat(
        peerId: 'u-test',
        listingId: 'test-l1',
        peerName: 'Deneme K.',
        listingTitle: 'Deneme eşyası',
        listingKind: ListingKind.ilan,
        firstMessage: 'tekrar',
      );
      expect(b.id, a.id);
      expect(a.peerId, 'u-test');
      expect(a.listingId, 'test-l1');
    });

    test('bildirimdeki chatId varsa o sohbet açılır', () async {
      final chats = MockChatRepository();
      final c = await chats.startChat(
        peerId: 'u-test',
        listingId: 'test-l1',
        peerName: 'Deneme K.',
        listingTitle: 'Deneme eşyası',
        listingKind: ListingKind.ilan,
        firstMessage: 'merhaba',
      );
      final vm = NotificationsViewModel(MockNotificationRepository(), chats);
      final n = AppNotification(
        id: 'n1',
        type: NotificationType.message,
        createdAt: DateTime(2026, 12, 6),
        peerName: 'Başka Ad',
        peerInitials: 'BA',
        peerTone: AvatarTone.info,
        chatId: c.id,
      );
      expect(vm.chatIdFor(n), c.id);
      vm.dispose();
    });
  });
}
