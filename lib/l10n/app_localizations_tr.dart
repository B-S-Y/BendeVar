// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get brandName => 'Bende Var';

  @override
  String get slogan => 'İhtiyacın topluluğunda.';

  @override
  String get welcomeTitle => 'Elinde olan paylaşır,\nihtiyacı olan bulur.';

  @override
  String get login => 'Giriş yap';

  @override
  String get signup => 'Kayıt ol';

  @override
  String get loginTitle => 'Tekrar hoş geldin';

  @override
  String get emailLabel => 'Kurum e-postası';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get passwordHint => 'Şifreni gir';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get noAccount => 'Hesabın yok mu?';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get back => 'Geri';

  @override
  String get close => 'Kapat';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get more => 'Diğer';

  @override
  String get errorEmailEmpty => 'E-posta adresini gir.';

  @override
  String get errorEmailNotEdu => 'Okul e-postanı kullan (edu.tr).';

  @override
  String get errorPasswordEmpty => 'Şifreni gir.';

  @override
  String get emailHintShort => 'ad.soyad@okul';

  @override
  String get errorAccountNotFound => 'Bu e-postayla hesap bulunamadı.';

  @override
  String get errorPasswordWrong => 'Şifre yanlış.';

  @override
  String get errorTooManyAttempts =>
      'Çok fazla deneme; biraz sonra tekrar dene.';

  @override
  String get errorNotVerified =>
      'Hesabın doğrulanmamış. E-postandaki bağlantıya tıkla.';

  @override
  String get resendVerification => 'Bağlantıyı tekrar gönder';

  @override
  String get verificationSent => 'Doğrulama bağlantısı gönderildi.';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navMessages => 'Mesajlar';

  @override
  String get navCreate => 'İlan veya ihtiyaç oluştur';

  @override
  String get navNotifications => 'Bildirimler';

  @override
  String get navProfile => 'Profil';

  @override
  String get communityLabel => 'Topluluk';

  @override
  String get searchHint => 'Ne arıyorsun? Ürün veya eşya...';

  @override
  String get voiceSearch => 'Sesli arama';

  @override
  String get filters => 'Filtreler';

  @override
  String get searchAction => 'Ara';

  @override
  String get searchClear => 'Aramayı temizle';

  @override
  String get backToTop => 'Yukarı çık';

  @override
  String tabListings(int n) {
    return 'İlanlar · $n';
  }

  @override
  String tabNeeds(int n) {
    return 'İhtiyaçlar · $n';
  }

  @override
  String countListings(int n) {
    return '$n ilan';
  }

  @override
  String countNeeds(int n) {
    return '$n ihtiyaç';
  }

  @override
  String get sortNewest => 'En yeni';

  @override
  String get sortOldest => 'En eski';

  @override
  String get emptyResults => 'Sonuç bulunamadı.';

  @override
  String get emptyFavorites => 'Henüz favorin yok.';

  @override
  String get showFavorites => 'Favorileri göster';

  @override
  String get showAll => 'Tümünü göster';

  @override
  String get favoriteAdd => 'Favorilere ekle';

  @override
  String get favoriteRemove => 'Favorilerden çıkar';

  @override
  String get favoritesEmptyTitleNeeds => 'Henüz favori ihtiyacın yok';

  @override
  String get favoritesEmptyBodyNeeds =>
      'İlgini çeken ihtiyaçları kaydet, sonra buradan kolayca ulaş.';

  @override
  String get favoritesExploreNeeds => 'İhtiyaçları keşfet';

  @override
  String get voiceListening => 'Dinleniyor…';

  @override
  String get voiceHint => 'Aradığın eşyanın adını söyle.';

  @override
  String get voiceNotHeard => 'Duyamadım, tekrar dene.';

  @override
  String get voiceRetry => 'Tekrar dene';

  @override
  String get voiceUnavailable =>
      'Sesli arama kullanılamıyor. Mikrofon iznini kontrol et.';

  @override
  String chatOpenHaveIt(String title) {
    return '“$title” bende var, verebilirim.';
  }

  @override
  String chatOpenBorrow(String title) {
    return '“$title” ilanını ödünç almak istiyorum.';
  }

  @override
  String chatOpenBuy(String title) {
    return '“$title” ilanını satın almak istiyorum.';
  }

  @override
  String get ownListingNote => 'Bu senin paylaşımın.';

  @override
  String shareListingText(String title, String meta) {
    return '“$title” · $meta · Bende Var\'da';
  }

  @override
  String get shareCopied => 'Paylaşım metni kopyalandı.';

  @override
  String get filterCategoryLabel => 'KATEGORİ';

  @override
  String get filterConditionLabel => 'ÜRÜN DURUMU';

  @override
  String get categoryOther => 'Diğer';

  @override
  String favoriteSaved(String when) {
    return 'Kaydedildi: $when';
  }

  @override
  String get savedToday => 'bugün';

  @override
  String get savedYesterday => 'dün';

  @override
  String savedWeeksAgo(int n) {
    return '$n hf';
  }

  @override
  String get listingSoldBadge => 'SATILDI';

  @override
  String listingSoldMeta(String date) {
    return 'Satıldı · $date · artık işlem yapılamaz';
  }

  @override
  String communityActiveListings(int n) {
    return '$n aktif ilan';
  }

  @override
  String get favoritesTitle => 'Favorilerim';

  @override
  String get favoritesBack => 'Ana Sayfa\'ya dön';

  @override
  String get favoritesEmptyTitle => 'Henüz favori ilanın yok';

  @override
  String get favoritesEmptyBody =>
      'İlgini çeken ilanları kaydet, sonra buradan kolayca ulaş.';

  @override
  String get favoritesExplore => 'İlanları keşfet';

  @override
  String favoriteRemovedSnack(String title) {
    return '“$title” favorilerden kaldırıldı';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get sortTitle => 'Sırala';

  @override
  String get sortFreeFirst => 'Ücretsizler önce';

  @override
  String get filterTitle => 'Filtrele';

  @override
  String get filterClear => 'Temizle';

  @override
  String filterShowResults(int n) {
    return '$n sonucu göster';
  }

  @override
  String get communitySelectTitle => 'Topluluk seç';

  @override
  String get communitySelectBody =>
      'Ana sayfada yalnızca seçtiğin topluluğun ilanları görünür.';

  @override
  String get respondHaveIt => 'Bende Var';

  @override
  String get comingSoonTitle => 'Yakında';

  @override
  String get comingSoonBody => 'Bu özellik henüz hazır değil.';

  @override
  String get comingSoonSnack => 'Bu özellik yakında geliyor.';

  @override
  String get categoryBook => 'Ders kitabı';

  @override
  String get categoryElectronics => 'Elektronik';

  @override
  String get categoryDorm => 'Yurt eşyası';

  @override
  String get categorySports => 'Spor';

  @override
  String get conditionNew => 'Yeni';

  @override
  String get conditionLightlyUsed => 'Az kullanılmış';

  @override
  String get conditionUsed => 'Kullanılmış';

  @override
  String get modeLend => 'Ödünç';

  @override
  String get modeSell => 'Satılık';

  @override
  String get priceFree => 'Ücretsiz';

  @override
  String get pricePaid => 'Ücretli';

  @override
  String get priceDaily => 'Günlük';

  @override
  String get priceTotal => 'Toplam';

  @override
  String get priceHint => 'Tutar (₺)';

  @override
  String get urgencyUrgent => 'Acil';

  @override
  String get urgencyThisWeek => 'Bu hafta';

  @override
  String get urgencyFlexible => 'Esnek';

  @override
  String get detailTitleListing => 'İlan detayı';

  @override
  String get detailTitleNeed => 'İhtiyaç detayı';

  @override
  String get badgeIlan => 'İLAN';

  @override
  String get badgeNeed => 'İHTİYAÇ';

  @override
  String get badgeIlanLarge => 'İLAN · VERİYORUM';

  @override
  String get badgeNeedLarge => 'İHTİYAÇ · ARIYORUM';

  @override
  String get statusPublished => 'YAYINDA';

  @override
  String get statusPublishedShort => 'Yayında';

  @override
  String get rowCategory => 'Kategori';

  @override
  String get rowCondition => 'Ürün durumu';

  @override
  String get rowMode => 'Veriliş şekli';

  @override
  String get rowPrice => 'Ücret';

  @override
  String get rowAvailable => 'Müsait';

  @override
  String get rowNeededWhen => 'Ne zaman lazım';

  @override
  String get rowUrgency => 'Aciliyet';

  @override
  String get rowCommunity => 'Topluluk';

  @override
  String get favorite => 'Favorile';

  @override
  String get favorited => 'Favorilerde';

  @override
  String get actionBorrow => 'Ödünç iste';

  @override
  String get actionBuy => 'Satın al';

  @override
  String get share => 'Paylaş';

  @override
  String get createIlanTitle => 'Bende var';

  @override
  String get createIlanSubtitle => 'Elindeki eşyayı ödünç ver';

  @override
  String get createNeedTitle => 'İhtiyacım var';

  @override
  String get createNeedSubtitle => 'Aradığın eşyayı ödünç al';

  @override
  String get newListingTitle => 'Yeni ilan';

  @override
  String get newNeedTitle => 'Yeni ihtiyaç';

  @override
  String get sectionItem => 'Eşya bilgileri';

  @override
  String get sectionTerms => 'Ödünç koşulları';

  @override
  String get fieldPhotos => 'Fotoğraflar *';

  @override
  String get photoAdd => 'Ekle';

  @override
  String get fieldTitle => 'Eşya adı *';

  @override
  String get fieldCategory => 'Kategori *';

  @override
  String get fieldCondition => 'Ürün durumu *';

  @override
  String get fieldDescription => 'Açıklama';

  @override
  String get fieldAvailability => 'Müsaitlik tarihleri *';

  @override
  String get fieldNeededWhen => 'Ne zaman lazım? *';

  @override
  String get fieldMode => 'Veriliş şekli';

  @override
  String get fieldUrgency => 'Aciliyet *';

  @override
  String get fieldPrice => 'Ücret *';

  @override
  String get datePick => 'Tarih seç';

  @override
  String get errorRequired => 'Bu alan boş bırakılamaz.';

  @override
  String get errorChoose => 'Bir seçenek seç.';

  @override
  String get errorDates =>
      'Başlangıç ve bitiş tarihini seç; bitiş başlangıçtan önce olamaz.';

  @override
  String get errorPrice => 'Geçerli bir tutar gir.';

  @override
  String get publish => 'Yayınla';

  @override
  String get publishedTitleListing => 'İlanın yayınlandı';

  @override
  String get publishedBodyListing =>
      'İlanın, seçilen toplulukların İlanlar sekmesinde görünür. Biri \"İhtiyacım Var\" dediğinde bildirim alırsın.';

  @override
  String get publishedTitleNeed => 'İhtiyacın yayınlandı';

  @override
  String get publishedBodyNeed =>
      'İhtiyacın, seçilen toplulukların İhtiyaçlar sekmesinde görünür. Biri \"Bende Var\" dediğinde bildirim alırsın.';

  @override
  String get view => 'Görüntüle';

  @override
  String get backToHome => 'Ana sayfaya dön';

  @override
  String get messagesTitle => 'Mesajlar';

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterUnread => 'Okunmamış';

  @override
  String get filterActive => 'Aktif';

  @override
  String get filterPast => 'Geçmiş';

  @override
  String get emptyMessages => 'Henüz mesajın yok.';

  @override
  String get respondedNeedIt => '“İhtiyacım Var” dedi';

  @override
  String get respondedHaveIt => '“Bende Var” dedi';

  @override
  String get bubbleNeedIt => 'İhtiyacım Var';

  @override
  String get bubbleHaveIt => 'Bende Var';

  @override
  String get accepted => 'Kabul edildi';

  @override
  String get agreementSummary => 'Anlaşma özeti';

  @override
  String get agreementDetail => 'Anlaşma detayı';

  @override
  String get messageHint => 'Mesaj yaz';

  @override
  String get send => 'Gönder';

  @override
  String get sendMessage => 'Mesaj gönder';

  @override
  String get notificationsTitle => 'Bildirimler';

  @override
  String get markAllRead => 'Tümünü oku';

  @override
  String get sectionUpcomingReturns => 'Yaklaşan iadeler';

  @override
  String get sectionToday => 'Bugün';

  @override
  String get sectionThisWeek => 'Bu hafta';

  @override
  String daysLate(int n) {
    return '$n gün gecikti';
  }

  @override
  String get tomorrow => 'Yarın';

  @override
  String notifOverdueBody(String name) {
    return '$name adlı kişiye iade etmen gerekiyordu.';
  }

  @override
  String notifDueSoonBody(String name) {
    return '$name sana iade edecek.';
  }

  @override
  String get actionReturned => 'İade ettim';

  @override
  String get actionMessage => 'Mesaj at';

  @override
  String notifResponseRest(String item) {
    return '“$item” ilanına “İhtiyacım Var” dedi';
  }

  @override
  String notifMessageRest(String text) {
    return 'mesaj gönderdi: “$text”';
  }

  @override
  String notifAcceptedRest(String item) {
    return '“$item” için ihtiyacını kabul etti';
  }

  @override
  String get emptyNotifications => 'Yeni bildirimin yok.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get settings => 'Ayarlar';

  @override
  String get edit => 'Düzenle';

  @override
  String get statRating => 'Puan';

  @override
  String get statTransactions => 'İşlem';

  @override
  String get statOnTime => 'Zamanında';

  @override
  String get sectionPending => 'Bekleyenler';

  @override
  String pendingNewResponses(int n) {
    return '$n yeni karşılık';
  }

  @override
  String get pendingHandover => 'Teslim al';

  @override
  String get loansTitle => 'Ödünçlerim';

  @override
  String get borrowed => 'Aldıklarım';

  @override
  String get lent => 'Verdiklerim';

  @override
  String get themeAndLanguage => 'Tema ve dil';

  @override
  String get logout => 'Çıkış yap';

  @override
  String get logoutTitle => 'Çıkış yapılsın mı?';

  @override
  String get logoutLine1 => 'Hesabından çıkacaksın.';

  @override
  String get statusOnLoan => 'Ödünçte';

  @override
  String get statusAwaiting => 'Teslim bekleniyor';

  @override
  String get statusReturned => 'İade edildi';

  @override
  String get actionReturn => 'İade et';

  @override
  String get actionEarlyReturn => 'Erken iade';

  @override
  String get actionScanQr => 'QR okut';

  @override
  String get actionShowQr => 'QR göster';

  @override
  String get qrScan => 'QR tara';

  @override
  String get sheetTitle => 'Görünüm ve dil';

  @override
  String get themeHeading => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get languageHeading => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get languageTr => 'Türkçe';

  @override
  String get languageEn => 'English';

  @override
  String get timeNow => 'Şimdi';

  @override
  String timeMinutesAgo(int n) {
    return '$n dk önce';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n sa önce';
  }

  @override
  String timeDaysAgo(int n) {
    return '$n gün önce';
  }

  @override
  String get timeYesterday => 'Dün';

  @override
  String get signupTitle => 'Okul e-postanla başla';

  @override
  String get signupExit => 'Kayıttan çık';

  @override
  String get stepAccount => 'Hesap';

  @override
  String get stepVerify => 'Doğrulama';

  @override
  String get stepName => 'Adın';

  @override
  String get signupJoinCommunity => 'Okul topluluğuna katılacaksın';

  @override
  String get signupNewCommunity => 'Topluluğun ilk kayıtla açılacak';

  @override
  String get signupPasswordHint => 'Şifre belirle';

  @override
  String get signupPasswordRule => 'En az 8 karakter, bir harf ve bir rakam.';

  @override
  String get errorPasswordWeak => 'En az 8 karakter, bir harf ve bir rakam.';

  @override
  String get errorTermsRequired => 'Şartları kabul et.';

  @override
  String get errorEmailInUse => 'Bu e-posta zaten kayıtlı.';

  @override
  String get termsLead => '';

  @override
  String get termsLink => 'Şartları';

  @override
  String get termsMid => ' ve ';

  @override
  String get privacyLink => 'gizliliği';

  @override
  String get termsTail => ' kabul ediyorum.';

  @override
  String get haveAccount => 'Hesabın var mı?';

  @override
  String get sentTitle => 'Bağlantıyı gönderdik';

  @override
  String get sentInstruction => 'Bağlantıya tıkla, sonra buraya dön.';

  @override
  String get sentWaiting => 'Doğrulama bekleniyor';

  @override
  String get openMailApp => 'Mail uygulamasını aç';

  @override
  String get clickedLink => 'Bağlantıya tıkladım';

  @override
  String resendIn(String time) {
    return 'Tekrar gönder ($time)';
  }

  @override
  String get resendLink => 'Tekrar gönder';

  @override
  String get fixEmail => 'E-postayı düzelt';

  @override
  String get notVerifiedYet => 'E-postan henüz doğrulanmadı.';

  @override
  String get linkResent => 'Bağlantı tekrar gönderildi.';

  @override
  String get nameTitle => 'Adın ne?';

  @override
  String get nameSubtitle => 'Diğer kullanıcılar seni bu adla görecek.';

  @override
  String get nameLabel => 'Ad Soyad';

  @override
  String get nameHint => 'Adını ve soyadını yaz';

  @override
  String get errorNameEmpty => 'Adını gir.';

  @override
  String get finish => 'Tamamla';

  @override
  String get expiredTitle => 'Bağlantının süresi doldu';

  @override
  String get sendNewLink => 'Yeni bağlantı gönder';

  @override
  String get legalTermsTitle => 'Kullanım şartları';

  @override
  String get legalPrivacyTitle => 'Gizlilik politikası';

  @override
  String get legalTermsBody =>
      'Bende Var, aynı okulda ya da yurtta bulunan kişilerin birbirinin ihtiyacını ödünç alıp vererek karşıladığı bir topluluk uygulamasıdır.\n\n1. Hesap\nKurum e-postanla kayıt olursun ve okulunun topluluğuna katılırsın. Hesabının güvenliğinden sen sorumlusun.\n\n2. İlan ve ihtiyaç\nİlanlar eşyanı ödünç vermek, ihtiyaçlar ise bir eşya aramak içindir. Paylaştığın bilgilerin doğru olması gerekir.\n\n3. Ödünç alma ve verme\nTaraflar teslim yeri, süre ve koşullar üzerinde mesajlaşarak anlaşır. Uygulamada ödeme alınmaz. Eşyayı zamanında ve aldığın durumda iade etmek ödünç alan kişinin sorumluluğundadır.\n\n4. Davranış\nDiğer kullanıcılara saygılı davranırsın. Yasa dışı, tehlikeli ya da başkalarına ait eşyaları paylaşamazsın.\n\n5. Hesabın kapatılması\nBu şartları ihlal eden hesaplar kapatılabilir.\n\nBu metin örnek amaçlıdır ve nihai hukuki metin değildir.';

  @override
  String get legalPrivacyBody =>
      'Bu politika, Bende Var\'ın hangi bilgileri neden kullandığını açıklar.\n\n1. Topladığımız bilgiler\nKurum e-posta adresin, adın, paylaştığın ilanlar ve ihtiyaçlar, mesajların ve puanlamaların.\n\n2. Bilgileri nasıl kullanırız\nSeni okulunun topluluğuyla eşleştirmek, ödünç alma ve verme süreçlerini yürütmek, iade hatırlatmaları göndermek ve uygulamayı geliştirmek için kullanırız.\n\n3. Paylaşım\nAdın ve ilanların yalnızca topluluğundaki kullanıcılara görünür. Bilgilerini üçüncü kişilere satmayız.\n\n4. Saklama ve silme\nHesabını kapattığında kişisel bilgilerin silinir.\n\n5. Haklar\nBilgilerine erişmeyi, düzeltmeyi ve silmeyi isteyebilirsin.\n\nBu metin örnek amaçlıdır ve nihai hukuki metin değildir.';

  @override
  String get forgotTitle => 'Şifreni mi unuttun?';

  @override
  String get forgotSubtitle => 'E-postanı yaz, sana bir bağlantı gönderelim.';

  @override
  String get sendResetLink => 'Bağlantı gönder';

  @override
  String get resetSentInstruction => 'Bağlantıya tıkla, sonra buraya dön.';

  @override
  String get resetSentInstructionFirebase =>
      'Bağlantıya tıkla, yeni şifreni orada belirle, sonra giriş yap.';

  @override
  String get backToLogin => 'Girişe dön';

  @override
  String get noMailApp => 'Mail uygulaması bulunamadı.';

  @override
  String get resetExpired => 'Bağlantının süresi doldu, yenisini iste.';

  @override
  String get newPasswordTitle => 'Yeni şifre belirle';

  @override
  String get newPasswordLabel => 'Yeni şifre';

  @override
  String get newPasswordHint => 'Yeni şifreni gir';

  @override
  String get confirmPasswordLabel => 'Yeni şifreyi tekrar gir';

  @override
  String get confirmPasswordHint => 'Şifreni tekrar yaz';

  @override
  String get errorPasswordMismatch => 'Şifreler eşleşmiyor.';

  @override
  String get savePassword => 'Şifreyi kaydet';

  @override
  String get passwordUpdated => 'Şifren güncellendi.';

  @override
  String get myCommunities => 'Topluluklarım';

  @override
  String get notificationSettings => 'Bildirim ayarları';

  @override
  String get privacySupport => 'Gizlilik ve destek';

  @override
  String get notifMessages => 'Yeni mesajlar';

  @override
  String get notifMessagesDesc => 'Sana mesaj geldiğinde';

  @override
  String get notifResponses => 'Yeni karşılıklar';

  @override
  String get notifResponsesDesc => 'İhtiyacına biri “Bende var” dediğinde';

  @override
  String get notifReminders => 'İade hatırlatması';

  @override
  String get notifRemindersDesc =>
      'Ödünç aldığın ya da verdiğin eşyanın iade günü yaklaşınca';

  @override
  String get notifRemindWhen => 'Ne zaman hatırlatalım?';

  @override
  String get notifRemindTwoDays => 'İade gününden 2 gün önce';

  @override
  String get notifRemindDayBefore => '1 gün önce ve iade günü';

  @override
  String get notifRemindDayOf => 'Yalnızca iade günü';

  @override
  String get blockedAccounts => 'Engellenenler';

  @override
  String get helpSupport => 'Yardım ve destek';

  @override
  String get blockedEmpty => 'Engellediğin hesap yok.';

  @override
  String get unblock => 'Engeli kaldır';

  @override
  String get unblockTitle => 'Engeli kaldırmak istiyor musun?';

  @override
  String unblockLine1(String name) {
    return '$name sana yeniden mesaj gönderebilir.';
  }

  @override
  String get unblockLine2 =>
      'Onun ilanlarını ve ihtiyaçlarını yeniden görürsün.';

  @override
  String get unblocked => 'Engel kaldırıldı.';

  @override
  String get communitiesSearchHint => 'Topluluk ara';

  @override
  String get communitiesMine => 'Topluluklarım';

  @override
  String get communitiesResults => 'Arama sonuçları';

  @override
  String get communitiesNoResults => 'Bu aramaya uygun topluluk bulunamadı.';

  @override
  String communityMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count üye',
      one: '1 üye',
    );
    return '$_temp0';
  }

  @override
  String get communityFounderBadge => 'Kurucu';

  @override
  String get communityNewBadge => 'Yeni';

  @override
  String get communityJoin => 'Katıl';

  @override
  String get communityMember => 'Üyesin';

  @override
  String get communityJoined => 'Topluluğa katıldın.';

  @override
  String get communityLeave => 'Ayrıl';

  @override
  String get joinWithCode => 'Davet koduyla katıl';

  @override
  String get createCommunity => 'Topluluk oluştur';

  @override
  String get inviteCodeTitle => 'Davet koduyla katıl';

  @override
  String get inviteCodeHint => 'Davet kodu';

  @override
  String get inviteCodeInvalid =>
      'Bu kod geçerli değil. Kodu kontrol edip tekrar dene.';

  @override
  String get inviteCodeAlready => 'Bu topluluğun zaten üyesisin.';

  @override
  String get inviteCodeSuccessTitle => 'Topluluğa katıldın';

  @override
  String inviteCodeSuccessBody(String name) {
    return '$name topluluğuna katıldın.';
  }

  @override
  String get done => 'Tamam';

  @override
  String get createCommunityTitle => 'Topluluk oluştur';

  @override
  String get communityNameLabel => 'Topluluk adı';

  @override
  String get communityNameHint => 'Örn. Kamp Kulübü';

  @override
  String get communityNameError => 'Topluluk adı en az 3 karakter olmalı.';

  @override
  String get communityNameAvailable => 'Bu ad kullanılabilir.';

  @override
  String get communityNameTaken => 'Bu ad zaten kullanılıyor.';

  @override
  String get communityCreateSubmit => 'Oluştur';

  @override
  String get communityVisibilityLabel => 'Kim görebilir?';

  @override
  String get visibilityOpen => 'Açık';

  @override
  String get visibilityOpenDesc => 'Herkes adıyla arayıp katılabilir.';

  @override
  String get visibilitySchool => 'Okula özel';

  @override
  String get visibilitySchoolDesc =>
      'Sadece okulundaki kişiler adıyla arayıp katılabilir.';

  @override
  String get visibilitySecret => 'Gizli';

  @override
  String get visibilitySecretDesc =>
      'Aramada çıkmaz. Sadece davet koduyla girilir.';

  @override
  String get visibilityOpenHint => 'Açık: herkes adıyla arayıp katılabilir.';

  @override
  String get visibilitySchoolHint =>
      'Okula özel: sadece okulundaki kişiler adıyla arayıp katılabilir.';

  @override
  String get visibilitySecretHint =>
      'Gizli: aramada çıkmaz, sadece davet koduyla girilir.';

  @override
  String get communityCreated => 'Topluluk oluşturuldu.';

  @override
  String get founderActionsTitle => 'Kurucu işlemleri';

  @override
  String get inviteCodeCopied => 'Davet kodu kopyalandı.';

  @override
  String get inviteCodeLabel => 'Davet kodu';

  @override
  String get inviteCodeAfterSave => 'Kaydedince davet kodu oluşturulur.';

  @override
  String get inviteCopyAction => 'Kopyala';

  @override
  String get inviteShareAction => 'Paylaş';

  @override
  String get inviteShareCopied => 'Davet metni kopyalandı.';

  @override
  String inviteShareText(String name, String code) {
    return '“$name” topluluğuna katıl! Bende Var uygulamasında “Davet koduyla katıl” bölümüne $code kodunu gir.';
  }

  @override
  String get deleteCommunity => 'Topluluğu sil';

  @override
  String get deleteCommunityTitle => 'Topluluğu silmek istiyor musun?';

  @override
  String deleteCommunityLine1(String name) {
    return '$name topluluğu ve üyelikler kalıcı olarak silinir.';
  }

  @override
  String get deleteCommunityLine2 => 'Bu işlem geri alınamaz.';

  @override
  String get communityDeleted => 'Topluluk silindi.';

  @override
  String get leaveCommunityTitle => 'Topluluktan ayrılmak istiyor musun?';

  @override
  String leaveCommunityLine1(String name) {
    return '$name topluluğundan ayrılırsan ilanlarını ve ihtiyaçlarını orada göremezsin.';
  }

  @override
  String get leaveCommunityLine2 => 'İstersen sonra yeniden katılabilirsin.';

  @override
  String get communityLeft => 'Topluluktan ayrıldın.';

  @override
  String get emailAsciiHint => 'Türkçe karakter ve büyük harfi düzelttik.';

  @override
  String doneTitle(String name) {
    return 'Hoş geldin, $name!';
  }

  @override
  String doneSubtitle(String community) {
    return '$community topluluğuna katıldın.';
  }

  @override
  String get doneSlogan => 'Elinde olanı paylaş, ihtiyacın olanı bul.';

  @override
  String get doneStart => 'Başla';

  @override
  String get rememberMe => 'Beni hatırla';

  @override
  String get loadFailed => 'Yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get actionFailed => 'İşlem tamamlanamadı.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String stepSemantics(String label, int step, int total) {
    return '$label ($step/$total)';
  }

  @override
  String get inviteContinue => 'Devam';

  @override
  String get helpIntro => 'Takıldığın bir şey mi var? Sık sorulanlara göz at.';

  @override
  String get helpQ1 => 'Bir topluluğa nasıl katılırım?';

  @override
  String get helpA1 =>
      'Okul topluluğuna kurum e-postanla otomatik katılırsın. Diğerlerini Topluluklarım\'da arayabilir ya da 6 haneli davet koduyla katılabilirsin.';

  @override
  String get helpQ2 => 'Beni hatırla ne işe yarar?';

  @override
  String get helpA2 =>
      'Açıkken uygulamayı kapatıp açınca giriş yapmadan devam edersin. Çıkış yapınca unutulur.';

  @override
  String get helpQ3 => 'Şifremi unuttum, ne yapmalıyım?';

  @override
  String get helpA3 =>
      'Giriş ekranında \"Şifremi unuttum\"a dokun; e-postana bir yenileme bağlantısı gönderelim.';

  @override
  String get helpContact => 'Hâlâ çözemedin mi? Bize yaz:';

  @override
  String get helpContactEmail => 'destek@bendevar.app';

  @override
  String get profileVerified => 'Kurum e-postası doğrulandı';

  @override
  String get profileSeeAll => 'Tümünü gör';

  @override
  String get profileMenuNeeds => 'İhtiyaçlarım ve karşılıklar';

  @override
  String get profileMenuHistory => 'İşlem geçmişi';

  @override
  String get profileMessage => 'Mesaj';

  @override
  String get profileEditTitle => 'Profili düzenle';

  @override
  String get profileChangePhoto => 'Fotoğrafı değiştir';

  @override
  String get profileDepartment => 'Bölüm';

  @override
  String get profileBio => 'Kısa biyografi';

  @override
  String profileBioCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String get profileDeliveryPoints => 'Teslim noktaları';

  @override
  String get profileNameRequired => 'Adını yaz.';

  @override
  String get profileSaved => 'Profilin güncellendi.';

  @override
  String get reviewsTitle => 'Değerlendirmelerim';

  @override
  String reviewCount(int n) {
    return '$n değerlendirme';
  }

  @override
  String reviewLent(String item) {
    return '$item ödünç verdi';
  }

  @override
  String reviewBorrowed(String item) {
    return '$item ödünç aldı';
  }

  @override
  String get tagOnTime => 'Zamanında iade';

  @override
  String get tagCareful => 'Özenli';

  @override
  String get tagGoodCommunication => 'İletişimi iyi';

  @override
  String get tagClean => 'Eşya temizdi';

  @override
  String profileTransactions(int n) {
    return '$n işlem';
  }

  @override
  String get publicTabItems => 'İlanları';

  @override
  String get publicTabNeeds => 'İhtiyaçları';

  @override
  String get publicTabReviews => 'Yorumlar';

  @override
  String publicDailyPrice(String price) {
    return 'günlük $price';
  }

  @override
  String get publicHaveIt => 'Bende var';

  @override
  String get publicNoItems => 'Henüz ilanı yok.';

  @override
  String get publicNoNeeds => 'Açık ihtiyacı yok.';

  @override
  String get profileReportUser => 'Şikâyet et';

  @override
  String get profileBlockUser => 'Engelle';

  @override
  String get loansEmpty => 'Burada gösterilecek ödünç yok.';

  @override
  String get loansNothingToScan => 'Teslim bekleyen eşya yok.';

  @override
  String get dealHandover => 'Teslim';

  @override
  String get dealTakeBack => 'İade al';

  @override
  String get dealDueToday => 'Bugün iade';

  @override
  String get dealCompleted => 'Tamamlandı';

  @override
  String get dealCancelled => 'İptal';

  @override
  String get dealCancelledBefore => 'Teslimden önce';

  @override
  String get earlyReturnWhen => 'Ne zaman?';

  @override
  String get earlyReturnWhere => 'Nerede?';

  @override
  String get earlyReturnOther => 'Başka zaman';

  @override
  String get earlyReturnSentSnack => 'Erken iade isteği gönderildi.';

  @override
  String get earlyReturnRequest => 'Erken iade isteği';

  @override
  String get earlyReturnSent => 'Erken iade isteğin gönderildi';

  @override
  String get earlyReturnAccept => 'Erken iadeyi kabul et';

  @override
  String get earlyReturnReject => 'Erken iadeyi reddet';

  @override
  String get earlyReturnAccepted => 'Erken iade kabul edildi.';

  @override
  String get earlyReturnRejected => 'Erken iade reddedildi.';

  @override
  String get dealDetailTitle => 'İşlem detayı';

  @override
  String get dealDetailShort => 'Detay';

  @override
  String get dealNotFound => 'Bu işlem bulunamadı.';

  @override
  String dealRoleBorrowed(String name) {
    return 'Ödünç aldın · $name';
  }

  @override
  String dealRoleBorrowing(String name) {
    return 'Ödünç alıyorsun · $name';
  }

  @override
  String dealRoleLent(String name) {
    return 'Ödünç verdin · $name';
  }

  @override
  String dealRoleLending(String name) {
    return 'Ödünç veriyorsun · $name';
  }

  @override
  String dealLateDays(int n) {
    return 'Gecikti · $n gün';
  }

  @override
  String dealOnLoanDaysLeft(int n) {
    return 'Ödünçte · $n gün kaldı';
  }

  @override
  String get dealOverdueBanner => 'İade tarihi geçti';

  @override
  String dealDays(int n) {
    return '$n gün';
  }

  @override
  String dealPriceDaily(String price) {
    return 'Günlük $price';
  }

  @override
  String get dealPaymentCash => 'elden';

  @override
  String get dealPaymentIban => 'IBAN';

  @override
  String get dealStepAgreed => 'Anlaşıldı';

  @override
  String get dealStepHandover => 'Teslim';

  @override
  String get dealStepReceived => 'Teslim alındı';

  @override
  String get dealStepGiven => 'Teslim edildi';

  @override
  String get dealStepReturn => 'İade';

  @override
  String dealReturnedLate(int n) {
    return '$n gün geç';
  }

  @override
  String get dealReminderOn => 'Hatırlatma açık';

  @override
  String get dealReminderOff => 'Hatırlatma kapalı';

  @override
  String get dealRemind => 'Hatırlat';

  @override
  String get dealReminderSent => 'Hatırlatma gönderildi.';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get reportTitle => 'Sorun bildir';

  @override
  String get issueDamaged => 'Hasarlı / eksik';

  @override
  String get issueLate => 'Gecikti';

  @override
  String get issueNoShow => 'Gelmedi';

  @override
  String get issueOther => 'Diğer';

  @override
  String get reportDescriptionHint => 'Açıklama (isteğe bağlı)';

  @override
  String get reportAddPhoto => 'Fotoğraf ekle';

  @override
  String get reportSent => 'Bildirimin alındı.';

  @override
  String get needsTitle => 'İhtiyaçlarım';

  @override
  String get needsOpen => 'Açık';

  @override
  String get needsClosed => 'Kapandı';

  @override
  String get needsEmpty => 'Burada gösterilecek ihtiyaç yok.';

  @override
  String needsResponseCount(int n) {
    return '$n karşılık';
  }

  @override
  String get needsNoResponses => 'Henüz karşılık yok';

  @override
  String get needsNew => 'Yeni';

  @override
  String get needsNegotiating => 'Pazarlıkta';

  @override
  String get needsReject => 'Reddet';

  @override
  String get needsNegotiate => 'Mesajla pazarlık';

  @override
  String get needsAccept => 'Kabul et';

  @override
  String get needsRejected => 'Karşılık reddedildi.';

  @override
  String get needsInChat => 'Mesajda sürüyor';

  @override
  String get needsOpenChat => 'Aç';

  @override
  String get agreedTitle => 'Anlaştınız!';

  @override
  String get agreedGoDetail => 'Detaya git';

  @override
  String get historyBorrowed => 'ödünç aldın';

  @override
  String get historyLent => 'ödünç verdin';

  @override
  String get historyCancelled => 'iptal';

  @override
  String get historyEmpty => 'Henüz tamamlanan işlem yok.';

  @override
  String get scanInstruction => 'Kodu çerçeveye al';

  @override
  String get scanFlash => 'Fener';

  @override
  String get scanSampleHandover => 'Teslim (örnek)';

  @override
  String get scanSampleReturn => 'İade (örnek)';

  @override
  String get codeEnterManually => 'Kodu elle gir';

  @override
  String get codeConfirm => 'Onayla';

  @override
  String get codeDelete => 'Sil';

  @override
  String get codeInvalid => 'Kod geçersiz. Tekrar dene.';

  @override
  String get codeTitle => 'Teslim / iade kodu';

  @override
  String get codeExpired => 'Süre doldu';

  @override
  String get codeRefresh => 'Kodu yenile';

  @override
  String get codeHint => 'Karşı taraf okutunca tamamlanır';

  @override
  String get rateAction => 'Değerlendir';

  @override
  String get rateEdit => 'Değerlendirmeyi düzenle';

  @override
  String rateStars(int n) {
    return '$n yıldız';
  }

  @override
  String get rateComment => 'Yorum';

  @override
  String get rateCommentHint => 'Deneyimini kısaca yaz';

  @override
  String get rateSaved => 'Değerlendirmen kaydedildi.';

  @override
  String formErrorBanner(int n) {
    return '$n alanı kontrol etmen gerekiyor. Kırmızı işaretli alanları düzelt.';
  }

  @override
  String get errorPhotoRequired => 'En az 1 fotoğraf ekle.';

  @override
  String get errorTitleRequired => 'Eşyanın adını yaz.';

  @override
  String get errorCategoryRequired => 'Bir kategori seç.';

  @override
  String get errorConditionRequired => 'Ürün durumunu seç.';

  @override
  String get errorDatesRequired => 'Bir tarih aralığı seç.';

  @override
  String get errorDatesOrder => 'Bitiş tarihi başlangıçtan sonra olmalı.';

  @override
  String get errorPriceRequired => 'Ücreti yaz.';

  @override
  String get errorCommunityRequired => 'En az bir topluluk seç.';

  @override
  String get hintTitleListing => 'ör. Fizik 1 soru bankası';

  @override
  String get hintTitleNeed => 'ör. Calculus ders kitabı';

  @override
  String get fieldMaxLoan => 'En uzun ödünç süresi';

  @override
  String get hintMaxLoan => 'ör. 7 gün';

  @override
  String get priceAmountHint => 'Tutar ₺';

  @override
  String get priceWeekly => 'Haftalık';

  @override
  String get priceUnitDay => '/gün';

  @override
  String get priceUnitWeek => '/hafta';

  @override
  String get priceUnitTotal => 'toplam';

  @override
  String get sectionShare => 'Paylaşım ve teslim';

  @override
  String get fieldCommunities => 'Paylaşılacak topluluklar *';

  @override
  String get fieldPickup => 'Teslim yeri';

  @override
  String get hintPickup => 'ör. Kütüphane girişi';

  @override
  String get preview => 'Önizle';

  @override
  String get previewTitle => 'Önizleme';

  @override
  String get previewHomeLabel => 'Ana sayfadaki görünüm';

  @override
  String get previewDetailLabel => 'Detay sayfasındaki görünüm';

  @override
  String get publishRetry => 'Tekrar dene';

  @override
  String get publishFailed =>
      'Yayınlanamadı. İnternet bağlantını kontrol edip tekrar dene.';

  @override
  String get exitFormTitle => 'Formu yarıda bırakmak istiyor musun?';

  @override
  String get exitFormLeave => 'Çık';

  @override
  String get photoSheetTitle => 'Fotoğraf ekle';

  @override
  String get photoCamera => 'Kamerayla çek';

  @override
  String get photoGallery => 'Galeriden seç';

  @override
  String get photoRemove => 'Fotoğrafı kaldır';

  @override
  String get dateSheetTitle => 'Tarih seç';

  @override
  String get dateStart => 'Başlangıç';

  @override
  String get dateEnd => 'Bitiş';

  @override
  String get dateSave => 'Tarihleri kaydet';

  @override
  String get datePrevMonth => 'Önceki ay';

  @override
  String get dateNextMonth => 'Sonraki ay';

  @override
  String get weekdaysShort => 'Pt,Sa,Ça,Pe,Cu,Ct,Pz';

  @override
  String get rowNeeded => 'Lazım';

  @override
  String get rowBudget => 'Bütçe';

  @override
  String budgetUpTo(String price) {
    return 'En fazla $price';
  }

  @override
  String cardNeeded(String range) {
    return 'Lazım: $range';
  }

  @override
  String cardBudget(String price) {
    return 'Bütçe: $price';
  }

  @override
  String get ownerTitleListing => 'İlanım';

  @override
  String get ownerTitleNeed => 'İhtiyacım';

  @override
  String respondersListing(int n) {
    return 'İhtiyacım Var diyenler ($n)';
  }

  @override
  String respondersNeed(int n) {
    return 'Bende Var diyenler ($n)';
  }

  @override
  String get responseStatusPending => 'Beklemede';

  @override
  String get noResponders => 'Henüz kimse yanıt vermedi.';

  @override
  String get unpublish => 'Yayından kaldır';

  @override
  String get unpublishTitle => 'Yayından kaldırılsın mı?';

  @override
  String get unpublishedSnack => 'Yayından kaldırıldı.';

  @override
  String get editTitle => 'Düzenle';

  @override
  String get saveChanges => 'Değişiklikleri kaydet';

  @override
  String editSavedListing(int n) {
    return 'Değişiklikler kaydedildi. İhtiyacım Var diyen $n kişiye bildirildi.';
  }

  @override
  String editSavedNeed(int n) {
    return 'Değişiklikler kaydedildi. Bende Var diyen $n kişiye bildirildi.';
  }

  @override
  String get editSavedPlain => 'Değişiklikler kaydedildi.';

  @override
  String get statusOpen => 'Açık';

  @override
  String get photoFailed =>
      'Fotoğraf eklenemedi. Kamera ya da galeri izinlerini kontrol edip tekrar dene.';

  @override
  String get myListingsTab => 'İlanlarım';

  @override
  String get myNeedsTab => 'İhtiyaçlarım';

  @override
  String get emptyMyListings =>
      'Henüz ilanın yok. Alt menüdeki logodan \"Bende var\" diyerek ilan verebilirsin.';

  @override
  String get emptyMyNeeds =>
      'Henüz ihtiyacın yok. Alt menüdeki logodan \"İhtiyacım var\" diyerek ihtiyaç oluşturabilirsin.';

  @override
  String responseCount(int n) {
    return '$n yanıt';
  }

  @override
  String get myPublished => 'Yayınladıklarım';

  @override
  String get reportRemovePhoto => 'Fotoğrafı kaldır';

  @override
  String get reportUserTitle => 'Kullanıcıyı şikâyet et';

  @override
  String get reportUserInappropriate => 'Uygunsuz davranış';

  @override
  String get reportUserFake => 'Sahte profil';

  @override
  String get reportUserHarassment => 'Taciz / rahatsız etme';

  @override
  String get reportUserSent => 'Şikâyetin alındı, inceleyeceğiz.';

  @override
  String get chatMenuTitle => 'Sohbet';

  @override
  String get menuReport => 'Bildir';

  @override
  String get menuBlock => 'Engelle';

  @override
  String get menuDeleteChat => 'Sohbeti sil';

  @override
  String get chatReportTitle => 'Neden bildiriyorsun?';

  @override
  String get reportReasonItem => 'Uygunsuz eşya';

  @override
  String get reportReasonScam => 'Dolandırıcılık';

  @override
  String get reportReasonOffensive => 'Rahatsız edici mesaj';

  @override
  String get reportSentSnack => 'Bildirimin alındı.';

  @override
  String blockTitle(String name) {
    return '$name engellensin mi?';
  }

  @override
  String get blockBody => 'Sana mesaj gönderemez.';

  @override
  String get blockedSnack => 'Kişi engellendi';

  @override
  String get deleteChatTitle => 'Sohbet silinsin mi?';

  @override
  String get deleteChatBody => 'Sadece senin listenden kalkar.';

  @override
  String get deleteAction => 'Sil';

  @override
  String get chatDeletedSnack => 'Sohbet silindi';

  @override
  String get acceptAction => 'Kabul et';

  @override
  String get rejectAction => 'Reddet';

  @override
  String get rejected => 'Reddedildi';

  @override
  String get pending => 'Bekleniyor';

  @override
  String returnReportedSnack(String name) {
    return 'İade bildirildi, $name onaylayacak.';
  }

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingStart => 'Başla';

  @override
  String get onboarding1Title => 'İhtiyacın topluluğunda';

  @override
  String get onboarding1Body =>
      'Kurum e-postanla kayıt ol, okulunun topluluğuna otomatik katıl.';

  @override
  String get onboarding2Title => 'Bende var';

  @override
  String get onboarding2Body =>
      'Elindeki eşya için ilan aç; ödünç ver ya da sat.';

  @override
  String get onboarding3Title => 'İhtiyacım var';

  @override
  String get onboarding3Body =>
      'Aradığın eşyayı paylaş; elinde olan “Bende Var” diyerek sana ulaşsın.';

  @override
  String get onboarding4Title => 'Anlaş, teslim et, puanla';

  @override
  String get onboarding4Body =>
      'Mesajlaşıp anlaşın, teslim ve iadeyi QR ile onaylayın, sonra birbirinizi puanlayın.';

  @override
  String onboardingPageLabel(int current, int total) {
    return '$current. sayfa, toplam $total';
  }

  @override
  String get helpReplayOnboarding => 'Tanıtımı tekrar göster';

  @override
  String get chatOpenFailed =>
      'Sohbet açılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get profileBlockFailed =>
      'Engellenemedi. Bağlantını kontrol edip tekrar dene.';
}
