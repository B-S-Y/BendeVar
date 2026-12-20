import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @brandName.
  ///
  /// In tr, this message translates to:
  /// **'Bende Var'**
  String get brandName;

  /// No description provided for @slogan.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacın topluluğunda.'**
  String get slogan;

  /// No description provided for @welcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Elinde olan paylaşır,\nihtiyacı olan bulur.'**
  String get welcomeTitle;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get signup;

  /// No description provided for @loginTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin'**
  String get loginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kurum e-postası'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni gir'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu?'**
  String get noAccount;

  /// No description provided for @showPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get hidePassword;

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @more.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get more;

  /// No description provided for @errorEmailEmpty.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresini gir.'**
  String get errorEmailEmpty;

  /// No description provided for @errorEmailNotEdu.
  ///
  /// In tr, this message translates to:
  /// **'Okul e-postanı kullan (edu.tr).'**
  String get errorEmailNotEdu;

  /// No description provided for @errorPasswordEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni gir.'**
  String get errorPasswordEmpty;

  /// No description provided for @emailHintShort.
  ///
  /// In tr, this message translates to:
  /// **'ad.soyad@okul'**
  String get emailHintShort;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-postayla hesap bulunamadı.'**
  String get errorAccountNotFound;

  /// No description provided for @errorPasswordWrong.
  ///
  /// In tr, this message translates to:
  /// **'Şifre yanlış.'**
  String get errorPasswordWrong;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme; biraz sonra tekrar dene.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorNotVerified.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın doğrulanmamış. E-postandaki bağlantıya tıkla.'**
  String get errorNotVerified;

  /// No description provided for @resendVerification.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı tekrar gönder'**
  String get resendVerification;

  /// No description provided for @verificationSent.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama bağlantısı gönderildi.'**
  String get verificationSent;

  /// No description provided for @navHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfa'**
  String get navHome;

  /// No description provided for @navMessages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get navMessages;

  /// No description provided for @navCreate.
  ///
  /// In tr, this message translates to:
  /// **'İlan veya ihtiyaç oluştur'**
  String get navCreate;

  /// No description provided for @navNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @communityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk'**
  String get communityLabel;

  /// No description provided for @searchHint.
  ///
  /// In tr, this message translates to:
  /// **'Ne arıyorsun? Ürün veya eşya...'**
  String get searchHint;

  /// No description provided for @voiceSearch.
  ///
  /// In tr, this message translates to:
  /// **'Sesli arama'**
  String get voiceSearch;

  /// No description provided for @filters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreler'**
  String get filters;

  /// No description provided for @searchAction.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchAction;

  /// No description provided for @searchClear.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get searchClear;

  /// No description provided for @backToTop.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı çık'**
  String get backToTop;

  /// No description provided for @tabListings.
  ///
  /// In tr, this message translates to:
  /// **'İlanlar · {n}'**
  String tabListings(int n);

  /// No description provided for @tabNeeds.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçlar · {n}'**
  String tabNeeds(int n);

  /// No description provided for @countListings.
  ///
  /// In tr, this message translates to:
  /// **'{n} ilan'**
  String countListings(int n);

  /// No description provided for @countNeeds.
  ///
  /// In tr, this message translates to:
  /// **'{n} ihtiyaç'**
  String countNeeds(int n);

  /// No description provided for @sortNewest.
  ///
  /// In tr, this message translates to:
  /// **'En yeni'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In tr, this message translates to:
  /// **'En eski'**
  String get sortOldest;

  /// No description provided for @emptyResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı.'**
  String get emptyResults;

  /// No description provided for @emptyFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Henüz favorin yok.'**
  String get emptyFavorites;

  /// No description provided for @showFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorileri göster'**
  String get showFavorites;

  /// No description provided for @showAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü göster'**
  String get showAll;

  /// No description provided for @favoriteAdd.
  ///
  /// In tr, this message translates to:
  /// **'Favorilere ekle'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerden çıkar'**
  String get favoriteRemove;

  /// No description provided for @favoritesEmptyTitleNeeds.
  ///
  /// In tr, this message translates to:
  /// **'Henüz favori ihtiyacın yok'**
  String get favoritesEmptyTitleNeeds;

  /// No description provided for @favoritesEmptyBodyNeeds.
  ///
  /// In tr, this message translates to:
  /// **'İlgini çeken ihtiyaçları kaydet, sonra buradan kolayca ulaş.'**
  String get favoritesEmptyBodyNeeds;

  /// No description provided for @favoritesExploreNeeds.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçları keşfet'**
  String get favoritesExploreNeeds;

  /// No description provided for @voiceListening.
  ///
  /// In tr, this message translates to:
  /// **'Dinleniyor…'**
  String get voiceListening;

  /// No description provided for @voiceHint.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın eşyanın adını söyle.'**
  String get voiceHint;

  /// No description provided for @voiceNotHeard.
  ///
  /// In tr, this message translates to:
  /// **'Duyamadım, tekrar dene.'**
  String get voiceNotHeard;

  /// No description provided for @voiceRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get voiceRetry;

  /// No description provided for @voiceUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Sesli arama kullanılamıyor. Mikrofon iznini kontrol et.'**
  String get voiceUnavailable;

  /// No description provided for @chatOpenHaveIt.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” bende var, verebilirim.'**
  String chatOpenHaveIt(String title);

  /// No description provided for @chatOpenBorrow.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” ilanını ödünç almak istiyorum.'**
  String chatOpenBorrow(String title);

  /// No description provided for @chatOpenBuy.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” ilanını satın almak istiyorum.'**
  String chatOpenBuy(String title);

  /// No description provided for @ownListingNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu senin paylaşımın.'**
  String get ownListingNote;

  /// No description provided for @shareListingText.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” · {meta} · Bende Var\'da'**
  String shareListingText(String title, String meta);

  /// No description provided for @shareCopied.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşım metni kopyalandı.'**
  String get shareCopied;

  /// No description provided for @filterCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'KATEGORİ'**
  String get filterCategoryLabel;

  /// No description provided for @filterConditionLabel.
  ///
  /// In tr, this message translates to:
  /// **'ÜRÜN DURUMU'**
  String get filterConditionLabel;

  /// No description provided for @categoryOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get categoryOther;

  /// No description provided for @favoriteSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi: {when}'**
  String favoriteSaved(String when);

  /// No description provided for @savedToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get savedToday;

  /// No description provided for @savedYesterday.
  ///
  /// In tr, this message translates to:
  /// **'dün'**
  String get savedYesterday;

  /// No description provided for @savedWeeksAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} hf'**
  String savedWeeksAgo(int n);

  /// No description provided for @listingSoldBadge.
  ///
  /// In tr, this message translates to:
  /// **'SATILDI'**
  String get listingSoldBadge;

  /// No description provided for @listingSoldMeta.
  ///
  /// In tr, this message translates to:
  /// **'Satıldı · {date} · artık işlem yapılamaz'**
  String listingSoldMeta(String date);

  /// No description provided for @communityActiveListings.
  ///
  /// In tr, this message translates to:
  /// **'{n} aktif ilan'**
  String communityActiveListings(int n);

  /// No description provided for @favoritesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerim'**
  String get favoritesTitle;

  /// No description provided for @favoritesBack.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa\'ya dön'**
  String get favoritesBack;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz favori ilanın yok'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'İlgini çeken ilanları kaydet, sonra buradan kolayca ulaş.'**
  String get favoritesEmptyBody;

  /// No description provided for @favoritesExplore.
  ///
  /// In tr, this message translates to:
  /// **'İlanları keşfet'**
  String get favoritesExplore;

  /// No description provided for @favoriteRemovedSnack.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” favorilerden kaldırıldı'**
  String favoriteRemovedSnack(String title);

  /// No description provided for @undo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get undo;

  /// No description provided for @sortTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sırala'**
  String get sortTitle;

  /// No description provided for @sortFreeFirst.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsizler önce'**
  String get sortFreeFirst;

  /// No description provided for @filterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele'**
  String get filterTitle;

  /// No description provided for @filterClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get filterClear;

  /// No description provided for @filterShowResults.
  ///
  /// In tr, this message translates to:
  /// **'{n} sonucu göster'**
  String filterShowResults(int n);

  /// No description provided for @communitySelectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk seç'**
  String get communitySelectTitle;

  /// No description provided for @communitySelectBody.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfada yalnızca seçtiğin topluluğun ilanları görünür.'**
  String get communitySelectBody;

  /// No description provided for @respondHaveIt.
  ///
  /// In tr, this message translates to:
  /// **'Bende Var'**
  String get respondHaveIt;

  /// No description provided for @comingSoonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu özellik henüz hazır değil.'**
  String get comingSoonBody;

  /// No description provided for @comingSoonSnack.
  ///
  /// In tr, this message translates to:
  /// **'Bu özellik yakında geliyor.'**
  String get comingSoonSnack;

  /// No description provided for @categoryBook.
  ///
  /// In tr, this message translates to:
  /// **'Ders kitabı'**
  String get categoryBook;

  /// No description provided for @categoryElectronics.
  ///
  /// In tr, this message translates to:
  /// **'Elektronik'**
  String get categoryElectronics;

  /// No description provided for @categoryDorm.
  ///
  /// In tr, this message translates to:
  /// **'Yurt eşyası'**
  String get categoryDorm;

  /// No description provided for @categorySports.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get categorySports;

  /// No description provided for @conditionNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get conditionNew;

  /// No description provided for @conditionLightlyUsed.
  ///
  /// In tr, this message translates to:
  /// **'Az kullanılmış'**
  String get conditionLightlyUsed;

  /// No description provided for @conditionUsed.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılmış'**
  String get conditionUsed;

  /// No description provided for @modeLend.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç'**
  String get modeLend;

  /// No description provided for @modeSell.
  ///
  /// In tr, this message translates to:
  /// **'Satılık'**
  String get modeSell;

  /// No description provided for @priceFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get priceFree;

  /// No description provided for @pricePaid.
  ///
  /// In tr, this message translates to:
  /// **'Ücretli'**
  String get pricePaid;

  /// No description provided for @priceDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get priceDaily;

  /// No description provided for @priceTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get priceTotal;

  /// No description provided for @priceHint.
  ///
  /// In tr, this message translates to:
  /// **'Tutar (₺)'**
  String get priceHint;

  /// No description provided for @urgencyUrgent.
  ///
  /// In tr, this message translates to:
  /// **'Acil'**
  String get urgencyUrgent;

  /// No description provided for @urgencyThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get urgencyThisWeek;

  /// No description provided for @urgencyFlexible.
  ///
  /// In tr, this message translates to:
  /// **'Esnek'**
  String get urgencyFlexible;

  /// No description provided for @detailTitleListing.
  ///
  /// In tr, this message translates to:
  /// **'İlan detayı'**
  String get detailTitleListing;

  /// No description provided for @detailTitleNeed.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaç detayı'**
  String get detailTitleNeed;

  /// No description provided for @badgeIlan.
  ///
  /// In tr, this message translates to:
  /// **'İLAN'**
  String get badgeIlan;

  /// No description provided for @badgeNeed.
  ///
  /// In tr, this message translates to:
  /// **'İHTİYAÇ'**
  String get badgeNeed;

  /// No description provided for @badgeIlanLarge.
  ///
  /// In tr, this message translates to:
  /// **'İLAN · VERİYORUM'**
  String get badgeIlanLarge;

  /// No description provided for @badgeNeedLarge.
  ///
  /// In tr, this message translates to:
  /// **'İHTİYAÇ · ARIYORUM'**
  String get badgeNeedLarge;

  /// No description provided for @statusPublished.
  ///
  /// In tr, this message translates to:
  /// **'YAYINDA'**
  String get statusPublished;

  /// No description provided for @statusPublishedShort.
  ///
  /// In tr, this message translates to:
  /// **'Yayında'**
  String get statusPublishedShort;

  /// No description provided for @rowCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get rowCategory;

  /// No description provided for @rowCondition.
  ///
  /// In tr, this message translates to:
  /// **'Ürün durumu'**
  String get rowCondition;

  /// No description provided for @rowMode.
  ///
  /// In tr, this message translates to:
  /// **'Veriliş şekli'**
  String get rowMode;

  /// No description provided for @rowPrice.
  ///
  /// In tr, this message translates to:
  /// **'Ücret'**
  String get rowPrice;

  /// No description provided for @rowAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Müsait'**
  String get rowAvailable;

  /// No description provided for @rowNeededWhen.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman lazım'**
  String get rowNeededWhen;

  /// No description provided for @rowUrgency.
  ///
  /// In tr, this message translates to:
  /// **'Aciliyet'**
  String get rowUrgency;

  /// No description provided for @rowCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk'**
  String get rowCommunity;

  /// No description provided for @favorite.
  ///
  /// In tr, this message translates to:
  /// **'Favorile'**
  String get favorite;

  /// No description provided for @favorited.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerde'**
  String get favorited;

  /// No description provided for @actionBorrow.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç iste'**
  String get actionBorrow;

  /// No description provided for @actionBuy.
  ///
  /// In tr, this message translates to:
  /// **'Satın al'**
  String get actionBuy;

  /// No description provided for @share.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get share;

  /// No description provided for @createIlanTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bende var'**
  String get createIlanTitle;

  /// No description provided for @createIlanSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Elindeki eşyayı ödünç ver'**
  String get createIlanSubtitle;

  /// No description provided for @createNeedTitle.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacım var'**
  String get createNeedTitle;

  /// No description provided for @createNeedSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın eşyayı ödünç al'**
  String get createNeedSubtitle;

  /// No description provided for @newListingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ilan'**
  String get newListingTitle;

  /// No description provided for @newNeedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ihtiyaç'**
  String get newNeedTitle;

  /// No description provided for @sectionItem.
  ///
  /// In tr, this message translates to:
  /// **'Eşya bilgileri'**
  String get sectionItem;

  /// No description provided for @sectionTerms.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç koşulları'**
  String get sectionTerms;

  /// No description provided for @fieldPhotos.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar *'**
  String get fieldPhotos;

  /// No description provided for @photoAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get photoAdd;

  /// No description provided for @fieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşya adı *'**
  String get fieldTitle;

  /// No description provided for @fieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori *'**
  String get fieldCategory;

  /// No description provided for @fieldCondition.
  ///
  /// In tr, this message translates to:
  /// **'Ürün durumu *'**
  String get fieldCondition;

  /// No description provided for @fieldDescription.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get fieldDescription;

  /// No description provided for @fieldAvailability.
  ///
  /// In tr, this message translates to:
  /// **'Müsaitlik tarihleri *'**
  String get fieldAvailability;

  /// No description provided for @fieldNeededWhen.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman lazım? *'**
  String get fieldNeededWhen;

  /// No description provided for @fieldMode.
  ///
  /// In tr, this message translates to:
  /// **'Veriliş şekli'**
  String get fieldMode;

  /// No description provided for @fieldUrgency.
  ///
  /// In tr, this message translates to:
  /// **'Aciliyet *'**
  String get fieldUrgency;

  /// No description provided for @fieldPrice.
  ///
  /// In tr, this message translates to:
  /// **'Ücret *'**
  String get fieldPrice;

  /// No description provided for @datePick.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get datePick;

  /// No description provided for @errorRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan boş bırakılamaz.'**
  String get errorRequired;

  /// No description provided for @errorChoose.
  ///
  /// In tr, this message translates to:
  /// **'Bir seçenek seç.'**
  String get errorChoose;

  /// No description provided for @errorDates.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç ve bitiş tarihini seç; bitiş başlangıçtan önce olamaz.'**
  String get errorDates;

  /// No description provided for @errorPrice.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir.'**
  String get errorPrice;

  /// No description provided for @publish.
  ///
  /// In tr, this message translates to:
  /// **'Yayınla'**
  String get publish;

  /// No description provided for @publishedTitleListing.
  ///
  /// In tr, this message translates to:
  /// **'İlanın yayınlandı'**
  String get publishedTitleListing;

  /// No description provided for @publishedBodyListing.
  ///
  /// In tr, this message translates to:
  /// **'İlanın, seçilen toplulukların İlanlar sekmesinde görünür. Biri \"İhtiyacım Var\" dediğinde bildirim alırsın.'**
  String get publishedBodyListing;

  /// No description provided for @publishedTitleNeed.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacın yayınlandı'**
  String get publishedTitleNeed;

  /// No description provided for @publishedBodyNeed.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacın, seçilen toplulukların İhtiyaçlar sekmesinde görünür. Biri \"Bende Var\" dediğinde bildirim alırsın.'**
  String get publishedBodyNeed;

  /// No description provided for @view.
  ///
  /// In tr, this message translates to:
  /// **'Görüntüle'**
  String get view;

  /// No description provided for @backToHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfaya dön'**
  String get backToHome;

  /// No description provided for @messagesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get messagesTitle;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @filterUnread.
  ///
  /// In tr, this message translates to:
  /// **'Okunmamış'**
  String get filterUnread;

  /// No description provided for @filterActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get filterActive;

  /// No description provided for @filterPast.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get filterPast;

  /// No description provided for @emptyMessages.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesajın yok.'**
  String get emptyMessages;

  /// No description provided for @respondedNeedIt.
  ///
  /// In tr, this message translates to:
  /// **'“İhtiyacım Var” dedi'**
  String get respondedNeedIt;

  /// No description provided for @respondedHaveIt.
  ///
  /// In tr, this message translates to:
  /// **'“Bende Var” dedi'**
  String get respondedHaveIt;

  /// No description provided for @bubbleNeedIt.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacım Var'**
  String get bubbleNeedIt;

  /// No description provided for @bubbleHaveIt.
  ///
  /// In tr, this message translates to:
  /// **'Bende Var'**
  String get bubbleHaveIt;

  /// No description provided for @accepted.
  ///
  /// In tr, this message translates to:
  /// **'Kabul edildi'**
  String get accepted;

  /// No description provided for @agreementSummary.
  ///
  /// In tr, this message translates to:
  /// **'Anlaşma özeti'**
  String get agreementSummary;

  /// No description provided for @agreementDetail.
  ///
  /// In tr, this message translates to:
  /// **'Anlaşma detayı'**
  String get agreementDetail;

  /// No description provided for @messageHint.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj yaz'**
  String get messageHint;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @sendMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj gönder'**
  String get sendMessage;

  /// No description provided for @notificationsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü oku'**
  String get markAllRead;

  /// No description provided for @sectionUpcomingReturns.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan iadeler'**
  String get sectionUpcomingReturns;

  /// No description provided for @sectionToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get sectionToday;

  /// No description provided for @sectionThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get sectionThisWeek;

  /// No description provided for @daysLate.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün gecikti'**
  String daysLate(int n);

  /// No description provided for @tomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get tomorrow;

  /// No description provided for @notifOverdueBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} adlı kişiye iade etmen gerekiyordu.'**
  String notifOverdueBody(String name);

  /// No description provided for @notifDueSoonBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} sana iade edecek.'**
  String notifDueSoonBody(String name);

  /// No description provided for @actionReturned.
  ///
  /// In tr, this message translates to:
  /// **'İade ettim'**
  String get actionReturned;

  /// No description provided for @actionMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj at'**
  String get actionMessage;

  /// No description provided for @notifResponseRest.
  ///
  /// In tr, this message translates to:
  /// **'“{item}” ilanına “İhtiyacım Var” dedi'**
  String notifResponseRest(String item);

  /// No description provided for @notifMessageRest.
  ///
  /// In tr, this message translates to:
  /// **'mesaj gönderdi: “{text}”'**
  String notifMessageRest(String text);

  /// No description provided for @notifAcceptedRest.
  ///
  /// In tr, this message translates to:
  /// **'“{item}” için ihtiyacını kabul etti'**
  String notifAcceptedRest(String item);

  /// No description provided for @emptyNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bildirimin yok.'**
  String get emptyNotifications;

  /// No description provided for @profileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @edit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// No description provided for @statRating.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get statRating;

  /// No description provided for @statTransactions.
  ///
  /// In tr, this message translates to:
  /// **'İşlem'**
  String get statTransactions;

  /// No description provided for @statOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Zamanında'**
  String get statOnTime;

  /// No description provided for @sectionPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyenler'**
  String get sectionPending;

  /// No description provided for @pendingNewResponses.
  ///
  /// In tr, this message translates to:
  /// **'{n} yeni karşılık'**
  String pendingNewResponses(int n);

  /// No description provided for @pendingHandover.
  ///
  /// In tr, this message translates to:
  /// **'Teslim al'**
  String get pendingHandover;

  /// No description provided for @loansTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ödünçlerim'**
  String get loansTitle;

  /// No description provided for @borrowed.
  ///
  /// In tr, this message translates to:
  /// **'Aldıklarım'**
  String get borrowed;

  /// No description provided for @lent.
  ///
  /// In tr, this message translates to:
  /// **'Verdiklerim'**
  String get lent;

  /// No description provided for @themeAndLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Tema ve dil'**
  String get themeAndLanguage;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapılsın mı?'**
  String get logoutTitle;

  /// No description provided for @logoutLine1.
  ///
  /// In tr, this message translates to:
  /// **'Hesabından çıkacaksın.'**
  String get logoutLine1;

  /// No description provided for @statusOnLoan.
  ///
  /// In tr, this message translates to:
  /// **'Ödünçte'**
  String get statusOnLoan;

  /// No description provided for @statusAwaiting.
  ///
  /// In tr, this message translates to:
  /// **'Teslim bekleniyor'**
  String get statusAwaiting;

  /// No description provided for @statusReturned.
  ///
  /// In tr, this message translates to:
  /// **'İade edildi'**
  String get statusReturned;

  /// No description provided for @actionReturn.
  ///
  /// In tr, this message translates to:
  /// **'İade et'**
  String get actionReturn;

  /// No description provided for @actionEarlyReturn.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade'**
  String get actionEarlyReturn;

  /// No description provided for @actionScanQr.
  ///
  /// In tr, this message translates to:
  /// **'QR okut'**
  String get actionScanQr;

  /// No description provided for @actionShowQr.
  ///
  /// In tr, this message translates to:
  /// **'QR göster'**
  String get actionShowQr;

  /// No description provided for @qrScan.
  ///
  /// In tr, this message translates to:
  /// **'QR tara'**
  String get qrScan;

  /// No description provided for @sheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm ve dil'**
  String get sheetTitle;

  /// No description provided for @themeHeading.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get themeHeading;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @languageHeading.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get languageHeading;

  /// No description provided for @languageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get languageSystem;

  /// No description provided for @languageTr.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageTr;

  /// No description provided for @languageEn.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @timeNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi'**
  String get timeNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} dk önce'**
  String timeMinutesAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} sa önce'**
  String timeHoursAgo(int n);

  /// No description provided for @timeDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün önce'**
  String timeDaysAgo(int n);

  /// No description provided for @timeYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get timeYesterday;

  /// No description provided for @signupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Okul e-postanla başla'**
  String get signupTitle;

  /// No description provided for @signupExit.
  ///
  /// In tr, this message translates to:
  /// **'Kayıttan çık'**
  String get signupExit;

  /// No description provided for @stepAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get stepAccount;

  /// No description provided for @stepVerify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama'**
  String get stepVerify;

  /// No description provided for @stepName.
  ///
  /// In tr, this message translates to:
  /// **'Adın'**
  String get stepName;

  /// No description provided for @signupJoinCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Okul topluluğuna katılacaksın'**
  String get signupJoinCommunity;

  /// No description provided for @signupNewCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Topluluğun ilk kayıtla açılacak'**
  String get signupNewCommunity;

  /// No description provided for @signupPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'Şifre belirle'**
  String get signupPasswordHint;

  /// No description provided for @signupPasswordRule.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter, bir harf ve bir rakam.'**
  String get signupPasswordRule;

  /// No description provided for @errorPasswordWeak.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter, bir harf ve bir rakam.'**
  String get errorPasswordWeak;

  /// No description provided for @errorTermsRequired.
  ///
  /// In tr, this message translates to:
  /// **'Şartları kabul et.'**
  String get errorTermsRequired;

  /// No description provided for @errorEmailInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta zaten kayıtlı.'**
  String get errorEmailInUse;

  /// No description provided for @termsLead.
  ///
  /// In tr, this message translates to:
  /// **''**
  String get termsLead;

  /// No description provided for @termsLink.
  ///
  /// In tr, this message translates to:
  /// **'Şartları'**
  String get termsLink;

  /// No description provided for @termsMid.
  ///
  /// In tr, this message translates to:
  /// **' ve '**
  String get termsMid;

  /// No description provided for @privacyLink.
  ///
  /// In tr, this message translates to:
  /// **'gizliliği'**
  String get privacyLink;

  /// No description provided for @termsTail.
  ///
  /// In tr, this message translates to:
  /// **' kabul ediyorum.'**
  String get termsTail;

  /// No description provided for @haveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın var mı?'**
  String get haveAccount;

  /// No description provided for @sentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı gönderdik'**
  String get sentTitle;

  /// No description provided for @sentInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıya tıkla, sonra buraya dön.'**
  String get sentInstruction;

  /// No description provided for @sentWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama bekleniyor'**
  String get sentWaiting;

  /// No description provided for @openMailApp.
  ///
  /// In tr, this message translates to:
  /// **'Mail uygulamasını aç'**
  String get openMailApp;

  /// No description provided for @clickedLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıya tıkladım'**
  String get clickedLink;

  /// No description provided for @resendIn.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder ({time})'**
  String resendIn(String time);

  /// No description provided for @resendLink.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder'**
  String get resendLink;

  /// No description provided for @fixEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-postayı düzelt'**
  String get fixEmail;

  /// No description provided for @notVerifiedYet.
  ///
  /// In tr, this message translates to:
  /// **'E-postan henüz doğrulanmadı.'**
  String get notVerifiedYet;

  /// No description provided for @linkResent.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı tekrar gönderildi.'**
  String get linkResent;

  /// No description provided for @nameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Adın ne?'**
  String get nameTitle;

  /// No description provided for @nameSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Diğer kullanıcılar seni bu adla görecek.'**
  String get nameSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In tr, this message translates to:
  /// **'Adını ve soyadını yaz'**
  String get nameHint;

  /// No description provided for @errorNameEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Adını gir.'**
  String get errorNameEmpty;

  /// No description provided for @finish.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get finish;

  /// No description provided for @expiredTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantının süresi doldu'**
  String get expiredTitle;

  /// No description provided for @sendNewLink.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bağlantı gönder'**
  String get sendNewLink;

  /// No description provided for @legalTermsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım şartları'**
  String get legalTermsTitle;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsBody.
  ///
  /// In tr, this message translates to:
  /// **'Bende Var, aynı okulda ya da yurtta bulunan kişilerin birbirinin ihtiyacını ödünç alıp vererek karşıladığı bir topluluk uygulamasıdır.\n\n1. Hesap\nKurum e-postanla kayıt olursun ve okulunun topluluğuna katılırsın. Hesabının güvenliğinden sen sorumlusun.\n\n2. İlan ve ihtiyaç\nİlanlar eşyanı ödünç vermek, ihtiyaçlar ise bir eşya aramak içindir. Paylaştığın bilgilerin doğru olması gerekir.\n\n3. Ödünç alma ve verme\nTaraflar teslim yeri, süre ve koşullar üzerinde mesajlaşarak anlaşır. Uygulamada ödeme alınmaz. Eşyayı zamanında ve aldığın durumda iade etmek ödünç alan kişinin sorumluluğundadır.\n\n4. Davranış\nDiğer kullanıcılara saygılı davranırsın. Yasa dışı, tehlikeli ya da başkalarına ait eşyaları paylaşamazsın.\n\n5. Hesabın kapatılması\nBu şartları ihlal eden hesaplar kapatılabilir.\n\nBu metin örnek amaçlıdır ve nihai hukuki metin değildir.'**
  String get legalTermsBody;

  /// No description provided for @legalPrivacyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu politika, Bende Var\'ın hangi bilgileri neden kullandığını açıklar.\n\n1. Topladığımız bilgiler\nKurum e-posta adresin, adın, paylaştığın ilanlar ve ihtiyaçlar, mesajların ve puanlamaların.\n\n2. Bilgileri nasıl kullanırız\nSeni okulunun topluluğuyla eşleştirmek, ödünç alma ve verme süreçlerini yürütmek, iade hatırlatmaları göndermek ve uygulamayı geliştirmek için kullanırız.\n\n3. Paylaşım\nAdın ve ilanların yalnızca topluluğundaki kullanıcılara görünür. Bilgilerini üçüncü kişilere satmayız.\n\n4. Saklama ve silme\nHesabını kapattığında kişisel bilgilerin silinir.\n\n5. Haklar\nBilgilerine erişmeyi, düzeltmeyi ve silmeyi isteyebilirsin.\n\nBu metin örnek amaçlıdır ve nihai hukuki metin değildir.'**
  String get legalPrivacyBody;

  /// No description provided for @forgotTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni mi unuttun?'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı yaz, sana bir bağlantı gönderelim.'**
  String get forgotSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı gönder'**
  String get sendResetLink;

  /// No description provided for @resetSentInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıya tıkla, sonra buraya dön.'**
  String get resetSentInstruction;

  /// No description provided for @resetSentInstructionFirebase.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıya tıkla, yeni şifreni orada belirle, sonra giriş yap.'**
  String get resetSentInstructionFirebase;

  /// No description provided for @backToLogin.
  ///
  /// In tr, this message translates to:
  /// **'Girişe dön'**
  String get backToLogin;

  /// No description provided for @noMailApp.
  ///
  /// In tr, this message translates to:
  /// **'Mail uygulaması bulunamadı.'**
  String get noMailApp;

  /// No description provided for @resetExpired.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantının süresi doldu, yenisini iste.'**
  String get resetExpired;

  /// No description provided for @newPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre belirle'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifreni gir'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifreyi tekrar gir'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'Şifreni tekrar yaz'**
  String get confirmPasswordHint;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler eşleşmiyor.'**
  String get errorPasswordMismatch;

  /// No description provided for @savePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi kaydet'**
  String get savePassword;

  /// No description provided for @passwordUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Şifren güncellendi.'**
  String get passwordUpdated;

  /// No description provided for @myCommunities.
  ///
  /// In tr, this message translates to:
  /// **'Topluluklarım'**
  String get myCommunities;

  /// No description provided for @notificationSettings.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim ayarları'**
  String get notificationSettings;

  /// No description provided for @privacySupport.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve destek'**
  String get privacySupport;

  /// No description provided for @notifMessages.
  ///
  /// In tr, this message translates to:
  /// **'Yeni mesajlar'**
  String get notifMessages;

  /// No description provided for @notifMessagesDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sana mesaj geldiğinde'**
  String get notifMessagesDesc;

  /// No description provided for @notifResponses.
  ///
  /// In tr, this message translates to:
  /// **'Yeni karşılıklar'**
  String get notifResponses;

  /// No description provided for @notifResponsesDesc.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacına biri “Bende var” dediğinde'**
  String get notifResponsesDesc;

  /// No description provided for @notifReminders.
  ///
  /// In tr, this message translates to:
  /// **'İade hatırlatması'**
  String get notifReminders;

  /// No description provided for @notifRemindersDesc.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç aldığın ya da verdiğin eşyanın iade günü yaklaşınca'**
  String get notifRemindersDesc;

  /// No description provided for @notifRemindWhen.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman hatırlatalım?'**
  String get notifRemindWhen;

  /// No description provided for @notifRemindTwoDays.
  ///
  /// In tr, this message translates to:
  /// **'İade gününden 2 gün önce'**
  String get notifRemindTwoDays;

  /// No description provided for @notifRemindDayBefore.
  ///
  /// In tr, this message translates to:
  /// **'1 gün önce ve iade günü'**
  String get notifRemindDayBefore;

  /// No description provided for @notifRemindDayOf.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca iade günü'**
  String get notifRemindDayOf;

  /// No description provided for @blockedAccounts.
  ///
  /// In tr, this message translates to:
  /// **'Engellenenler'**
  String get blockedAccounts;

  /// No description provided for @helpSupport.
  ///
  /// In tr, this message translates to:
  /// **'Yardım ve destek'**
  String get helpSupport;

  /// No description provided for @blockedEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Engellediğin hesap yok.'**
  String get blockedEmpty;

  /// No description provided for @unblock.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldır'**
  String get unblock;

  /// No description provided for @unblockTitle.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldırmak istiyor musun?'**
  String get unblockTitle;

  /// No description provided for @unblockLine1.
  ///
  /// In tr, this message translates to:
  /// **'{name} sana yeniden mesaj gönderebilir.'**
  String unblockLine1(String name);

  /// No description provided for @unblockLine2.
  ///
  /// In tr, this message translates to:
  /// **'Onun ilanlarını ve ihtiyaçlarını yeniden görürsün.'**
  String get unblockLine2;

  /// No description provided for @unblocked.
  ///
  /// In tr, this message translates to:
  /// **'Engel kaldırıldı.'**
  String get unblocked;

  /// No description provided for @communitiesSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk ara'**
  String get communitiesSearchHint;

  /// No description provided for @communitiesMine.
  ///
  /// In tr, this message translates to:
  /// **'Topluluklarım'**
  String get communitiesMine;

  /// No description provided for @communitiesResults.
  ///
  /// In tr, this message translates to:
  /// **'Arama sonuçları'**
  String get communitiesResults;

  /// No description provided for @communitiesNoResults.
  ///
  /// In tr, this message translates to:
  /// **'Bu aramaya uygun topluluk bulunamadı.'**
  String get communitiesNoResults;

  /// No description provided for @communityMembers.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 üye} other{{count} üye}}'**
  String communityMembers(int count);

  /// No description provided for @communityFounderBadge.
  ///
  /// In tr, this message translates to:
  /// **'Kurucu'**
  String get communityFounderBadge;

  /// No description provided for @communityNewBadge.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get communityNewBadge;

  /// No description provided for @communityJoin.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get communityJoin;

  /// No description provided for @communityMember.
  ///
  /// In tr, this message translates to:
  /// **'Üyesin'**
  String get communityMember;

  /// No description provided for @communityJoined.
  ///
  /// In tr, this message translates to:
  /// **'Topluluğa katıldın.'**
  String get communityJoined;

  /// No description provided for @communityLeave.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıl'**
  String get communityLeave;

  /// No description provided for @joinWithCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla katıl'**
  String get joinWithCode;

  /// No description provided for @createCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk oluştur'**
  String get createCommunity;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla katıl'**
  String get inviteCodeTitle;

  /// No description provided for @inviteCodeHint.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get inviteCodeHint;

  /// No description provided for @inviteCodeInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod geçerli değil. Kodu kontrol edip tekrar dene.'**
  String get inviteCodeInvalid;

  /// No description provided for @inviteCodeAlready.
  ///
  /// In tr, this message translates to:
  /// **'Bu topluluğun zaten üyesisin.'**
  String get inviteCodeAlready;

  /// No description provided for @inviteCodeSuccessTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluğa katıldın'**
  String get inviteCodeSuccessTitle;

  /// No description provided for @inviteCodeSuccessBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} topluluğuna katıldın.'**
  String inviteCodeSuccessBody(String name);

  /// No description provided for @done.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get done;

  /// No description provided for @createCommunityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk oluştur'**
  String get createCommunityTitle;

  /// No description provided for @communityNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk adı'**
  String get communityNameLabel;

  /// No description provided for @communityNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Kamp Kulübü'**
  String get communityNameHint;

  /// No description provided for @communityNameError.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk adı en az 3 karakter olmalı.'**
  String get communityNameError;

  /// No description provided for @communityNameAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad kullanılabilir.'**
  String get communityNameAvailable;

  /// No description provided for @communityNameTaken.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad zaten kullanılıyor.'**
  String get communityNameTaken;

  /// No description provided for @communityCreateSubmit.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get communityCreateSubmit;

  /// No description provided for @communityVisibilityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kim görebilir?'**
  String get communityVisibilityLabel;

  /// No description provided for @visibilityOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get visibilityOpen;

  /// No description provided for @visibilityOpenDesc.
  ///
  /// In tr, this message translates to:
  /// **'Herkes adıyla arayıp katılabilir.'**
  String get visibilityOpenDesc;

  /// No description provided for @visibilitySchool.
  ///
  /// In tr, this message translates to:
  /// **'Okula özel'**
  String get visibilitySchool;

  /// No description provided for @visibilitySchoolDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sadece okulundaki kişiler adıyla arayıp katılabilir.'**
  String get visibilitySchoolDesc;

  /// No description provided for @visibilitySecret.
  ///
  /// In tr, this message translates to:
  /// **'Gizli'**
  String get visibilitySecret;

  /// No description provided for @visibilitySecretDesc.
  ///
  /// In tr, this message translates to:
  /// **'Aramada çıkmaz. Sadece davet koduyla girilir.'**
  String get visibilitySecretDesc;

  /// No description provided for @visibilityOpenHint.
  ///
  /// In tr, this message translates to:
  /// **'Açık: herkes adıyla arayıp katılabilir.'**
  String get visibilityOpenHint;

  /// No description provided for @visibilitySchoolHint.
  ///
  /// In tr, this message translates to:
  /// **'Okula özel: sadece okulundaki kişiler adıyla arayıp katılabilir.'**
  String get visibilitySchoolHint;

  /// No description provided for @visibilitySecretHint.
  ///
  /// In tr, this message translates to:
  /// **'Gizli: aramada çıkmaz, sadece davet koduyla girilir.'**
  String get visibilitySecretHint;

  /// No description provided for @communityCreated.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk oluşturuldu.'**
  String get communityCreated;

  /// No description provided for @founderActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kurucu işlemleri'**
  String get founderActionsTitle;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu kopyalandı.'**
  String get inviteCodeCopied;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get inviteCodeLabel;

  /// No description provided for @inviteCodeAfterSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedince davet kodu oluşturulur.'**
  String get inviteCodeAfterSave;

  /// No description provided for @inviteCopyAction.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get inviteCopyAction;

  /// No description provided for @inviteShareAction.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get inviteShareAction;

  /// No description provided for @inviteShareCopied.
  ///
  /// In tr, this message translates to:
  /// **'Davet metni kopyalandı.'**
  String get inviteShareCopied;

  /// No description provided for @inviteShareText.
  ///
  /// In tr, this message translates to:
  /// **'“{name}” topluluğuna katıl! Bende Var uygulamasında “Davet koduyla katıl” bölümüne {code} kodunu gir.'**
  String inviteShareText(String name, String code);

  /// No description provided for @deleteCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Topluluğu sil'**
  String get deleteCommunity;

  /// No description provided for @deleteCommunityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluğu silmek istiyor musun?'**
  String get deleteCommunityTitle;

  /// No description provided for @deleteCommunityLine1.
  ///
  /// In tr, this message translates to:
  /// **'{name} topluluğu ve üyelikler kalıcı olarak silinir.'**
  String deleteCommunityLine1(String name);

  /// No description provided for @deleteCommunityLine2.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get deleteCommunityLine2;

  /// No description provided for @communityDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Topluluk silindi.'**
  String get communityDeleted;

  /// No description provided for @leaveCommunityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Topluluktan ayrılmak istiyor musun?'**
  String get leaveCommunityTitle;

  /// No description provided for @leaveCommunityLine1.
  ///
  /// In tr, this message translates to:
  /// **'{name} topluluğundan ayrılırsan ilanlarını ve ihtiyaçlarını orada göremezsin.'**
  String leaveCommunityLine1(String name);

  /// No description provided for @leaveCommunityLine2.
  ///
  /// In tr, this message translates to:
  /// **'İstersen sonra yeniden katılabilirsin.'**
  String get leaveCommunityLine2;

  /// No description provided for @communityLeft.
  ///
  /// In tr, this message translates to:
  /// **'Topluluktan ayrıldın.'**
  String get communityLeft;

  /// No description provided for @emailAsciiHint.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe karakter ve büyük harfi düzelttik.'**
  String get emailAsciiHint;

  /// No description provided for @doneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldin, {name}!'**
  String doneTitle(String name);

  /// No description provided for @doneSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{community} topluluğuna katıldın.'**
  String doneSubtitle(String community);

  /// No description provided for @doneSlogan.
  ///
  /// In tr, this message translates to:
  /// **'Elinde olanı paylaş, ihtiyacın olanı bul.'**
  String get doneSlogan;

  /// No description provided for @doneStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get doneStart;

  /// No description provided for @rememberMe.
  ///
  /// In tr, this message translates to:
  /// **'Beni hatırla'**
  String get rememberMe;

  /// No description provided for @loadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yüklenemedi. Bağlantını kontrol edip tekrar dene.'**
  String get loadFailed;

  /// No description provided for @actionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı.'**
  String get actionFailed;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @stepSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{label} ({step}/{total})'**
  String stepSemantics(String label, int step, int total);

  /// No description provided for @inviteContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get inviteContinue;

  /// No description provided for @helpIntro.
  ///
  /// In tr, this message translates to:
  /// **'Takıldığın bir şey mi var? Sık sorulanlara göz at.'**
  String get helpIntro;

  /// No description provided for @helpQ1.
  ///
  /// In tr, this message translates to:
  /// **'Bir topluluğa nasıl katılırım?'**
  String get helpQ1;

  /// No description provided for @helpA1.
  ///
  /// In tr, this message translates to:
  /// **'Okul topluluğuna kurum e-postanla otomatik katılırsın. Diğerlerini Topluluklarım\'da arayabilir ya da 6 haneli davet koduyla katılabilirsin.'**
  String get helpA1;

  /// No description provided for @helpQ2.
  ///
  /// In tr, this message translates to:
  /// **'Beni hatırla ne işe yarar?'**
  String get helpQ2;

  /// No description provided for @helpA2.
  ///
  /// In tr, this message translates to:
  /// **'Açıkken uygulamayı kapatıp açınca giriş yapmadan devam edersin. Çıkış yapınca unutulur.'**
  String get helpA2;

  /// No description provided for @helpQ3.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum, ne yapmalıyım?'**
  String get helpQ3;

  /// No description provided for @helpA3.
  ///
  /// In tr, this message translates to:
  /// **'Giriş ekranında \"Şifremi unuttum\"a dokun; e-postana bir yenileme bağlantısı gönderelim.'**
  String get helpA3;

  /// No description provided for @helpContact.
  ///
  /// In tr, this message translates to:
  /// **'Hâlâ çözemedin mi? Bize yaz:'**
  String get helpContact;

  /// No description provided for @helpContactEmail.
  ///
  /// In tr, this message translates to:
  /// **'destek@bendevar.app'**
  String get helpContactEmail;

  /// No description provided for @profileVerified.
  ///
  /// In tr, this message translates to:
  /// **'Kurum e-postası doğrulandı'**
  String get profileVerified;

  /// No description provided for @profileSeeAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör'**
  String get profileSeeAll;

  /// No description provided for @profileMenuNeeds.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçlarım ve karşılıklar'**
  String get profileMenuNeeds;

  /// No description provided for @profileMenuHistory.
  ///
  /// In tr, this message translates to:
  /// **'İşlem geçmişi'**
  String get profileMenuHistory;

  /// No description provided for @profileMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj'**
  String get profileMessage;

  /// No description provided for @profileEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profili düzenle'**
  String get profileEditTitle;

  /// No description provided for @profileChangePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get profileChangePhoto;

  /// No description provided for @profileDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm'**
  String get profileDepartment;

  /// No description provided for @profileBio.
  ///
  /// In tr, this message translates to:
  /// **'Kısa biyografi'**
  String get profileBio;

  /// No description provided for @profileBioCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} / {max}'**
  String profileBioCount(int count, int max);

  /// No description provided for @profileDeliveryPoints.
  ///
  /// In tr, this message translates to:
  /// **'Teslim noktaları'**
  String get profileDeliveryPoints;

  /// No description provided for @profileNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Adını yaz.'**
  String get profileNameRequired;

  /// No description provided for @profileSaved.
  ///
  /// In tr, this message translates to:
  /// **'Profilin güncellendi.'**
  String get profileSaved;

  /// No description provided for @reviewsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmelerim'**
  String get reviewsTitle;

  /// No description provided for @reviewCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} değerlendirme'**
  String reviewCount(int n);

  /// No description provided for @reviewLent.
  ///
  /// In tr, this message translates to:
  /// **'{item} ödünç verdi'**
  String reviewLent(String item);

  /// No description provided for @reviewBorrowed.
  ///
  /// In tr, this message translates to:
  /// **'{item} ödünç aldı'**
  String reviewBorrowed(String item);

  /// No description provided for @tagOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Zamanında iade'**
  String get tagOnTime;

  /// No description provided for @tagCareful.
  ///
  /// In tr, this message translates to:
  /// **'Özenli'**
  String get tagCareful;

  /// No description provided for @tagGoodCommunication.
  ///
  /// In tr, this message translates to:
  /// **'İletişimi iyi'**
  String get tagGoodCommunication;

  /// No description provided for @tagClean.
  ///
  /// In tr, this message translates to:
  /// **'Eşya temizdi'**
  String get tagClean;

  /// No description provided for @profileTransactions.
  ///
  /// In tr, this message translates to:
  /// **'{n} işlem'**
  String profileTransactions(int n);

  /// No description provided for @publicTabItems.
  ///
  /// In tr, this message translates to:
  /// **'İlanları'**
  String get publicTabItems;

  /// No description provided for @publicTabNeeds.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçları'**
  String get publicTabNeeds;

  /// No description provided for @publicTabReviews.
  ///
  /// In tr, this message translates to:
  /// **'Yorumlar'**
  String get publicTabReviews;

  /// No description provided for @publicDailyPrice.
  ///
  /// In tr, this message translates to:
  /// **'günlük {price}'**
  String publicDailyPrice(String price);

  /// No description provided for @publicHaveIt.
  ///
  /// In tr, this message translates to:
  /// **'Bende var'**
  String get publicHaveIt;

  /// No description provided for @publicNoItems.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ilanı yok.'**
  String get publicNoItems;

  /// No description provided for @publicNoNeeds.
  ///
  /// In tr, this message translates to:
  /// **'Açık ihtiyacı yok.'**
  String get publicNoNeeds;

  /// No description provided for @profileReportUser.
  ///
  /// In tr, this message translates to:
  /// **'Şikâyet et'**
  String get profileReportUser;

  /// No description provided for @profileBlockUser.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get profileBlockUser;

  /// No description provided for @loansEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Burada gösterilecek ödünç yok.'**
  String get loansEmpty;

  /// No description provided for @loansNothingToScan.
  ///
  /// In tr, this message translates to:
  /// **'Teslim bekleyen eşya yok.'**
  String get loansNothingToScan;

  /// No description provided for @dealHandover.
  ///
  /// In tr, this message translates to:
  /// **'Teslim'**
  String get dealHandover;

  /// No description provided for @dealTakeBack.
  ///
  /// In tr, this message translates to:
  /// **'İade al'**
  String get dealTakeBack;

  /// No description provided for @dealDueToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün iade'**
  String get dealDueToday;

  /// No description provided for @dealCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get dealCompleted;

  /// No description provided for @dealCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get dealCancelled;

  /// No description provided for @dealCancelledBefore.
  ///
  /// In tr, this message translates to:
  /// **'Teslimden önce'**
  String get dealCancelledBefore;

  /// No description provided for @earlyReturnWhen.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman?'**
  String get earlyReturnWhen;

  /// No description provided for @earlyReturnWhere.
  ///
  /// In tr, this message translates to:
  /// **'Nerede?'**
  String get earlyReturnWhere;

  /// No description provided for @earlyReturnOther.
  ///
  /// In tr, this message translates to:
  /// **'Başka zaman'**
  String get earlyReturnOther;

  /// No description provided for @earlyReturnSentSnack.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade isteği gönderildi.'**
  String get earlyReturnSentSnack;

  /// No description provided for @earlyReturnRequest.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade isteği'**
  String get earlyReturnRequest;

  /// No description provided for @earlyReturnSent.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade isteğin gönderildi'**
  String get earlyReturnSent;

  /// No description provided for @earlyReturnAccept.
  ///
  /// In tr, this message translates to:
  /// **'Erken iadeyi kabul et'**
  String get earlyReturnAccept;

  /// No description provided for @earlyReturnReject.
  ///
  /// In tr, this message translates to:
  /// **'Erken iadeyi reddet'**
  String get earlyReturnReject;

  /// No description provided for @earlyReturnAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade kabul edildi.'**
  String get earlyReturnAccepted;

  /// No description provided for @earlyReturnRejected.
  ///
  /// In tr, this message translates to:
  /// **'Erken iade reddedildi.'**
  String get earlyReturnRejected;

  /// No description provided for @dealDetailTitle.
  ///
  /// In tr, this message translates to:
  /// **'İşlem detayı'**
  String get dealDetailTitle;

  /// No description provided for @dealDetailShort.
  ///
  /// In tr, this message translates to:
  /// **'Detay'**
  String get dealDetailShort;

  /// No description provided for @dealNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem bulunamadı.'**
  String get dealNotFound;

  /// No description provided for @dealRoleBorrowed.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç aldın · {name}'**
  String dealRoleBorrowed(String name);

  /// No description provided for @dealRoleBorrowing.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç alıyorsun · {name}'**
  String dealRoleBorrowing(String name);

  /// No description provided for @dealRoleLent.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç verdin · {name}'**
  String dealRoleLent(String name);

  /// No description provided for @dealRoleLending.
  ///
  /// In tr, this message translates to:
  /// **'Ödünç veriyorsun · {name}'**
  String dealRoleLending(String name);

  /// No description provided for @dealLateDays.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti · {n} gün'**
  String dealLateDays(int n);

  /// No description provided for @dealOnLoanDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'Ödünçte · {n} gün kaldı'**
  String dealOnLoanDaysLeft(int n);

  /// No description provided for @dealOverdueBanner.
  ///
  /// In tr, this message translates to:
  /// **'İade tarihi geçti'**
  String get dealOverdueBanner;

  /// No description provided for @dealDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String dealDays(int n);

  /// No description provided for @dealPriceDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük {price}'**
  String dealPriceDaily(String price);

  /// No description provided for @dealPaymentCash.
  ///
  /// In tr, this message translates to:
  /// **'elden'**
  String get dealPaymentCash;

  /// No description provided for @dealPaymentIban.
  ///
  /// In tr, this message translates to:
  /// **'IBAN'**
  String get dealPaymentIban;

  /// No description provided for @dealStepAgreed.
  ///
  /// In tr, this message translates to:
  /// **'Anlaşıldı'**
  String get dealStepAgreed;

  /// No description provided for @dealStepHandover.
  ///
  /// In tr, this message translates to:
  /// **'Teslim'**
  String get dealStepHandover;

  /// No description provided for @dealStepReceived.
  ///
  /// In tr, this message translates to:
  /// **'Teslim alındı'**
  String get dealStepReceived;

  /// No description provided for @dealStepGiven.
  ///
  /// In tr, this message translates to:
  /// **'Teslim edildi'**
  String get dealStepGiven;

  /// No description provided for @dealStepReturn.
  ///
  /// In tr, this message translates to:
  /// **'İade'**
  String get dealStepReturn;

  /// No description provided for @dealReturnedLate.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün geç'**
  String dealReturnedLate(int n);

  /// No description provided for @dealReminderOn.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma açık'**
  String get dealReminderOn;

  /// No description provided for @dealReminderOff.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma kapalı'**
  String get dealReminderOff;

  /// No description provided for @dealRemind.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlat'**
  String get dealRemind;

  /// No description provided for @dealReminderSent.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma gönderildi.'**
  String get dealReminderSent;

  /// No description provided for @quoted.
  ///
  /// In tr, this message translates to:
  /// **'“{text}”'**
  String quoted(String text);

  /// No description provided for @reportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sorun bildir'**
  String get reportTitle;

  /// No description provided for @issueDamaged.
  ///
  /// In tr, this message translates to:
  /// **'Hasarlı / eksik'**
  String get issueDamaged;

  /// No description provided for @issueLate.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti'**
  String get issueLate;

  /// No description provided for @issueNoShow.
  ///
  /// In tr, this message translates to:
  /// **'Gelmedi'**
  String get issueNoShow;

  /// No description provided for @issueOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get issueOther;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (isteğe bağlı)'**
  String get reportDescriptionHint;

  /// No description provided for @reportAddPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get reportAddPhoto;

  /// No description provided for @reportSent.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin alındı.'**
  String get reportSent;

  /// No description provided for @needsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçlarım'**
  String get needsTitle;

  /// No description provided for @needsOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get needsOpen;

  /// No description provided for @needsClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapandı'**
  String get needsClosed;

  /// No description provided for @needsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Burada gösterilecek ihtiyaç yok.'**
  String get needsEmpty;

  /// No description provided for @needsResponseCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} karşılık'**
  String needsResponseCount(int n);

  /// No description provided for @needsNoResponses.
  ///
  /// In tr, this message translates to:
  /// **'Henüz karşılık yok'**
  String get needsNoResponses;

  /// No description provided for @needsNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get needsNew;

  /// No description provided for @needsNegotiating.
  ///
  /// In tr, this message translates to:
  /// **'Pazarlıkta'**
  String get needsNegotiating;

  /// No description provided for @needsReject.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get needsReject;

  /// No description provided for @needsNegotiate.
  ///
  /// In tr, this message translates to:
  /// **'Mesajla pazarlık'**
  String get needsNegotiate;

  /// No description provided for @needsAccept.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get needsAccept;

  /// No description provided for @needsRejected.
  ///
  /// In tr, this message translates to:
  /// **'Karşılık reddedildi.'**
  String get needsRejected;

  /// No description provided for @needsInChat.
  ///
  /// In tr, this message translates to:
  /// **'Mesajda sürüyor'**
  String get needsInChat;

  /// No description provided for @needsOpenChat.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get needsOpenChat;

  /// No description provided for @agreedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Anlaştınız!'**
  String get agreedTitle;

  /// No description provided for @agreedGoDetail.
  ///
  /// In tr, this message translates to:
  /// **'Detaya git'**
  String get agreedGoDetail;

  /// No description provided for @historyBorrowed.
  ///
  /// In tr, this message translates to:
  /// **'ödünç aldın'**
  String get historyBorrowed;

  /// No description provided for @historyLent.
  ///
  /// In tr, this message translates to:
  /// **'ödünç verdin'**
  String get historyLent;

  /// No description provided for @historyCancelled.
  ///
  /// In tr, this message translates to:
  /// **'iptal'**
  String get historyCancelled;

  /// No description provided for @historyEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tamamlanan işlem yok.'**
  String get historyEmpty;

  /// No description provided for @scanInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Kodu çerçeveye al'**
  String get scanInstruction;

  /// No description provided for @scanFlash.
  ///
  /// In tr, this message translates to:
  /// **'Fener'**
  String get scanFlash;

  /// No description provided for @scanSampleHandover.
  ///
  /// In tr, this message translates to:
  /// **'Teslim (örnek)'**
  String get scanSampleHandover;

  /// No description provided for @scanSampleReturn.
  ///
  /// In tr, this message translates to:
  /// **'İade (örnek)'**
  String get scanSampleReturn;

  /// No description provided for @codeEnterManually.
  ///
  /// In tr, this message translates to:
  /// **'Kodu elle gir'**
  String get codeEnterManually;

  /// No description provided for @codeConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get codeConfirm;

  /// No description provided for @codeDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get codeDelete;

  /// No description provided for @codeInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Kod geçersiz. Tekrar dene.'**
  String get codeInvalid;

  /// No description provided for @codeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Teslim / iade kodu'**
  String get codeTitle;

  /// No description provided for @codeExpired.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get codeExpired;

  /// No description provided for @codeRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Kodu yenile'**
  String get codeRefresh;

  /// No description provided for @codeHint.
  ///
  /// In tr, this message translates to:
  /// **'Karşı taraf okutunca tamamlanır'**
  String get codeHint;

  /// No description provided for @rateAction.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendir'**
  String get rateAction;

  /// No description provided for @rateEdit.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmeyi düzenle'**
  String get rateEdit;

  /// No description provided for @rateStars.
  ///
  /// In tr, this message translates to:
  /// **'{n} yıldız'**
  String rateStars(int n);

  /// No description provided for @rateComment.
  ///
  /// In tr, this message translates to:
  /// **'Yorum'**
  String get rateComment;

  /// No description provided for @rateCommentHint.
  ///
  /// In tr, this message translates to:
  /// **'Deneyimini kısaca yaz'**
  String get rateCommentHint;

  /// No description provided for @rateSaved.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmen kaydedildi.'**
  String get rateSaved;

  /// No description provided for @formErrorBanner.
  ///
  /// In tr, this message translates to:
  /// **'{n} alanı kontrol etmen gerekiyor. Kırmızı işaretli alanları düzelt.'**
  String formErrorBanner(int n);

  /// No description provided for @errorPhotoRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az 1 fotoğraf ekle.'**
  String get errorPhotoRequired;

  /// No description provided for @errorTitleRequired.
  ///
  /// In tr, this message translates to:
  /// **'Eşyanın adını yaz.'**
  String get errorTitleRequired;

  /// No description provided for @errorCategoryRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bir kategori seç.'**
  String get errorCategoryRequired;

  /// No description provided for @errorConditionRequired.
  ///
  /// In tr, this message translates to:
  /// **'Ürün durumunu seç.'**
  String get errorConditionRequired;

  /// No description provided for @errorDatesRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bir tarih aralığı seç.'**
  String get errorDatesRequired;

  /// No description provided for @errorDatesOrder.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş tarihi başlangıçtan sonra olmalı.'**
  String get errorDatesOrder;

  /// No description provided for @errorPriceRequired.
  ///
  /// In tr, this message translates to:
  /// **'Ücreti yaz.'**
  String get errorPriceRequired;

  /// No description provided for @errorCommunityRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir topluluk seç.'**
  String get errorCommunityRequired;

  /// No description provided for @hintTitleListing.
  ///
  /// In tr, this message translates to:
  /// **'ör. Fizik 1 soru bankası'**
  String get hintTitleListing;

  /// No description provided for @hintTitleNeed.
  ///
  /// In tr, this message translates to:
  /// **'ör. Calculus ders kitabı'**
  String get hintTitleNeed;

  /// No description provided for @fieldMaxLoan.
  ///
  /// In tr, this message translates to:
  /// **'En uzun ödünç süresi'**
  String get fieldMaxLoan;

  /// No description provided for @hintMaxLoan.
  ///
  /// In tr, this message translates to:
  /// **'ör. 7 gün'**
  String get hintMaxLoan;

  /// No description provided for @priceAmountHint.
  ///
  /// In tr, this message translates to:
  /// **'Tutar ₺'**
  String get priceAmountHint;

  /// No description provided for @priceWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get priceWeekly;

  /// No description provided for @priceUnitDay.
  ///
  /// In tr, this message translates to:
  /// **'/gün'**
  String get priceUnitDay;

  /// No description provided for @priceUnitWeek.
  ///
  /// In tr, this message translates to:
  /// **'/hafta'**
  String get priceUnitWeek;

  /// No description provided for @priceUnitTotal.
  ///
  /// In tr, this message translates to:
  /// **'toplam'**
  String get priceUnitTotal;

  /// No description provided for @sectionShare.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşım ve teslim'**
  String get sectionShare;

  /// No description provided for @fieldCommunities.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşılacak topluluklar *'**
  String get fieldCommunities;

  /// No description provided for @fieldPickup.
  ///
  /// In tr, this message translates to:
  /// **'Teslim yeri'**
  String get fieldPickup;

  /// No description provided for @hintPickup.
  ///
  /// In tr, this message translates to:
  /// **'ör. Kütüphane girişi'**
  String get hintPickup;

  /// No description provided for @preview.
  ///
  /// In tr, this message translates to:
  /// **'Önizle'**
  String get preview;

  /// No description provided for @previewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get previewTitle;

  /// No description provided for @previewHomeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfadaki görünüm'**
  String get previewHomeLabel;

  /// No description provided for @previewDetailLabel.
  ///
  /// In tr, this message translates to:
  /// **'Detay sayfasındaki görünüm'**
  String get previewDetailLabel;

  /// No description provided for @publishRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get publishRetry;

  /// No description provided for @publishFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yayınlanamadı. İnternet bağlantını kontrol edip tekrar dene.'**
  String get publishFailed;

  /// No description provided for @exitFormTitle.
  ///
  /// In tr, this message translates to:
  /// **'Formu yarıda bırakmak istiyor musun?'**
  String get exitFormTitle;

  /// No description provided for @exitFormLeave.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get exitFormLeave;

  /// No description provided for @photoSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get photoSheetTitle;

  /// No description provided for @photoCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayla çek'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get photoGallery;

  /// No description provided for @photoRemove.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get photoRemove;

  /// No description provided for @dateSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get dateSheetTitle;

  /// No description provided for @dateStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get dateStart;

  /// No description provided for @dateEnd.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get dateEnd;

  /// No description provided for @dateSave.
  ///
  /// In tr, this message translates to:
  /// **'Tarihleri kaydet'**
  String get dateSave;

  /// No description provided for @datePrevMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get datePrevMonth;

  /// No description provided for @dateNextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get dateNextMonth;

  /// No description provided for @weekdaysShort.
  ///
  /// In tr, this message translates to:
  /// **'Pt,Sa,Ça,Pe,Cu,Ct,Pz'**
  String get weekdaysShort;

  /// No description provided for @rowNeeded.
  ///
  /// In tr, this message translates to:
  /// **'Lazım'**
  String get rowNeeded;

  /// No description provided for @rowBudget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get rowBudget;

  /// No description provided for @budgetUpTo.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {price}'**
  String budgetUpTo(String price);

  /// No description provided for @cardNeeded.
  ///
  /// In tr, this message translates to:
  /// **'Lazım: {range}'**
  String cardNeeded(String range);

  /// No description provided for @cardBudget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe: {price}'**
  String cardBudget(String price);

  /// No description provided for @ownerTitleListing.
  ///
  /// In tr, this message translates to:
  /// **'İlanım'**
  String get ownerTitleListing;

  /// No description provided for @ownerTitleNeed.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacım'**
  String get ownerTitleNeed;

  /// No description provided for @respondersListing.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacım Var diyenler ({n})'**
  String respondersListing(int n);

  /// No description provided for @respondersNeed.
  ///
  /// In tr, this message translates to:
  /// **'Bende Var diyenler ({n})'**
  String respondersNeed(int n);

  /// No description provided for @responseStatusPending.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get responseStatusPending;

  /// No description provided for @noResponders.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kimse yanıt vermedi.'**
  String get noResponders;

  /// No description provided for @unpublish.
  ///
  /// In tr, this message translates to:
  /// **'Yayından kaldır'**
  String get unpublish;

  /// No description provided for @unpublishTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yayından kaldırılsın mı?'**
  String get unpublishTitle;

  /// No description provided for @unpublishedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Yayından kaldırıldı.'**
  String get unpublishedSnack;

  /// No description provided for @editTitle.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get editTitle;

  /// No description provided for @saveChanges.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri kaydet'**
  String get saveChanges;

  /// No description provided for @editSavedListing.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedildi. İhtiyacım Var diyen {n} kişiye bildirildi.'**
  String editSavedListing(int n);

  /// No description provided for @editSavedNeed.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedildi. Bende Var diyen {n} kişiye bildirildi.'**
  String editSavedNeed(int n);

  /// No description provided for @editSavedPlain.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedildi.'**
  String get editSavedPlain;

  /// No description provided for @statusOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get statusOpen;

  /// No description provided for @photoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf eklenemedi. Kamera ya da galeri izinlerini kontrol edip tekrar dene.'**
  String get photoFailed;

  /// No description provided for @myListingsTab.
  ///
  /// In tr, this message translates to:
  /// **'İlanlarım'**
  String get myListingsTab;

  /// No description provided for @myNeedsTab.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaçlarım'**
  String get myNeedsTab;

  /// No description provided for @emptyMyListings.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ilanın yok. Alt menüdeki logodan \"Bende var\" diyerek ilan verebilirsin.'**
  String get emptyMyListings;

  /// No description provided for @emptyMyNeeds.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ihtiyacın yok. Alt menüdeki logodan \"İhtiyacım var\" diyerek ihtiyaç oluşturabilirsin.'**
  String get emptyMyNeeds;

  /// No description provided for @responseCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} yanıt'**
  String responseCount(int n);

  /// No description provided for @myPublished.
  ///
  /// In tr, this message translates to:
  /// **'Yayınladıklarım'**
  String get myPublished;

  /// No description provided for @reportRemovePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get reportRemovePhoto;

  /// No description provided for @reportUserTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcıyı şikâyet et'**
  String get reportUserTitle;

  /// No description provided for @reportUserInappropriate.
  ///
  /// In tr, this message translates to:
  /// **'Uygunsuz davranış'**
  String get reportUserInappropriate;

  /// No description provided for @reportUserFake.
  ///
  /// In tr, this message translates to:
  /// **'Sahte profil'**
  String get reportUserFake;

  /// No description provided for @reportUserHarassment.
  ///
  /// In tr, this message translates to:
  /// **'Taciz / rahatsız etme'**
  String get reportUserHarassment;

  /// No description provided for @reportUserSent.
  ///
  /// In tr, this message translates to:
  /// **'Şikâyetin alındı, inceleyeceğiz.'**
  String get reportUserSent;

  /// No description provided for @chatMenuTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get chatMenuTitle;

  /// No description provided for @menuReport.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get menuReport;

  /// No description provided for @menuBlock.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get menuBlock;

  /// No description provided for @menuDeleteChat.
  ///
  /// In tr, this message translates to:
  /// **'Sohbeti sil'**
  String get menuDeleteChat;

  /// No description provided for @chatReportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neden bildiriyorsun?'**
  String get chatReportTitle;

  /// No description provided for @reportReasonItem.
  ///
  /// In tr, this message translates to:
  /// **'Uygunsuz eşya'**
  String get reportReasonItem;

  /// No description provided for @reportReasonScam.
  ///
  /// In tr, this message translates to:
  /// **'Dolandırıcılık'**
  String get reportReasonScam;

  /// No description provided for @reportReasonOffensive.
  ///
  /// In tr, this message translates to:
  /// **'Rahatsız edici mesaj'**
  String get reportReasonOffensive;

  /// No description provided for @reportSentSnack.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimin alındı.'**
  String get reportSentSnack;

  /// No description provided for @blockTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} engellensin mi?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In tr, this message translates to:
  /// **'Sana mesaj gönderemez.'**
  String get blockBody;

  /// No description provided for @blockedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Kişi engellendi'**
  String get blockedSnack;

  /// No description provided for @deleteChatTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet silinsin mi?'**
  String get deleteChatTitle;

  /// No description provided for @deleteChatBody.
  ///
  /// In tr, this message translates to:
  /// **'Sadece senin listenden kalkar.'**
  String get deleteChatBody;

  /// No description provided for @deleteAction.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get deleteAction;

  /// No description provided for @chatDeletedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet silindi'**
  String get chatDeletedSnack;

  /// No description provided for @acceptAction.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get acceptAction;

  /// No description provided for @rejectAction.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get rejectAction;

  /// No description provided for @rejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get rejected;

  /// No description provided for @pending.
  ///
  /// In tr, this message translates to:
  /// **'Bekleniyor'**
  String get pending;

  /// No description provided for @returnReportedSnack.
  ///
  /// In tr, this message translates to:
  /// **'İade bildirildi, {name} onaylayacak.'**
  String returnReportedSnack(String name);

  /// No description provided for @onboardingSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onboardingStart;

  /// No description provided for @onboarding1Title.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacın topluluğunda'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In tr, this message translates to:
  /// **'Kurum e-postanla kayıt ol, okulunun topluluğuna otomatik katıl.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In tr, this message translates to:
  /// **'Bende var'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In tr, this message translates to:
  /// **'Elindeki eşya için ilan aç; ödünç ver ya da sat.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyacım var'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın eşyayı paylaş; elinde olan “Bende Var” diyerek sana ulaşsın.'**
  String get onboarding3Body;

  /// No description provided for @onboarding4Title.
  ///
  /// In tr, this message translates to:
  /// **'Anlaş, teslim et, puanla'**
  String get onboarding4Title;

  /// No description provided for @onboarding4Body.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlaşıp anlaşın, teslim ve iadeyi QR ile onaylayın, sonra birbirinizi puanlayın.'**
  String get onboarding4Body;

  /// No description provided for @onboardingPageLabel.
  ///
  /// In tr, this message translates to:
  /// **'{current}. sayfa, toplam {total}'**
  String onboardingPageLabel(int current, int total);

  /// No description provided for @helpReplayOnboarding.
  ///
  /// In tr, this message translates to:
  /// **'Tanıtımı tekrar göster'**
  String get helpReplayOnboarding;

  /// No description provided for @chatOpenFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet açılamadı. Bağlantını kontrol edip tekrar dene.'**
  String get chatOpenFailed;

  /// No description provided for @profileBlockFailed.
  ///
  /// In tr, this message translates to:
  /// **'Engellenemedi. Bağlantını kontrol edip tekrar dene.'**
  String get profileBlockFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
