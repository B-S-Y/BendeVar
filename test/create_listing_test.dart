import 'package:bende_var/app/di.dart';
import 'package:bende_var/core/utils/photo_picker.dart';
import 'package:bende_var/core/widgets/date_range_sheet.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/create_listing/view/create_listing_page.dart';
import 'package:bende_var/features/create_listing/viewmodel/create_listing_view_model.dart';
import 'package:bende_var/features/create_listing/viewmodel/my_listings_view_model.dart';
import 'package:bende_var/features/home/viewmodel/home_view_model.dart';
import 'package:bende_var/features/profile/view/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// Kamera/galeri yerine geçen sahte seçici.
class FakePicker implements PhotoPicker {
  FakePicker({this.result = '/tmp/foto.jpg', this.error = false});

  String? result;
  bool error;
  final List<PhotoSource> asked = [];

  @override
  Future<String?> pick(PhotoSource source) async {
    asked.add(source);
    if (error) throw Exception('izin yok');
    return result;
  }
}

CreateListingViewModel ilanVm(MockListingRepository repo) =>
    CreateListingViewModel(
      kind: ListingKind.ilan,
      repo: repo,
      ownerName: 'Elif Y.',
      ownerId: 'u-elif',
      schoolShort: 'YTÜ',
    );

void fillIlan(CreateListingViewModel vm) {
  vm
    ..setTitle('Fizik 1 soru bankası')
    ..addPhoto('/tmp/a.jpg')
    ..setCategory(ListingCategory.book)
    ..setCondition(ListingCondition.lightlyUsed)
    ..setRange(DateTime(2026, 11, 10), DateTime(2026, 11, 24));
}

void main() {
  setUpAll(initTestEnv);
  late FakePicker picker;
  setUp(() => PhotoPicker.current = picker = FakePicker());

  group('CreateListingViewModel (3.02 / 3.11)', () {
    test('boş ilan formu: 5 hata sayılır, önizlemeye geçmez', () {
      final vm = ilanVm(MockListingRepository());
      expect(vm.errorCount, 0, reason: 'gönderilmeden hata görünmez');
      expect(vm.goPreview(), isFalse);
      expect(vm.photoError, isTrue);
      expect(vm.titleError, isTrue);
      expect(vm.categoryError, isTrue);
      expect(vm.conditionError, isTrue);
      expect(vm.datesMissingError, isTrue);
      expect(vm.errorCount, 5);
      expect(vm.previewing, isFalse);
    });

    test('boş ihtiyaç formu: fotoğraf ve ürün durumu istenmez (3 hata)', () {
      final vm = CreateListingViewModel(
        kind: ListingKind.ihtiyac,
        repo: MockListingRepository(),
        ownerName: 'Ayşe K.',
        ownerId: 'u-ayse',
      );
      expect(vm.goPreview(), isFalse);
      expect(vm.errorCount, 3);
    });

    test('bitiş başlangıçtan önceyse tarih hatası (3.02a)', () {
      final vm = ilanVm(MockListingRepository());
      fillIlan(vm);
      vm
        ..setRange(DateTime(2026, 11, 10), DateTime(2026, 11, 8))
        ..goPreview();
      expect(vm.datesOrderError, isTrue);
      expect(vm.previewing, isFalse);
    });

    test('ücretli seçilip tutar yazılmazsa hata; yazılınca geçer', () {
      final vm = ilanVm(MockListingRepository());
      fillIlan(vm);
      vm
        ..setPaid(true)
        ..goPreview();
      expect(vm.priceError, isTrue);
      vm
        ..setPriceText('20')
        ..setPriceUnit(PriceUnit.daily);
      expect(vm.goPreview(), isTrue);
      expect(vm.previewing, isTrue);
      expect(vm.build().price, 20);
      expect(vm.build().priceUnit, PriceUnit.daily);
    });

    test('fotoğraf sınırı 5; kaldırınca azalır', () {
      final vm = ilanVm(MockListingRepository());
      for (var i = 0; i < 9; i++) {
        vm.addPhoto('/tmp/p.jpg');
      }
      expect(vm.photoCount, CreateListingViewModel.maxPhotos);
      vm.removePhotoAt(0);
      expect(vm.photoCount, CreateListingViewModel.maxPhotos - 1);
    });

    test('değişiklik yapılınca form "kirli" olur (çıkış onayı)', () {
      final vm = ilanVm(MockListingRepository());
      expect(vm.isDirty, isFalse);
      vm.setTitle('x');
      expect(vm.isDirty, isTrue);
    });

    test(
      'yayın: kayıt listenin en üstüne eklenir; önizlemeden forma dönülür',
      () async {
        final repo = MockListingRepository();
        final vm = ilanVm(repo);
        fillIlan(vm);
        expect(vm.goPreview(), isTrue);
        vm.backToForm();
        expect(vm.previewing, isFalse);
        final created = await vm.publish();
        expect(created, isNotNull);
        expect(repo.current.first.id, created!.id);
        expect(repo.current.first.title, 'Fizik 1 soru bankası');
        expect(repo.current.first.photoCount, 1);
      },
    );

    test(
      'ağ hatası: yayınlanamadı, tekrar denenince yayınlanır (3.06a)',
      () async {
        final repo = MockListingRepository(failPublish: 1);
        final vm = ilanVm(repo);
        fillIlan(vm);
        vm.goPreview();
        final before = repo.current.length;
        expect(await vm.publish(), isNull);
        expect(vm.publishFailed, isTrue);
        expect(repo.current.length, before);
        expect(await vm.publish(), isNotNull);
        expect(vm.publishFailed, isFalse);
        expect(repo.current.length, before + 1);
      },
    );

    test('düzenleme: alanlar dolu gelir, kaydedince yalnızca değişenler güncellenir', () async {
      final repo = MockListingRepository();
      final item = repo.byId('own1')!;
      final vm = CreateListingViewModel(
        kind: item.kind,
        repo: repo,
        ownerName: item.ownerName,
        ownerId: item.ownerId,
        editing: item,
      );
      expect(vm.title, 'Fizik 1 soru bankası');
      expect(vm.paid, isTrue);
      expect(vm.priceText, '20');
      vm.setTitle('Fizik 1 soru bankası (2. baskı)');
      final saved = await vm.saveEdit();
      expect(saved, isNotNull);
      final now = repo.byId('own1')!;
      expect(now.title, 'Fizik 1 soru bankası (2. baskı)');
      expect(now.price, 20);
      expect(now.ownerName, 'Elif Y.');
    });

    test('yayından kaldırınca kayıt listeden düşer', () async {
      final repo = MockListingRepository();
      await repo.unpublish('own1');
      expect(repo.byId('own1'), isNull);
    });
  });

  group('Kendi ilanlarım', () {
    test('Ana Sayfa kullanıcının kendi ilanını ve ihtiyacını göstermez', () {
      final repo = MockListingRepository();
      final home = HomeViewModel(repo);
      expect(home.visible.any((l) => l.id == 'own1'), isTrue);
      final before = home.countOf(ListingKind.ilan);
      home.setCurrentUser('Elif Y.');
      expect(home.visible.any((l) => l.ownerName == 'Elif Y.'), isFalse);
      expect(home.countOf(ListingKind.ilan), before - 1);
      home.setCurrentUser(null);
      expect(home.visible.any((l) => l.id == 'own1'), isTrue);
      home.dispose();
    });

    test(
      '"İlanlarım" yalnızca kendi kayıtlarını, en yeni önde listeler',
      () async {
        final repo = MockListingRepository();
        final vm = MyListingsViewModel(repo, 'Elif Y.');
        expect(vm.of(ListingKind.ilan).map((l) => l.id), ['own1']);
        expect(vm.of(ListingKind.ihtiyac), isEmpty);
        expect(vm.responseCount('own1'), 2);
        final creator = ilanVm(repo);
        fillIlan(creator);
        final created = await creator.publish();
        await Future<void>.delayed(Duration.zero);
        expect(vm.of(ListingKind.ilan).first.id, created!.id);
        vm.setKind(ListingKind.ihtiyac);
        expect(vm.visible, isEmpty);
        vm.dispose();
      },
    );
  });

  group('Tarih seç sheet (3.05)', () {
    Future<DateTimeRange?> openSheet(WidgetTester tester) async {
      useAndroidScreen(tester);
      DateTimeRange? result;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showDateRangeSheet(
                context,
                today: DateTime(2026, 11, 9),
              ),
              child: const Text('aç'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets(
      'iki dokunuş aralık seçer, kaydet döndürür; geçmiş gün seçilemez',
      (tester) async {
        DateTimeRange? result;
        useAndroidScreen(tester);
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) => TextButton(
                onPressed: () async => result = await showDateRangeSheet(
                  context,
                  today: DateTime(2026, 11, 9),
                ),
                child: const Text('aç'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('aç'));
        await tester.pumpAndSettle();
        expect(find.text('Tarih seç'), findsOneWidget);
        expect(find.text('Kasım 2026'), findsOneWidget);
        // Kaydet, hiçbir şey seçilmeden pasif.
        expect(
          tester
              .widget<ElevatedButton>(
                find
                    .descendant(
                      of: find.byKey(const Key('date-save')),
                      matching: find.byType(ElevatedButton),
                    )
                    .first,
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.byKey(const Key('day-5'))); // geçmiş: yok sayılır
        await tester.pump();
        await tester.tap(find.byKey(const Key('day-10')));
        await tester.tap(find.byKey(const Key('day-24')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('date-save')));
        await tester.pumpAndSettle();
        expect(
          result,
          DateTimeRange(
            start: DateTime(2026, 11, 10),
            end: DateTime(2026, 11, 24),
          ),
        );
      },
    );

    testWidgets('bitişten önceki gün seçilirse başlangıç olur; ay ileri/geri', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.tap(find.byKey(const Key('day-20')));
      await tester.tap(find.byKey(const Key('day-12')));
      await tester.pump();
      expect(find.text('12 Kas'), findsOneWidget);
      await tester.tap(find.byKey(const Key('date-next')));
      await tester.pump();
      expect(find.text('Aralık 2026'), findsOneWidget);
      await tester.tap(find.byKey(const Key('date-prev')));
      await tester.pump();
      expect(find.text('Kasım 2026'), findsOneWidget);
    });
  });

  group('Akışlar', () {
    Future<void> openForm(WidgetTester tester, {bool need = false}) async {
      await tester.tap(find.byKey(const Key('nav-logo')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(need ? 'İhtiyacım var' : 'Bende var'));
      await tester.pumpAndSettle();
      // Topluluk listesi (mock gecikmesi) yüklensin.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    Future<void> openMyListings(WidgetTester tester) async {
      await tester.tap(find.byIcon(LucideIcons.user));
      await tester.pumpAndSettle();
      // Profil verisi (mock gecikmesi) yüklensin.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final row = find.byKey(const Key('profile-menu-published'));
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ProfilePage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // Kenarı görünür olunca durur; satır alt menünün altında kalmasın.
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
    }

    final formScroll = find.descendant(
      of: find.byType(CreateListingPage),
      matching: find.byType(Scrollable),
    );

    Future<void> pickToday(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.byKey(const Key('date-from')),
        200,
        scrollable: formScroll.first,
      );
      await tester.drag(formScroll.first, const Offset(0, -150));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('date-from')));
      await tester.pumpAndSettle();
      final today = DateTime.now().day;
      await tester.tap(find.byKey(Key('day-$today')));
      await tester.tap(find.byKey(Key('day-$today')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('date-save')));
      await tester.pumpAndSettle();
    }

    Future<void> fillForm(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('photo-add')));
      await tester.pumpAndSettle();
      expect(find.text('Kamerayla çek'), findsOneWidget);
      expect(find.text('Galeriden seç'), findsOneWidget);
      await tester.tap(find.byKey(const Key('photo-camera')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('title-field')),
        'Fizik 1 soru bankası',
      );
      await tester.tap(find.text('Ders kitabı').last);
      await tester.tap(find.text('Az kullanılmış').last);
      await tester.pump();
      await pickToday(tester);
    }

    testWidgets(
      'tam akış: form → hata bandı → önizleme → yayın → Ana Sayfa en üstü',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        await openForm(tester);
        expect(find.text('Yeni ilan'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Paylaşım ve teslim'),
          300,
          scrollable: formScroll.first,
        );
        expect(find.text('Paylaşılacak topluluklar *'), findsOneWidget);
        await tester.drag(formScroll.first, const Offset(0, 2000));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('form-submit')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            '5 alanı kontrol etmen gerekiyor. Kırmızı işaretli alanları düzelt.',
          ),
          findsOneWidget,
        );
        expect(find.text('En az 1 fotoğraf ekle.'), findsOneWidget);
        expect(find.text('Eşyanın adını yaz.'), findsOneWidget);

        await fillForm(tester);
        expect(find.byKey(const Key('form-banner')), findsNothing);
        await tester.tap(find.byKey(const Key('form-submit')));
        await tester.pumpAndSettle();

        // 3.06 · Önizleme
        expect(find.text('Önizleme'), findsOneWidget);
        expect(find.byKey(const Key('preview-card')), findsOneWidget);
        expect(find.text('ANA SAYFADAKİ GÖRÜNÜM'), findsOneWidget);
        // "Düzenle" forma döner, başlık korunur.
        await tester.tap(find.byKey(const Key('preview-edit')));
        await tester.pumpAndSettle();
        expect(find.text('Yeni ilan'), findsOneWidget);
        await tester.tap(find.byKey(const Key('form-submit')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('preview-publish')));
        await tester.pumpAndSettle();
        expect(find.text('İlanın yayınlandı'), findsOneWidget);
        expect(find.text('Yayında'), findsOneWidget);

        await tester.tap(find.text('Ana sayfaya dön'));
        await tester.pumpAndSettle();
        // Kendi ilanım Ana Sayfa'da görünmez; "İlanlarım" listesinde en üsttedir.
        expect(find.text('Fizik 1 soru bankası'), findsNothing);
        await openMyListings(tester);
        expect(find.text('İlanlarım · 2'), findsOneWidget);
        expect(find.text('Fizik 1 soru bankası'), findsNWidgets(2));
      },
    );

    testWidgets('yayınlanamadı: hata bandı + Tekrar dene (3.06a)', (
      tester,
    ) async {
      await pumpApp(
        tester,
        deps: AppDependencies.mock(
          listings: MockListingRepository(failPublish: 1),
        ),
      );
      await signIn(tester);
      await openForm(tester);
      await fillForm(tester);
      await tester.tap(find.byKey(const Key('form-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('preview-publish')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('publish-error')), findsOneWidget);
      expect(
        find.text(
          'Yayınlanamadı. İnternet bağlantını kontrol edip tekrar dene.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tekrar dene'), findsOneWidget);
      await tester.tap(find.byKey(const Key('preview-publish')));
      await tester.pumpAndSettle();
      expect(find.text('İlanın yayınlandı'), findsOneWidget);
    });

    testWidgets(
      'ihtiyaç formu: aciliyet, bütçe, önizleme ve "Açık" etiketi (3.11–3.13)',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        await openForm(tester, need: true);
        expect(find.text('Yeni ihtiyaç'), findsOneWidget);
        expect(find.text('Aciliyet *'), findsOneWidget);
        expect(find.text('Fotoğraflar *'), findsNothing);
        await tester.enterText(
          find.byKey(const Key('title-field')),
          'Calculus ders kitabı',
        );
        await tester.tap(find.text('Ders kitabı').last);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('price-paid')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('price-field')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(find.byKey(const Key('price-field')), '30');
        await pickToday(tester);
        await tester.tap(find.byKey(const Key('form-submit')));
        await tester.pumpAndSettle();
        expect(find.textContaining('İHTİYAÇ'), findsWidgets);
        expect(find.textContaining('Bütçe: 30 ₺/gün'), findsOneWidget);
        expect(find.text('En fazla 30 ₺/gün'), findsOneWidget);
        await tester.tap(find.byKey(const Key('preview-publish')));
        await tester.pumpAndSettle();
        expect(find.text('İhtiyacın yayınlandı'), findsOneWidget);
        expect(find.text('Açık'), findsOneWidget);
      },
    );

    testWidgets('fotoğraf: kamera ve galeri seçilen yolu ekler, X kaldırır', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      await openForm(tester);
      await tester.tap(find.byKey(const Key('photo-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo-camera')));
      await tester.pumpAndSettle();
      expect(picker.asked, [PhotoSource.camera]);
      expect(find.byKey(const Key('photo-0')), findsOneWidget);

      picker.result = '/tmp/b.jpg';
      await tester.tap(find.byKey(const Key('photo-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo-gallery')));
      await tester.pumpAndSettle();
      expect(picker.asked.last, PhotoSource.gallery);
      expect(find.byKey(const Key('photo-1')), findsOneWidget);

      await tester.tap(find.byKey(const Key('photo-remove-0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('photo-1')), findsNothing);
      expect(find.byKey(const Key('photo-0')), findsOneWidget);
    });

    testWidgets('fotoğraf: vazgeçilirse eklenmez; hata olursa uyarı çıkar', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      await openForm(tester);
      picker.result = null; // kullanıcı seçmeden döndü
      await tester.tap(find.byKey(const Key('photo-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo-gallery')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('photo-0')), findsNothing);

      picker.error = true; // izin reddedildi
      await tester.tap(find.byKey(const Key('photo-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo-camera')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('photo-0')), findsNothing);
      expect(find.textContaining('Fotoğraf eklenemedi'), findsOneWidget);
    });

    testWidgets(
      'çıkış: değişiklik varsa onay sorulur (3.03), Vazgeç formda bırakır',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        await openForm(tester);
        // Hiçbir şey yazılmadıysa onaysız kapanır.
        await tester.tap(find.byKey(const Key('form-close')));
        await tester.pumpAndSettle();
        expect(find.text('Yeni ilan'), findsNothing);

        await openForm(tester);
        await tester.enterText(find.byKey(const Key('title-field')), 'x');
        await tester.tap(find.byKey(const Key('form-close')));
        await tester.pumpAndSettle();
        expect(
          find.text('Formu yarıda bırakmak istiyor musun?'),
          findsOneWidget,
        );
        await tester.tap(find.text('Vazgeç'));
        await tester.pumpAndSettle();
        expect(find.text('Yeni ilan'), findsOneWidget);
        await tester.tap(find.byKey(const Key('form-close')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Çık'));
        await tester.pumpAndSettle();
        expect(find.text('Yeni ilan'), findsNothing);
      },
    );

    testWidgets(
      'sahibin görünümü: yanıt verenler, düzenle + kaydedildi bandı, yayından kaldır (3.14)',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        // Ana Sayfa'da kendi ilanım yok; Profil'deki listeden açılır.
        expect(find.text('Fizik 1 soru bankası'), findsNothing);
        await openMyListings(tester);
        await tester.tap(find.byKey(const Key('own-own1')));
        await tester.pumpAndSettle();
        expect(find.text('İlanım'), findsOneWidget);
        expect(find.text('YAYINDA'), findsOneWidget);
        expect(find.text('İhtiyacım Var diyenler (2)'), findsOneWidget);
        expect(find.text('Mert Y.'), findsOneWidget);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(find.text('Beklemede'), findsNWidgets(2));
        expect(find.byKey(const Key('saved-banner')), findsNothing);

        // 3.14a · Düzenle
        await tester.tap(find.byKey(const Key('owner-edit')));
        await tester.pumpAndSettle();
        expect(find.text('Düzenle'), findsOneWidget);
        expect(find.text('Değişiklikleri kaydet'), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('title-field')),
          'Fizik 1 soru bankası (2. baskı)',
        );
        await tester.tap(find.byKey(const Key('form-submit')));
        await tester.pumpAndSettle();
        // 3.14c · Kaydedildi
        expect(find.text('Fizik 1 soru bankası (2. baskı)'), findsOneWidget);
        expect(
          find.text(
            'Değişiklikler kaydedildi. İhtiyacım Var diyen 2 kişiye bildirildi.',
          ),
          findsOneWidget,
        );

        // 3.14b · Yayından kaldır
        await tester.tap(find.byKey(const Key('unpublish')));
        await tester.pumpAndSettle();
        expect(find.text('Yayından kaldırılsın mı?'), findsOneWidget);
        await tester.tap(find.text('Vazgeç'));
        await tester.pumpAndSettle();
        expect(find.text('İlanım'), findsOneWidget);
        await tester.tap(find.byKey(const Key('unpublish')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Yayından kaldır').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Yayından kaldırıldı.'), findsOneWidget);
        expect(find.text('İlanım'), findsNothing);
        expect(find.text('Fizik 1 soru bankası (2. baskı)'), findsNothing);
      },
    );
  });
}
