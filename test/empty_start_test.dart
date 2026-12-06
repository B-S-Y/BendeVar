import 'package:bende_var/data/mock/mock_data.dart';
import 'package:bende_var/data/mock/mock_profile_repository.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'test_helpers.dart';

/// Uygulama varsayılan olarak örnek (sahte) veri OLMADAN açılır.
void main() {
  setUpAll(() async {
    await initTestEnv();
    MockSeed.enabled = false;
  });
  tearDownAll(() => MockSeed.enabled = true);

  group('Boş başlangıç: depolar', () {
    test('ilan, sohbet, bildirim ve ödünç listeleri boş', () async {
      expect(MockListingRepository().current, isEmpty);
      expect(MockChatRepository().current, isEmpty);
      expect(MockNotificationRepository().current, isEmpty);
      expect(await MockUserRepository().loans(LoanDirection.borrowed), isEmpty);
      expect(await MockUserRepository().loans(LoanDirection.lent), isEmpty);
    });

    test('profil: işlem, ihtiyaç, bekleyen, yorum ve puan boş', () async {
      final repo = MockProfileRepository();
      expect(await repo.deals(), isEmpty);
      expect(await repo.needs(), isEmpty);
      expect(await repo.pending(), isEmpty);
      expect(await repo.myReviews(), isEmpty);
      final s = await repo.mySummary();
      expect(s.count, 0);
      expect(s.average, 0);
      final p = await repo.publicProfile('Zeynep T.');
      expect(p.items, isEmpty);
      expect(p.needs, isEmpty);
      expect(p.reviews, isEmpty);
      expect(p.transactions, 0);
      expect((await repo.details(mockUser)).deliveryPoints, isEmpty);
    });

    test('engellenenler boş; giriş yapan hesabın örnek puanı sıfır', () async {
      expect(await MockSettingsRepository().blockedUsers('u-elif'), isEmpty);
      final user = await MockAuthRepository().signIn(
        'elif@std.yildiz.edu.tr',
        'sifre123',
      );
      expect(
        user.displayName,
        'Elif Yıldırım',
        reason: 'hesap kimliği korunur',
      );
      expect(user.rating, 0);
      expect(user.transactions, 0);
      expect(user.onTimeRate, 0);
      expect(user.bio, isEmpty);
    });

    test('örnek veri açılınca eskisi gibi dolu gelir', () {
      MockSeed.enabled = true;
      addTearDown(() => MockSeed.enabled = false);
      expect(MockListingRepository().current, isNotEmpty);
      expect(MockChatRepository().current, isNotEmpty);
      expect(MockNotificationRepository().current, isNotEmpty);
    });
  });

  group('Boş başlangıç: ekranlar', () {
    testWidgets('Ana Sayfa, Mesajlar, Bildirimler ve Yayınladıklarım boş', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      expect(find.text('İlanlar · 0'), findsOneWidget);
      expect(find.text('İhtiyaçlar · 0'), findsOneWidget);
      expect(find.text('Sonuç bulunamadı.'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.messageCircle));
      await tester.pumpAndSettle();
      expect(find.text('Henüz mesajın yok.'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.bell));
      await tester.pumpAndSettle();
      expect(find.text('Yeni bildirimin yok.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
