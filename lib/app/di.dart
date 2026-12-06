import '../data/firebase/firebase_auth_repository.dart';
import '../data/firebase/firebase_community_repository.dart';
import '../data/firebase/firebase_settings_repository.dart';
import '../data/mock/mock_profile_repository.dart';
import '../data/mock/mock_data.dart';
import '../data/mock/mock_repositories.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/repositories.dart';

/// true: hesap tarafı (giriş/kayıt, topluluklar, ayarlar) Firebase'e bağlanır.
/// Öbür repository'ler mock kalır.
const bool kUseFirebaseAccount = false;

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
       listings = listings ?? MockListingRepository(),
       chats = chats ?? MockChatRepository(),
       notifications = notifications ?? MockNotificationRepository(),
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
