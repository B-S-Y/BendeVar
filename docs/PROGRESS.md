# İlerleme

Kurallar: `CLAUDE.md`. Sapmalar: `docs/DEVIATIONS.md`. Ek token'lar: `docs/DESIGN_TOKENS_EK.md`.

## Devir notu (Eda · 1.xx modülü) — yeni oturum önce bunu okusun

**Durum**
- Branch `eda/giris-kayit-ayarlar`; PR #1 açık: https://github.com/B-S-Y/BendeVar/pull/1 (main'e).
- 11 konu bazlı commit. 232 test geçiyor, `flutter analyze` temiz.
- Merge ekibin onayını bekliyor, merge edilmedi.

**Bitenler (1.xx modülünün tamamı)**
- Karşılama (açılış animasyonu), giriş (kurum e-postası, hata kutuları, 30 sn kilit).
- Kayıt 3 adım + okul kartı + zarf amblemi + kayıt tamamlandı ekranı; şifre sıfırlama.
- Ayarlar, Engellenenler (ilk seviyede), Yardım ve destek, tema/dil.
- Topluluklar: arama (Türkçe duyarlı), 6 haneli davet kodu + önizleme, oluşturma, kurucu işlemleri, ayrılma.
- Beni hatırla + kısa açılış; kısaltılmış metinler; hata yalnızca gönderimde.
- Kullanıcıya göre state (topluluk üyelikleri, engellenenler, bildirim tercihleri hesaplar arası sızmaz).

**Bekleyenler**
1. ~~Okul listesi JSON~~ yapıldı (dal `eda/okul-listesi`, bkz. aşağıdaki son satır).
2. ~~Onboarding (tanıtım ekranı)~~ Emine yaptı (dal `emine/onboarding`, DEVIATIONS.md · "Emine · tanıtım").
3. ~~`Firebase*Repository`'ler~~ yazıldı; bayraklar ve `firestore.rules` PR'ı (`ortak/firebase-ac`) açık, telefonda deneme bekliyor.
4. PR'ın merge'ü ve ekip entegrasyonu.
5. README'de kendi kısmı.

**Başkasının modülünde bilinenler (dokunma)**
- `ProfileViewModel` çıkışta sıfırlanmıyor (`lib/features/profile/viewmodel/profile_view_models.dart`, Sudem).
- home / profile / notifications / chat'te sabit alpha ve süre değerleri.
- `material_ui` paketi CLAUDE.md'deki izinli paket listesinde yok (ekip kararı gerekli).

**Not**
- Eski 60 commit'lik geçmiş yalnızca yerel `yedek/giris-kayit-ayarlar-oncesi` branch'inde (push edilmedi).

**Çalışma kuralları (Eda)**
- Sade Türkçe ister; belirsiz işte önce sorar.
- Push ve merge'ü kendisi yapar; asistan push etmez.
- Her iş ayrı commit, test + `flutter analyze` geçmeli; sapmalar `docs/DEVIATIONS.md`'ye.

## Devir notu (Emine · 2.xx modülü)
- Dal `emine/ana-sayfa-favoriler`. Figma'daki güncel 2.01 Ana Sayfa ve 2.19 Favorilerim tasarımına göre: kategori çipleri kaldırıldı; Filtrele (kategori + ürün durumu), Sırala (4 seçenek), Topluluk seç sayfaları; ayrı Favorilerim sayfası (`lib/features/home/view/favorites_page.dart`, en son eklenen üstte, Geri al).
- Ayrıntı ve sapmalar: `docs/DEVIATIONS.md` → "Emine · 2.xx".
- **Bekleyen:** yerelde `flutter analyze` + `flutter test` (bu dal Flutter'sız ortamda yazıldı); sesli arama paketi (ekip kararı); 2.14 detayın güncel Figma'ya uyarlanması.
- Firebase (dal `emine/firebase-ana-sayfa`): Ana Sayfa/Favoriler Sena'nın `FirebaseListingRepository`'siyle çalışır; kendi kaydım `ownerId` ile, Topluluk seç `communityIds` ile. Şema/kurallar `docs/FIRESTORE_KISI2.md`, ayrıntı DEVIATIONS.md → "Emine · Ana Sayfa ve Favoriler Firebase'e geçişi".
- Düzen değişiklikleri (2026-12-19): sıralama Filtrele panelinde, kartlar küçük, açılır arama (büyüteç → satır boyu alan) ve filtre ikonu topluluk seçicinin yanında, "Yukarı çık" düğmesi. Ayrıntı DEVIATIONS.md → "Emine · Ana Sayfa ve Favorilerim düzen değişiklikleri".

## Devir notu (Sudem · 5.xx Firebase)
- Dal `sudem/firebase-profil`: `FirebaseProfileRepository` (işlemler, kod, değerlendirme, şikâyet, profil bilgileri, ihtiyaçlarım), ortak kabul sınıfı `DealWriter` (Elif'in sohbet kabulü de bunu çağırır), `di.dart`'ta `kUseFirebaseProfile`. Şema `docs/FIRESTORE_KISI5.md`, sapmalar DEVIATIONS.md → "Sudem · Profil Firebase'e geçişi", kurallar `firestore.rules`.
- **Bekleyen:** iki hesapla telefonda deneme (kabul → Ödünçlerim → QR teslim/iade → değerlendirme); kuralların konsolda yayınlanması; emülatör kural testi; `/people/:name` rotasının uid'ye geçmesi.

## Faz 1: Kaynak kontrolü — [x]
Tüm dosyalar vardı (zip'ler açıldı). Ek ölçüler ve eksik koyu roller belgelendi.

## Faz 2: İskelet — [x]
flutter create (minSdk 23), Inter TTF, logo, açık+koyu tema token'ları, Theme/Locale controller, ARB (TR/EN), ortak widget'lar, modeller, repository + mock, DI, go_router. `flutter analyze` temiz.

## Faz 3: Ekranlar — [x]
- [x] 1.01 Karşılama, 1.02 Giriş (sahte giriş, .edu.tr doğrulaması)
- [x] 2.01 Ana Sayfa (arama, segment, kategori çipi, sıralama, favori), 2.14 Detay
- [x] 3.01 panel, 3.02 ilan formu, 3.11 ihtiyaç formu, 3.07 yayınlandı (doğrulama; yeni kayıt en üstte)
- [x] 4.01 Mesajlar, 4.05 Sohbet (mesaj gönderme), 4.07 Bildirimler
- [x] 5.01 Profil, 5.07 Ödünçlerim, tema/dil sheet, 1.15b çıkış onayı

## Faz 4: Doğrulama ve teslim — [x]
33 test geçiyor (validator, ViewModel, alt menü, 4 tema×dil kombinasyonu, tam akış), `flutter analyze` temiz, sabit değer grep'i temiz, debug APK derlendi: `build/app/outputs/flutter-apk/app-debug.apk`, README yazıldı.

## Sıradaki adım
- Gerçek cihazda/emülatörde görsel karşılaştırma (PNG ile) ve ince ayar.
- Koyu tema "geçici" renklerini belge güncellenince `app_colors.dart`'ta düzelt.
- Kapsam dışı ekranlar: kayıt, filtre paneli, QR, ayarlar; sonra Firebase (README).

## Eda · 1.xx modülü (dal: eda/giris-kayit-ayarlar)
- [x] Görev 1 (yeniden yapıldı, ANIMASYON_1.01.md'ye göre): tek `AuthStage` sahnesi; tek açılış controller'ı + Interval'ler (3,52 sn), 130 yıldız ve leke ayrı sürekli controller, halka/parçacık patlaması, panel 330→700 ve form öğelerinin sıralı gelişi, geri dönüşte ters oynatma. "Animasyonları azalt" açıkken son kare. 1.09 zarf animasyonu Görev 3'te. Dosyalar: `features/auth/view/auth_{stage,motion,backdrop,burst,stars}.dart`, `login_form.dart`.
- [x] `EnvelopeAnimation` (1.09 zarfı, `lib/core/widgets/envelope_animation.dart`): bir kez oynar, açık zarf + tikte durur, azalt açıksa son kare. Ekrana Görev 3'te konacak.
- [x] Görev 2: ortak `InstitutionEmailField`/`InstitutionEmailController` (`core/widgets/institution_email_field.dart`, giriş ve kayıtta ortak), giriş hataları 1.03a/b/c ve 1.04 (`AuthFailure`, `AuthException`, `AuthNotice`), `Validators.schoolId`, `AuthRepository.sendVerification`. 50 test geçiyor.
- [x] Görev 2 düzeltme: mock giriş yalnızca kayıtlı hesaplarla (6 hesap, şifre `sifre123`, Sudem doğrulanmamış), `accountNotFound` hatası, e-posta alanında Türkçe karakter → ASCII + küçük harf. 54 test geçiyor.
- [x] Görev 3: Kayıt. 1.08/1.08a karşılama panelinde (giriş ↔ kayıt geçişi aynı panelde), 1.09 (zarf animasyonlu, geri sayım, resume kontrolü), 1.10 Adın ne?, 1.10a/b yasal sayfalar (`/legal/terms`, `/legal/privacy`; Ayarlar'da 1.19a/b için de kullanılacak), 1.12 süresi doldu. `AuthRepository` (signUp, checkVerification, completeSignUp), `CommunityRepository` (mock, DI'da), `AuthViewModel` genişledi. Kayıtta ortak `InstitutionEmailField`. 65 test geçiyor.
- [x] Görev 4: Şifre sıfırlama 1.05 (`/forgot`), 1.06 (`/forgot/sent`, zarf animasyonlu), 1.07 (`/forgot/new`). `AuthRepository.requestPasswordReset/checkPasswordReset/confirmPasswordReset`, `AuthViewModel` genişledi. 73 test geçiyor.
- [x] Düzeltme: 1.03c kutusundan "Şifremi sıfırla" kaldırıldı, kilit 30 sn (`MockAuthRepository.lockDuration`), 1.07'de iki şifre alanının bağımsız göz ikonları. 74 test geçiyor.
- [x] Görev 5: Ayarlar. 1.15 (`/settings`), 1.15b çıkış onayı (mevcut sheet), 1.18 (`/settings/notifications`), 1.19 (`/settings/privacy`), 1.19a/b (`/settings/terms`, `/settings/privacy-policy`), 1.20 (`/settings/blocked`), 1.21 onay sheet'i. `SettingsRepository` (mock, DI'da), `SettingsViewModel` (app seviyesinde). Profil'deki dişli ikonu henüz `/settings`'e bağlı değil (başkasının dosyası). 79 test geçiyor.

- Profil dişli ikonu artık /settings (1.15) rotasına gidiyor (profile_page.dart tek satır). Topluluklarım satırı Görev 6'ya kadar ComingSoon.

- Görev 6 (Topluluklar 1.16–1.17) bitti: `CommunityRepository` genişletildi (arama, katıl, kod, oluştur, ayrıl, sil; mock bellekte), `CommunityViewModel`, `community_pages.dart` (1.16/1.16g/1.16b-c/1.16d/1.16e/1.16f/1.17), rotalar `/communities`, `/communities/create`. Testler: `test/community_test.dart`.
- Düzeltme turu A: giriş kutusu en üste kayar (A4), e-posta ASCII ipucu (A5); A1-A3 önceden yapılmıştı. Testler: test/polish_test.dart.
- Düzeltme turu B: kod değişikliği gerekmedi (B1, B2 önceden yapılmıştı); notlar DEVIATIONS.md'de.
- Düzeltme turu C: arama girişte sıfırlanır, davet kodu yalnızca gizli topluluklarda; testler community_test.dart.
- Düzeltme turu D: hareket token'ları (app_motion.dart), ortak sayfa geçişi, düğme basılma, alan titremesi, liste girişi, yumuşak tema geçişi. D4 için ayrı 'kayıt tamamlandı' ekranı yok (zarf+tik 1.06/1.09'da var). Testler: test/motion_test.dart.
- D6 geri alındı (tema geçişi eski hâlinde); D1/D2/D3/D5 duruyor.
- Kayıt tamamlandı ekranı (/signup/done): SuccessCheck + SignupDonePage, 1.10 sonrası; test/signup_done_test.dart.
- Çıkış onayı sadeleştirildi (başlık + tek satır).
- Beni hatırla: AppCheckbox, signIn(remember), restoreSession (main.dart); testler test/remember_test.dart.
- Giriş → Ana Sayfa solma/büyüme geçişi (router.dart _authEntryPage/_shellPage); test/login_transition_test.dart.
- Kısa açılış kapısı (/splash, SplashPage): Beni hatırla açılışında logo animasyonu + solma ile Ana Sayfa; testler test/splash_test.dart.
- Kontrol turu commit 1: kullanıcıya göre topluluk üyeliği, restore try/finally, DI zorunlu, redirect, çıkışta VM sıfırlama, CurvedAnimation dispose; test/fixes_test.dart.
- Kontrol turu commit 2: yükleniyor/hata/Tekrar dene, alt güvenli alan; test/error_states_test.dart.
- Kontrol turu commit 3: emailHint silindi, adım etiketi ARB'de, sihirli sayılar token'da (DESIGN_TOKENS_EK.md), koyu tema tablosu tamamlandı, nameFromEmail testi, IDE/derleme dosyaları git takibinden çıktı.
- Okul kimliği testleri (boun, std.bogazici, ogr.msgsu, rakamlı, .edu.tr sınırı) ve okula özel doğrudan katılma denetimi.
- Revize 4: kullanıcı kimliği tam e-posta (topluluk sızıntısı kök nedeni); test/community_leak_test.dart.
- Revize 7: TextSearch (Türkçe duyarlı arama); test/text_search_test.dart.
- Revize 6: okul topluluğu satırı etiketsiz, koyu çerçeveli.
- Revize 8: 6 haneli rakam davet kodu, sayısal alan, pasif Devam, önizleme + Katıl/Vazgeç.
- Revize 3: okul kartı debounce (500 ms, >=3 harf), bilinen okul listesi, kişisel e-posta engeli; test/school_card_test.dart.
- Revize 1: kısa açılışta halkalar (BurstPainter, parçacıksız).
- Revize 2: zarf tasarım C (daire + halka, envelopeDisc/Body/Ring tokenları).
- Revize 5: şifre sıfırlama ekranları sadeleştirildi.
- Revize 10: Yardım ve destek sayfası. Revize 9: tek başına/uygulama içi ekran görüntüsüyle artık bulunamadı, kod değişmedi.
- Revize 11: klavye açıkken panel tabanı kalktı (küçük ekranda başlık dışarı itilmez); otomatik odak yok; test/login_keyboard_test.dart.
- Revize2 1: Ayarlar başlığı tek satır + 1,2× sınır; test/settings_title_test.dart.
- Revize2 2: davet kodu sheet'i sadeleşti.
- Revize2 3: Engellenenler Ayarlar ilk seviyesinde.
- Revize2 6: okul kartı bilinen kısa kimlikler (ku, iuc), en az 2 harf kaydı.
- Revize2 5: kısa açılış 2,4 sn, karşılama logo akışı, ilk kareden sonra; azaltılmışta 600 ms statik.
- Revize2 4: zarf amblemi tasarım B (çizgili zarf, iki ince halka).
- Revize2 7: Ayarlar görsel denetimi (settings_audit_test), Engellenenler satırı büyük yazıda düzeltildi.
- Zarf amblemi sadeleşti: kapalı çizgili zarf + iki halka, mektup/rozet yok.
- Giriş/kayıt metinleri kısaltıldı (DEVIATIONS tablosu); test/short_copy_test.dart.
- Zarf çizgileri sabit 3 / 1,5 dp.
- Zarf halkaları nefes alır (ayrı sürekli controller).
- Kurum dışı e-posta metni edu.tr biçiminde.
- Kayıt/Yeni şifre hataları yalnızca gönderimde; test/submit_errors_test.dart.
- Karşılama alt satırı kaldırıldı, boşluk token'la dengelendi; test/welcome_layout_test.dart.
- communityMembers ICU çoğulu (EN 1 member).
- Ayarlar (engellenenler, bildirim) kullanıcıya göre ayrı.
- Topluluk araması yükleme bitene kadar pasif.
- schoolLookupDelay AppMotion token'ında.
- Büyük yazı denetimleri 2,0× ile (taşma yok).
- Okul listesi: `assets/data/tr_universities.json` (205 okul, alias'lı) `SchoolDirectory` ile okunur; kayıtta okul adı TR/EN; `mockKnownSchools` kalktı; Yıldız topluluk kimliği `yildiz`. Testler: test/school_directory_test.dart. Dal: eda/okul-listesi.
- Okul listesi 2. tur: 205 okul; odtu/ytu/munzur/adanabtu alias, Munzur ve Girne adları, 8 resmî ad düzeltmesi; test eklendi.
- Topluluk ekranları çerçeveye uyarlandı (dal `eda/topluluk-ekranlari`): 1.16d oluşturma formu (simge seçici sonradan kaldırıldı), ad kontrolü, "Kim görebilir?" kartları; 1.16e kurucu sheet'i (davet kodu + Kopyala/Paylaş, görünürlük seçici, Kapat, Sil); 1.16 satırlarında kısaltma kutusu ve 24 saatlik "Yeni" rozeti (`joinedAt`, enjekte `now`); 1.18 düz anahtar satırları + "Ne zaman hatırlatalım?" (duyuru anahtarı kalktı). Sapmalar DEVIATIONS.md'de. Testler: test/community_screens_test.dart.
- Topluluk ekranları telefon denemesi düzeltmeleri: kurucu sheet'inde görünürlük taslağı + Kaydet (kod Kaydet'te üretilir/silinir), sheet geçişleri AnimatedSize/AnimatedSwitcher (`AppMotion.sheetContent`), oluşturulan topluluk "Yeni" rozeti alır, tek kart iskeleti, mavi çerçeve yalnızca oluşturma/davet koduyla katılma sonrası (`highlightedId`). Testler: test/community_screens_test.dart.
- Segment kontrolü yeniden çizildi: ortak `AppSegmentedControl` (tek kap, eşit 48 dp segmentler, tek satır yazı, kayan seçili dolgu); kurucu sheet'inde kullanılıyor. Testler: test/segmented_control_test.dart.
- Topluluk simgeleri tamamen kaldırıldı: simge seçici, `iconKey`, `community_icons.dart`, `community_icon_tile.dart` ve ilgili ARB metni silindi; her topluluk `CommunityShortBox` ile (okul: shortName, diğerleri: initials) gösterilir.
- Firebase geçişi 1.xx (dal `eda/firebase-hesap`): `lib/data/firebase/` altında `FirebaseAuthRepository`, `FirebaseCommunityRepository`, `FirebaseSettingsRepository`, saf dönüşümler `firebase_mappers.dart`, okul topluluğu transaction'ı `firebase_school.dart`. `lib/app/di.dart`'ta `kUseFirebaseAccount` (varsayılan false). 1.06 Firebase modunda bilgilendirmeye döndü, 1.07 o modda kullanılmaz. Test: test/firebase_mappers_test.dart. 6 Aralık 2026'da Samsung telefonda gerçek Firebase projesiyle denendi: kayıt, e-posta doğrulama, giriş/çıkış, şifre sıfırlama, topluluk oluşturma/katılma/ayrılma/silme, ayarlar. Ayrıntı: DEVIATIONS.md → "Eda · Firebase geçişi".


## Sena · 3.xx İlan / İhtiyaç oluşturma (dal: sena/ilan-ihtiyac-olusturma)

**Durum:** Kişi 3 modülünün 3.01–3.07, 3.11–3.15c ekranları Figma'ya göre bitti; 3.08–3.10 (İlanlarda ara) yapılmadı. `flutter analyze` temiz, 284 test geçiyor. Commit/push yapılmadı.

**Bitenler**
- Form: hata bandı ("N alanı kontrol etmen gerekiyor"), alan hataları, fotoğraf (yer tutucu), özel tarih aralığı sheet'i, en uzun süre, Günlük/Haftalık/Toplam fiyat, paylaşılacak topluluklar (onay kutuları), teslim yeri, çıkış onayı.
- Önizleme (Ana Sayfa kartı + detay), yayınlama hatası ve "Tekrar dene", yayınlandı (ilan: Yayında, ihtiyaç: Açık).
- Sahibin görünümü (3.14/3.15): yanıt verenler, Düzenle (aynı form), kaydedildi bandı, yayından kaldır onayı.
- Testler: `test/create_listing_test.dart` (VM, tarih sheet'i, tam akış, hata, ihtiyaç, çıkış onayı, sahip görünümü).

- Kendi ilan/ihtiyaçlarım: Ana Sayfa'dan gizlendi, Profil → "İhtiyaçlarım ve ilanlarım" sayfasında (`/my-listings`).

**Bekleyenler**
1. 3.08–3.10 İlanlarda ara (Ana Sayfa araması/filtresiyle çakışma; giriş noktası kararı).
2. Fotoğrafların bulutta saklanması: Firebase ileride eklenecek; Storage Blaze (ücretli) gerektirdiği için Spark'ta seçenekler: küçültülmüş görseli Firestore belgesine base64 koymak (1 MB sınırı, en çok 5 küçük fotoğraf) ya da ücretsiz harici barındırma. Şimdilik yerel yol (`Listing.photos`). Gerçek bildirim ve yanıt kartından sohbete geçiş.
3. Firebase: `update/unpublish/responsesFor` metodları da `FirebaseListingRepository`'de yazılmalı.

**Bilinenler**
- `dart format`, Emine'nin birkaç dosyasında yalnızca biçim farkı bıraktı (favorites_page, home_sheets, home_view_model, listing_icons + 2 test) ve `pubspec.lock` değişti; istenmiyorsa geri alın.


## Sudem · 5.xx modülü (dal: sudem/profil-islemler)
- [x] Figma "Profil ve işlem yönetimi · Sudem (Kişi 5)" bölümündeki 5.01–5.23 ekranları uygulandı: Profilim, Profili düzenle, Değerlendirmelerim, Başka profil (İlanları / İhtiyaçları / Yorumlar), Ödünçlerim (Aldıklarım / Verdiklerim), Erken iade sheet'i, İşlem detayı (4 durum), Sorun bildir, İhtiyaçlarım ve karşılıklar, Anlaştınız, İşlem geçmişi, QR okut, Kodu elle gir, Teslim alındı/edildi, Teslim/iade kodu, Tamamlandı, Değerlendir.
- Veri: `ProfileRepository` + `MockProfileRepository` (DI'da `profile`), modeller `lib/data/models/profile_models.dart`.
- Rotalar `lib/features/profile/profile_routes.dart` (router.dart'ta tek satır `...profileRoutes(deps, rootKey)`); `/loans` oraya taşındı. Yeni: `/profile/edit`, `/profile/reviews`, `/profile/needs`, `/profile/history`, `/profile/agreed/:id`, `/people/:name`, `/deals/:id` (+ `/report`, `/scan`, `/code-entry`, `/code`, `/done`, `/rate`).
- Profil dışında değişen tek satırlar: `lib/app/di.dart` (profile deposu), `lib/app/app.dart` (`ProfileViewModel(deps.profile)`), `lib/app/router.dart` (rotalar), ARB'lere yalnızca yeni anahtarlar, `test/screens_test.dart` profil testi (tema/dil ve çıkış artık Ayarlar'dan).
- Testler: `test/profile_test.dart`. Sapmalar: DEVIATIONS.md "Kişi 5" bölümü.
- [x] QR ve kamera (ekip kararı): `mobile_scanner` + `qr_flutter`, manifest'e kamera izni, CLAUDE.md paket listesi güncellendi. Kamera gerçek telefonda denenmeli; emülatörde "Kodu elle gir" kullanılır.
- [x] Firebase'den önce (A grubu): profil fotoğrafı, Sorun bildir fotoğrafları, başka profilde gerçek ilan/ihtiyaçlar, Şikâyet et ekranı. Sonraki adımlar (B/C grubu ve Firebase sonrası) PR açıklamasında.

## Kişi 4 · İletişim ve Bildirim (branch: kisi4-mesajlar-bildirimler)
- [x] Sohbet: gelen "Bende Var" / "İhtiyacım Var" karşılığında Kabul et / Reddet; durum etiketi Bekleniyor / Kabul edildi / Reddedildi.
- [x] Sohbet ⋮ menüsü: Bildir (neden seçimi + Gönder), Engelle (onay), Sohbeti sil (onay). Engelle/sil sonrası sohbet listeden kalkar, SnackBar.
- [x] Bildirimler: "İade ettim" kartı kaldırır (karşı taraf onaylayacak SnackBar'ı); "Mesaj at" ve bildirim satırları ilgili sohbete gider, geri tuşu Bildirimler'e döner.
- [x] Repository arayüzüne eklenenler: `ChatRepository.respond / removeChat / blockPeer / chatIdForPeer`, `NotificationRepository.markReturned` (mock'ta uygulandı; Firebase'e geçince aynı imzalarla yazılır).
- [x] Yeni metinler ARB'de (TR/EN), 3 yeni ViewModel testi.
- [x] Firebase (dal `elif/firebase-mesajlar`): `FirebaseChatRepository`, `FirebaseNotificationRepository`, ortak `NotificationWriter`; `di.dart`'ta `kUseFirebaseMessages` (varsayılan false). Ayrıntı: DEVIATIONS.md → "Elif · Mesajlar ve bildirimler Firebase'e geçişi", şema ve kurallar `docs/FIRESTORE_KISI4.md`.
- [x] Ekip geri bildirimi: yeni mesajda telefon bildirimi, Mesajlar sekmesinde okunmamış rozeti, Bildirimler'de sıradan mesaj yok, sohbetteki ilan kartı ve "Anlaşma detayı" çalışıyor. Ayrıntı: DEVIATIONS.md → "Elif · Mesaj bildirimleri ve sohbet düğmeleri".
- Kontrol: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run`.
