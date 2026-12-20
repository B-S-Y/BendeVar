import 'package:bende_var/data/mock/mock_data.dart';
import 'package:bende_var/data/mock/mock_profile_repository.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/data/models/profile_models.dart';
import 'package:bende_var/data/repositories/profile_repository.dart';
import 'package:bende_var/features/messages/viewmodel/messages_view_models.dart';
import 'package:bende_var/features/profile/view/profile_page.dart';
import 'package:bende_var/features/profile/viewmodel/profile_view_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// Profil ve işlem yönetimi (Kişi 5 · 5.01–5.23).
void main() {
  setUpAll(initTestEnv);

  group('MockProfileRepository', () {
    test('Bekleyenler: yeni karşılık, gecikme, teslim al', () async {
      final repo = MockProfileRepository();
      final p = await repo.pending();
      expect(p.map((e) => e.kind).toList(), [
        PendingProfileKind.newResponses,
        PendingProfileKind.overdue,
        PendingProfileKind.handover,
      ]);
      expect(p.first.itemTitle, 'Kamp sandalyesi');
      expect(p.first.count, 2);
      expect(p[1].daysLate, 1);
    });

    test('Karşılık kabul edilince işlem açılır, ihtiyaç kapanır', () async {
      final repo = MockProfileRepository();
      final id = await repo.acceptResponse('n1', 'r1');
      final deal = (await repo.deal(id))!;
      expect(deal.title, 'Kamp sandalyesi');
      expect(deal.peerName, 'Deniz K.');
      expect(deal.status, DealStatus.awaitingHandover);
      final needs = await repo.needs();
      expect(needs.firstWhere((n) => n.id == 'n1').closed, isTrue);
    });

    test('Kod: hatalıysa hata, doğruysa teslim → iade', () async {
      final repo = MockProfileRepository();
      await expectLater(
        repo.confirmCode('d3', '12'),
        throwsA(isA<InvalidCodeException>()),
      );
      expect(await repo.confirmCode('d3', '482715'), CodeStep.handover);
      expect((await repo.deal('d3'))!.status, DealStatus.onLoan);
      expect(await repo.confirmCode('d3', '111111'), CodeStep.giveBack);
      final done = (await repo.deal('d3'))!;
      expect(done.status, DealStatus.completed);
      expect(done.returnedAt, isNotNull);
    });

    test('Erken iade kabul edilince iade tarihi ve yeri değişir', () async {
      final repo = MockProfileRepository();
      final before = (await repo.deal('d5'))!;
      final request = before.earlyReturn!;
      await repo.answerEarlyReturn('d5', accept: true);
      final after = (await repo.deal('d5'))!;
      expect(after.earlyReturn, isNull);
      expect(after.dueAt, request.at);
      expect(after.place, request.place);
    });
  });

  group('ProfileViewModel', () {
    test('Kullanıcı değişince önceki kullanıcının verisi kalmaz', () async {
      final vm = ProfileViewModel(MockProfileRepository());
      addTearDown(vm.dispose);
      vm.bindUser(mockUser);
      await vm.reload();
      await vm.save(vm.details!.copyWith(bio: 'Elif bio'));
      expect(vm.details!.bio, 'Elif bio');

      final other = mockAccounts.first.user;
      vm.bindUser(other);
      expect(vm.details, isNull);
      await vm.reload();
      expect(vm.userId, other.id);
      expect(vm.details!.bio, isNot('Elif bio'));
      expect(vm.borrowedCount, 3);
      expect(vm.lentCount, 3);
    });

    test('Profil fotoğrafı kaydedilir', () async {
      final vm = ProfileViewModel(MockProfileRepository());
      addTearDown(vm.dispose);
      vm.bindUser(mockUser);
      await vm.reload();
      expect(vm.details!.photoPath, isNull);
      await vm.save(vm.details!.copyWith(photoPath: '/tmp/me.jpg'));
      await vm.reload();
      expect(vm.details!.photoPath, '/tmp/me.jpg');
    });

    test('Başka profil: Ana Sayfa\'daki gerçek ilanlar', () async {
      final listings = MockListingRepository();
      final vm = PublicProfileViewModel(
        MockProfileRepository(),
        'Mert Y.',
        listings: listings,
      );
      addTearDown(vm.dispose);
      await vm.reload();
      final all = [...vm.listingItems, ...vm.listingNeeds];
      expect(all, isNotEmpty);
      expect(all.every((x) => x.ownerName == 'Mert Y.'), isTrue);
      expect(vm.listingItems.every((x) => x.kind == ListingKind.ilan), isTrue);
    });

    test('Ödünçlerim süzgeci: Aktif / Geçmiş', () async {
      final vm = LoansViewModel(MockProfileRepository());
      addTearDown(vm.dispose);
      await vm.reload();
      expect(vm.visible.map((d) => d.title), contains('Darbeli matkap'));
      vm.setFilter(LoanFilter.active);
      expect(vm.visible.every((d) => d.isActive), isTrue);
      vm.setFilter(LoanFilter.past);
      expect(vm.visible.every((d) => !d.isActive), isTrue);
      vm.setDirection(LoanDirection.lent);
      vm.setFilter(LoanFilter.active);
      expect(vm.visible.length, 3);
    });
  });

  group('Ekranlar', () {
    Future<void> openProfile(WidgetTester tester) async {
      await pumpApp(tester);
      await signIn(tester);
      await tester.tap(find.byIcon(LucideIcons.user));
      // Önce ekran çizilsin (profil verisi ilk çizimde yüklenmeye başlar),
      // sonra sahte depo gecikmesi geçsin.
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    Future<void> scrollTo(WidgetTester tester, Finder target) async {
      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ProfilePage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // Kenarı görünür olunca durur; satır alt menünün altında kalmasın.
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
    }

    testWidgets('5.01 Profil: bekleyenler ve menü', (tester) async {
      await openProfile(tester);
      expect(find.text('Elif Yıldırım'), findsOneWidget);
      expect(find.text('Bekleyenler'), findsOneWidget);
      expect(find.text('2 yeni karşılık'), findsOneWidget);
      await scrollTo(tester, find.byKey(const Key('profile-menu-history')));
      expect(find.text('İhtiyaçlarım ve karşılıklar'), findsOneWidget);
      expect(find.text('İşlem geçmişi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.07 → 5.10: geciken işlem detayı', (tester) async {
      await openProfile(tester);
      await scrollTo(tester, find.byKey(const Key('profile-borrowed')));
      await tester.tap(find.byKey(const Key('profile-borrowed')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Ödünçlerim'), findsOneWidget);
      await tester.tap(find.byKey(const Key('loan-d1')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('İşlem detayı'), findsOneWidget);
      expect(find.text('İade tarihi geçti'), findsOneWidget);
      expect(find.text('Can Demir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.15 → 5.16: karşılık kabul edilir', (tester) async {
      await openProfile(tester);
      await scrollTo(tester, find.byKey(const Key('profile-menu-needs')));
      await tester.tap(find.byKey(const Key('profile-menu-needs')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Kamp sandalyesi'), findsOneWidget);
      await tester.tap(find.byKey(const Key('accept-r1')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Anlaştınız!'), findsOneWidget);
      expect(find.text('Kamp sandalyesi · Deniz K.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.02: biyografi kaydedilir, profilde görünür', (tester) async {
      await openProfile(tester);
      await tester.tap(find.byKey(const Key('profile-edit')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Profili düzenle'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('edit-bio')), 'Yeni bio');
      await tester.tap(find.byKey(const Key('profile-save')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Yeni bio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.04 → Şikâyet et gönderilir', (tester) async {
      await openProfile(tester);
      await scrollTo(tester, find.byKey(const Key('profile-borrowed')));
      await tester.tap(find.byKey(const Key('profile-borrowed')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('loan-d1')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Can Demir'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.ellipsisVertical));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('public-report')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Kullanıcıyı şikâyet et'), findsOneWidget);
      await tester.tap(find.byKey(const Key('user-report-fake')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('user-report-send')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Şikâyetin alındı, inceleyeceğiz.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.17 İşlem geçmişi açılır', (tester) async {
      await openProfile(tester);
      await scrollTo(tester, find.byKey(const Key('profile-menu-history')));
      await tester.tap(find.byKey(const Key('profile-menu-history')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Valiz'), findsOneWidget);
      expect(find.text('İptal'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
  // "Yakında" kalktı: mesaj, engelle, düzenle, anlaşma detayı gerçekten çalışır.
  group('Tam sürüm', () {
    test('Sohbet yoksa ilk mesajsız yeni sohbet açılır, ilk mesajla listeye '
        'girer', () async {
      final chats = MockChatRepository();
      final before = chats.current.length;
      final chat = await chats.openDirectChat(
        peerName: 'Deniz K.',
        listingTitle: 'Kamp sandalyesi',
        listingKind: ListingKind.ihtiyac,
      );
      expect(chat.messages, isEmpty);
      expect(chats.current.length, before);
      expect(chats.byId(chat.id), isNotNull);
      final again = await chats.openDirectChat(
        peerName: 'Deniz K.',
        listingTitle: 'Kamp sandalyesi',
      );
      expect(again.id, chat.id);
      await chats.sendMessage(chat.id, 'Merhaba!');
      expect(chats.current.length, before + 1);
      expect(chats.byId(chat.id)!.last.text, 'Merhaba!');
    });

    test('Bildirimden "Mesaj at": sohbet yoksa yenisi açılır', () async {
      final chats = MockChatRepository();
      final vm = NotificationsViewModel(MockNotificationRepository(), chats);
      addTearDown(vm.dispose);
      final n = AppNotification(
        id: 'n-test',
        type: NotificationType.dueSoon,
        createdAt: DateTime(2026, 12, 20),
        peerName: 'Yeni Kişi',
        peerInitials: 'YK',
        peerTone: AvatarTone.info,
        itemTitle: 'Matkap',
      );
      final id = await vm.openChatFor(n);
      expect(id, isNotNull);
      expect(chats.byId(id!)!.peerName, 'Yeni Kişi');
    });

    test('Engelle: kişi engellenenlere eklenir', () async {
      final repo = MockProfileRepository();
      final vm = PublicProfileViewModel(repo, 'Can D.');
      addTearDown(vm.dispose);
      await vm.block();
      expect(repo.blocked, contains('Can D.'));
    });

    test('Anlaşma detayı: sohbetin işlemi bulunur', () async {
      final vm = ProfileViewModel(MockProfileRepository());
      addTearDown(vm.dispose);
      expect(await vm.dealIdForChat(''), isNull);
      expect(await vm.dealIdForChat('olmayan-sohbet'), isNull);
    });

    testWidgets('5.15 "Mesajla pazarlık": sohbet yoksa yeni sohbet açılır', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      await tester.tap(find.byIcon(LucideIcons.user));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final needs = find.byKey(const Key('profile-menu-needs'));
      await tester.scrollUntilVisible(
        needs,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ProfilePage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(needs);
      await tester.pumpAndSettle();
      await tester.tap(needs);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mesajla pazarlık').first);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Bu özellik yakında geliyor.'), findsNothing);
      expect(find.text('Deniz K.'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
