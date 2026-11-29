import 'package:bende_var/data/mock/mock_data.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/messages/viewmodel/messages_view_models.dart';
import 'package:bende_var/core/widgets/listing_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  group('Karşılık verince sohbet başlar', () {
    test('ihtiyaca "Bende Var": sahibiyle yeni sohbet, en üstte', () async {
      final repo = MockChatRepository();
      final vm = MessagesViewModel(repo);
      final need = MockListingRepository().byId('n3')!; // Su ısıtıcısı, Selin T.
      final id = await vm.startChat(need, 'bende var');
      final chat = repo.byId(id)!;
      expect(repo.current.first.id, id);
      expect(chat.peerName, 'Selin T.');
      expect(chat.peerInitials, 'ST');
      expect(chat.listingKind, ListingKind.ihtiyac);
      expect(chat.messages.single.kind, MessageKind.response);
      expect(chat.messages.single.fromMe, isTrue);
      vm.dispose();
    });

    test('aynı kişi ve ilan için ikinci kez yeni sohbet açılmaz', () async {
      final repo = MockChatRepository();
      final vm = MessagesViewModel(repo);
      final item = MockListingRepository().byId('l1')!;
      final before = repo.current.length;
      final a = await vm.startChat(item, 'ödünç almak istiyorum');
      final b = await vm.startChat(item, 'tekrar');
      expect(a, b);
      expect(repo.current.length, before + 1);
      vm.dispose();
    });
  });

  group('Profil resmi', () {
    test('örnek kişilerin ilanında resim var', () {
      final repo = MockListingRepository();
      expect(repo.byId('l1')!.ownerAvatar, mockAvatars['Mert Y.']);
      expect(
        repo.current.every((l) => l.ownerAvatar != null),
        isTrue,
      );
    });

    test('baş harf ve renk adla belirlenir', () {
      expect(initialsOf('Mert Y.'), 'MY');
      expect(initialsOf('Ayşe'), 'A');
      expect(initialsOf(''), '');
      expect(toneFor('Mert Y.'), toneFor('Mert Y.'));
    });
  });

  testWidgets('satılan ilan kartına dokunulamaz, karşılık düğmesi yok', (
    tester,
  ) async {
    final sold = MockListingRepository().byId('l8')!;
    expect(sold.isSold, isTrue);
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        Scaffold(
          body: ListingCard(
            listing: sold,
            onTap: () => taps++,
            onFavorite: () {},
            onRespond: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text(sold.title));
    await tester.pump();
    expect(taps, 0);
    expect(find.text('Bende Var'), findsNothing);
  });
}
