import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/data/repositories/repositories.dart';
import 'package:bende_var/features/auth/viewmodel/auth_view_model.dart';
import 'package:bende_var/features/create_listing/viewmodel/create_listing_view_model.dart';
import 'package:bende_var/features/home/viewmodel/home_view_model.dart';
import 'package:bende_var/features/messages/viewmodel/messages_view_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthViewModel giriş hataları', () {
    AuthViewModel make(String email, String pw) =>
        AuthViewModel(
            MockAuthRepository(),
            communities: MockCommunityRepository(),
          )
          ..setEmail(email)
          ..setPassword(pw);

    test('1.03b: kısa/yanlış şifre wrongPassword verir, girdi değişince temizlenir', () async {
      final vm = make('elif@std.yildiz.edu.tr', 'x');
      expect(await vm.signIn(), isFalse);
      expect(vm.failure, AuthFailure.wrongPassword);
      vm.setPassword('sifre123');
      expect(vm.failure, isNull);
      expect(await vm.signIn(), isTrue);
    });

    test('1.03c: 3 yanlıştan sonra tooManyAttempts', () async {
      final vm = make('elif@std.yildiz.edu.tr', 'x');
      for (var i = 0; i < 3; i++) {
        await vm.signIn();
      }
      await vm.signIn();
      expect(vm.failure, AuthFailure.tooManyAttempts);
    });

    test('kayıtsız e-posta accountNotFound verir', () async {
      final vm = make('yok@std.yildiz.edu.tr', 'sifre123');
      expect(await vm.signIn(), isFalse);
      expect(vm.failure, AuthFailure.accountNotFound);
    });

    test('farklı okul hesabı Marmara topluluğuna girer', () async {
      final vm = make('test@std.marmara.edu.tr', 'sifre123');
      expect(await vm.signIn(), isTrue);
      expect(vm.user?.community.name, 'Marmara Üniversitesi');
    });

    test('ekip hesapları: Yıldız topluluğu, doğru kısa ad', () async {
      for (final (email, short) in [
        ('eda@std.yildiz.edu.tr', 'Eda H.'),
        ('emine@yildiz.edu.tr', 'Emine B.'),
        ('elif@std.yildiz.edu.tr', 'Elif Y.'),
        ('sena@std.yildiz.edu.tr', 'Sena G.'),
      ]) {
        final vm = make(email, 'sifre123');
        expect(await vm.signIn(), isTrue, reason: email);
        expect(vm.user?.shortName, short);
        expect(vm.user?.community.name, 'Yıldız Teknik Üniversitesi');
      }
    });

    test(
      '1.03c: kilit 30 sn sürer, sonra kalkar ve sayaç sıfırlanır',
      () async {
        var now = DateTime(2026, 1, 1, 12);
        final vm =
            AuthViewModel(
                MockAuthRepository(now: () => now),
                communities: MockCommunityRepository(),
              )
              ..setEmail('elif@std.yildiz.edu.tr')
              ..setPassword('yanlis');
        for (var i = 0; i < 3; i++) {
          await vm.signIn();
        }
        expect(vm.failure, AuthFailure.wrongPassword);
        await vm.signIn();
        expect(vm.failure, AuthFailure.tooManyAttempts);

        // Süre dolmadan doğru şifre de kabul edilmez.
        now = now.add(
          MockAuthRepository.lockDuration - const Duration(seconds: 1),
        );
        vm.setPassword('sifre123');
        expect(await vm.signIn(), isFalse);
        expect(vm.failure, AuthFailure.tooManyAttempts);

        // Süre dolunca kilit kalkar; sayaç sıfırlandığı için yanlış şifre yine
        // wrongPassword verir (hemen kilitlenmez).
        now = now.add(const Duration(seconds: 2));
        vm.setPassword('yanlis');
        expect(await vm.signIn(), isFalse);
        expect(vm.failure, AuthFailure.wrongPassword);
        vm.setPassword('sifre123');
        expect(await vm.signIn(), isTrue);
      },
    );

    test('1.04: doğrulanmamış hesap notVerified verir', () async {
      final vm = make('sudem@yildiz.edu.tr', 'sifre123');
      expect(await vm.signIn(), isFalse);
      expect(vm.failure, AuthFailure.notVerified);
      expect(vm.isSignedIn, isFalse);
    });
  });

  group('AuthViewModel', () {
    test('iki alan dolmadan gönderilemez', () {
      final vm = AuthViewModel(
        MockAuthRepository(),
        communities: MockCommunityRepository(),
      );
      expect(vm.canSubmit, isFalse);
      vm.setEmail('ad@okul.edu.tr');
      expect(vm.canSubmit, isFalse);
      vm.setPassword('123');
      expect(vm.canSubmit, isTrue);
    });

    test('.edu.tr olmayan e-posta ile giriş başarısız', () async {
      final vm =
          AuthViewModel(
              MockAuthRepository(),
              communities: MockCommunityRepository(),
            )
            ..setEmail('ad@gmail.com')
            ..setPassword('123');
      expect(await vm.signIn(), isFalse);
      expect(vm.isSignedIn, isFalse);
      expect(vm.emailError, isNotNull);
    });

    test('geçerli bilgilerle giriş ve çıkış', () async {
      final vm =
          AuthViewModel(
              MockAuthRepository(),
              communities: MockCommunityRepository(),
            )
            ..setEmail('eda@std.yildiz.edu.tr')
            ..setPassword('sifre123');
      expect(await vm.signIn(), isTrue);
      expect(vm.isSignedIn, isTrue);
      await vm.signOut();
      expect(vm.isSignedIn, isFalse);
    });
  });

  group('HomeViewModel', () {
    late HomeViewModel vm;
    setUp(() => vm = HomeViewModel(MockListingRepository()));
    tearDown(() => vm.dispose());

    test('varsayılan olarak ilanlar, en yeni önde', () {
      expect(vm.kind, ListingKind.ilan);
      final list = vm.visible;
      expect(list, isNotEmpty);
      expect(list.every((l) => l.kind == ListingKind.ilan), isTrue);
      for (var i = 1; i < list.length; i++) {
        expect(list[i - 1].postedAt.isAfter(list[i].postedAt), isTrue);
      }
    });

    test('ihtiyaçlara geçince yalnız ihtiyaçlar gelir', () {
      vm.setKind(ListingKind.ihtiyac);
      expect(vm.visible.every((l) => l.kind == ListingKind.ihtiyac), isTrue);
    });

    test('filtre: kategori ve ürün durumu; temizleyince kalkar', () {
      vm.setFilters(category: ListingCategory.sports);
      expect(
        vm.visible.every((l) => l.category == ListingCategory.sports),
        isTrue,
      );
      expect(vm.activeFilterCount, 1);
      vm.setFilters(
        category: ListingCategory.sports,
        condition: ListingCondition.used,
      );
      expect(
        vm.visible.every((l) => l.condition == ListingCondition.used),
        isTrue,
      );
      expect(vm.activeFilterCount, 2);
      vm.clearFilters();
      expect(vm.category, isNull);
      expect(vm.condition, isNull);
      vm.setQuery('casio');
      expect(vm.visible.single.title, contains('Casio'));
    });

    test('ürün durumu filtresi ihtiyaçlara uygulanmaz', () {
      vm.setKind(ListingKind.ihtiyac);
      final before = vm.visible.length;
      vm.setFilters(condition: ListingCondition.brandNew);
      expect(vm.visible.length, before);
    });

    test('önizleme sayısı uygulanacak sonuç sayısıyla aynı', () {
      final n = vm.previewCount(ListingCategory.electronics, null);
      vm.setFilters(category: ListingCategory.electronics);
      expect(vm.visible.length, n);
    });

    test('sıralama: ücretsizler önce, en çok favorilenen', () {
      vm.setSort(ListingSort.freeFirst);
      final free = vm.visible;
      final firstPaid = free.indexWhere((l) => !l.isFree);
      expect(firstPaid, greaterThan(0));
      expect(free.skip(firstPaid).every((l) => !l.isFree), isTrue);

      vm.setSort(ListingSort.mostFavorited);
      final fav = vm.visible;
      for (var i = 1; i < fav.length; i++) {
        expect(
          fav[i - 1].favoriteCount >= fav[i].favoriteCount,
          isTrue,
        );
      }
    });

    test('sıralama: tarihi yaklaşanlarda acil ihtiyaç önde', () {
      vm
        ..setKind(ListingKind.ihtiyac)
        ..setSort(ListingSort.dateSoon);
      expect(vm.visible.first.urgency, Urgency.urgent);
    });

    test('favoriler: en son eklenen en üstte, sekmeye göre ayrılır', () async {
      // Örnek veride satılmış "Bisiklet kaskı" (l8) bir hafta önce favorilendi.
      expect(vm.favorites(ListingKind.ilan).map((l) => l.id), ['l8']);
      await vm.toggleFavorite('l1');
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await vm.toggleFavorite('l2');
      await vm.toggleFavorite('n1');
      await Future<void>.delayed(Duration.zero);
      expect(vm.favorites(ListingKind.ilan).map((l) => l.id), [
        'l2',
        'l1',
        'l8',
      ]);
      expect(vm.favorites(ListingKind.ihtiyac).map((l) => l.id), ['n1']);
      expect(vm.favoriteCountOf(ListingKind.ilan), 3);
    });

    test('favoriden çıkarma ve "Geri al" eski sırayı korur', () async {
      await vm.toggleFavorite('l1');
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await vm.toggleFavorite('l2');
      await Future<void>.delayed(Duration.zero);
      final at = await vm.removeFavorite('l1');
      await Future<void>.delayed(Duration.zero);
      expect(vm.favorites(ListingKind.ilan).map((l) => l.id), ['l2', 'l8']);
      // Ana sayfadan silinmez, yalnız favoriden çıkar.
      expect(vm.visible.any((l) => l.id == 'l1'), isTrue);
      await vm.undoRemoveFavorite('l1', at);
      await Future<void>.delayed(Duration.zero);
      expect(vm.favorites(ListingKind.ilan).map((l) => l.id), [
        'l2',
        'l1',
        'l8',
      ]);
    });

    test('satılan ilan Ana Sayfa\'da yok, favorilerde var', () {
      expect(vm.visible.any((l) => l.id == 'l8'), isFalse);
      expect(vm.favorites(ListingKind.ilan).single.isSold, isTrue);
      expect(vm.activeCountIn('YTÜ'), vm.countOf(ListingKind.ilan) +
          vm.countOf(ListingKind.ihtiyac));
    });

    test('topluluk seçimi iki ekranda ortak; başka toplulukta ilan yok', () {
      vm.selectCommunity(id: 'kamp', name: 'Kamp Kulübü');
      expect(vm.communityName, 'Kamp Kulübü');
      expect(vm.visible, isEmpty);
      expect(vm.favorites(ListingKind.ilan), isEmpty);
      vm.selectCommunity();
      expect(vm.communityName, isNull);
      expect(vm.visible, isNotEmpty);
    });
  });

  group('CreateListingViewModel', () {
    test('boş form yayınlanmaz, hata gösterilir', () async {
      final repo = MockListingRepository();
      final vm = CreateListingViewModel(
        kind: ListingKind.ilan,
        repo: repo,
        ownerName: 'Elif Y.',
      );
      expect(await vm.publish(), isNull);
      expect(vm.titleError, isNotNull);
      expect(vm.categoryError, isTrue);
      expect(vm.conditionError, isTrue);
      expect(vm.datesError, isTrue);
    });

    test('geçerli ilan yayınlanır ve listenin en üstüne eklenir', () async {
      final repo = MockListingRepository();
      final vm =
          CreateListingViewModel(
              kind: ListingKind.ilan,
              repo: repo,
              ownerName: 'Elif Y.',
            )
            ..setTitle('Fizik 1 soru bankası')
            ..setCategory(ListingCategory.book)
            ..setCondition(ListingCondition.lightlyUsed)
            ..setFrom(DateTime(2026, 11, 10))
            ..setTo(DateTime(2026, 11, 24));
      final listing = await vm.publish();
      expect(listing, isNotNull);
      expect(repo.current.first.id, listing!.id);
      expect(repo.current.first.title, 'Fizik 1 soru bankası');
    });

    test('ihtiyaçta ücretli seçilip tutar girilmezse yayınlanmaz', () async {
      final vm =
          CreateListingViewModel(
              kind: ListingKind.ihtiyac,
              repo: MockListingRepository(),
              ownerName: 'Elif Y.',
            )
            ..setTitle('Calculus')
            ..setCategory(ListingCategory.book)
            ..setFrom(DateTime(2026, 12, 1))
            ..setTo(DateTime(2026, 12, 14))
            ..setPaid(true);
      expect(await vm.publish(), isNull);
      expect(vm.priceError, isTrue);
      vm.setPriceText('30');
      expect(await vm.publish(), isNotNull);
    });

    test('bitiş tarihi başlangıçtan önce olamaz', () {
      final vm =
          CreateListingViewModel(
              kind: ListingKind.ihtiyac,
              repo: MockListingRepository(),
              ownerName: 'x',
            )
            ..setFrom(DateTime(2026, 12, 10))
            ..setTo(DateTime(2026, 12, 1));
      expect(vm.isValid, isFalse);
    });
  });

  group('Mesajlar', () {
    test('gönderilen mesaj sohbete eklenir, boş mesaj gönderilmez', () async {
      final repo = MockChatRepository();
      final vm = ChatViewModel(repo, 'c3');
      final before = vm.chat!.messages.length;
      expect(await vm.send('   '), isFalse);
      expect(await vm.send('Teşekkürler'), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(vm.chat!.messages.length, before + 1);
      expect(vm.chat!.last.text, 'Teşekkürler');
      expect(vm.chat!.last.fromMe, isTrue);
      vm.dispose();
    });

    test('okunmamış filtresi ve sohbet açılınca okundu', () async {
      final repo = MockChatRepository();
      final list = MessagesViewModel(repo);
      expect(list.unreadCount, 2);
      list.setFilter(MessageFilter.unread);
      expect(list.visible.length, 2);
      final chat = ChatViewModel(repo, 'c1');
      await Future<void>.delayed(Duration.zero);
      expect(list.unreadCount, 1);
      chat.dispose();
      list.dispose();
    });

    test('bildirimler: tümünü okundu yap rozeti sıfırlar', () async {
      final vm = NotificationsViewModel(MockNotificationRepository());
      expect(vm.unreadCount, 3);
      await vm.markAllRead();
      await Future<void>.delayed(Duration.zero);
      expect(vm.unreadCount, 0);
      vm.dispose();
    });
  });
}
