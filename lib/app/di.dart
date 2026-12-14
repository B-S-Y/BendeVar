import '../data/firebase/firebase_auth_repository.dart';
import '../data/firebase/firebase_chat_repository.dart';
import '../data/firebase/firebase_community_repository.dart';
import '../data/firebase/firebase_listing_repository.dart';
import '../data/firebase/firebase_notification_repository.dart';
import '../data/firebase/firebase_profile_repository.dart';
import '../data/firebase/firebase_settings_repository.dart';
import '../data/mock/mock_profile_repository.dart';
import '../data/mock/mock_data.dart';
import '../data/mock/mock_repositories.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/repositories.dart';

/// true: hesap tarafı (giriş/kayıt, topluluklar, ayarlar) Firebase'e bağlanır.
/// Öbür repository'ler mock kalır.
const bool kUseFirebaseAccount = true;

/// true: ilanlar ve ihtiyaçlar (3.xx) Firestore'a bağlanır. Hesap kısmı da
/// Firebase'de olmalı (`kUseFirebaseAccount`), çünkü ilanlar `uid` ve topluluk
/// kimliğine bağlıdır.
const bool kUseFirebaseListings = true;

/// true: mesajlar ve bildirimler (4.xx) Firestore'a bağlanır. Hesap kısmı da
/// Firebase'de olmalı (`kUseFirebaseAccount`), çünkü sohbetler `uid`'ye
/// bağlıdır; "Bende var" ile sohbet açmak için ilanlar da Firebase'de olmalı
/// (`kUseFirebaseListings`, ilan sahibinin kimliği `ownerId`).
const bool kUseFirebaseMessages = true;

/// true: profil ve işlem yönetimi (5.xx: ödünç işlemleri, teslim/iade kodu,
/// değerlendirmeler, şikâyetler) Firestore'a bağlanır. Hesap, ilanlar ve
/// mesajlar da Firebase'de olmalı: işlem bir sohbetteki karşılığın kabulüyle
/// açılır (`DealWriter`). Sorun çıkarsa `false` yapılır, profil mock'a döner.
const bool kUseFirebaseProfile = true;

/// Bağımlılık kurulumu. Mock'tan Firebase'e geçiş: aşağıdaki satırlarda
/// `Mock*Repository` yerine `Firebase*Repository` verilir (README).
class AppDependencies {
  AppDependencies({
    AuthRepository? auth,
    ListingRepository? listings,
    ChatRepository? chats,
    NotificationRepository? notifications,
    UserRepository? users,
    CommunityRepository? communities,
    SettingsRepository? settings,
    ProfileRepository? profile,
  }) : auth =
           auth ??
           (kUseFirebaseAccount
               ? FirebaseAuthRepository()
               : MockAuthRepository()),
       listings =
           listings ??
           (kUseFirebaseListings
               ? FirebaseListingRepository()
               : MockListingRepository()),
       chats =
           chats ??
           (kUseFirebaseMessages
               ? FirebaseChatRepository()
               : MockChatRepository()),
       notifications =
           notifications ??
           (kUseFirebaseMessages
               ? FirebaseNotificationRepository()
               : MockNotificationRepository()),
       users = users ?? MockUserRepository(),
       communities =
           communities ??
           (kUseFirebaseAccount
               ? FirebaseCommunityRepository()
               : MockCommunityRepository(seedDemoMembership: MockSeed.enabled)),
       settings =
           settings ??
           (kUseFirebaseAccount
               ? FirebaseSettingsRepository()
               : MockSettingsRepository()),
       profile =
           profile ??
           (kUseFirebaseProfile
               ? FirebaseProfileRepository()
               : MockProfileRepository());

  /// Testler ve çevrimdışı geliştirme: bayraklardan bağımsız hep mock
  /// (Firebase bayrakları açıkken `AppDependencies()` Firebase'e bağlanır).
  AppDependencies.mock({
    AuthRepository? auth,
    ListingRepository? listings,
    ChatRepository? chats,
    NotificationRepository? notifications,
    UserRepository? users,
    CommunityRepository? communities,
    SettingsRepository? settings,
    ProfileRepository? profile,
  }) : auth = auth ?? MockAuthRepository(),
       listings = listings ?? MockListingRepository(),
       chats = chats ?? MockChatRepository(),
       notifications = notifications ?? MockNotificationRepository(),
       users = users ?? MockUserRepository(),
       communities =
           communities ??
           MockCommunityRepository(seedDemoMembership: MockSeed.enabled),
       settings = settings ?? MockSettingsRepository(),
       profile = profile ?? MockProfileRepository();

  final AuthRepository auth;
  final ListingRepository listings;
  final ChatRepository chats;
  final NotificationRepository notifications;
  final UserRepository users;
  final CommunityRepository communities;
  final SettingsRepository settings;
  final ProfileRepository profile;
}
