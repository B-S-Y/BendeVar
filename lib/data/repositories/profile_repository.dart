/// Profil ve işlem yönetimi (Kişi 5). Mock: lib/data/mock/mock_profile_repository.dart.
/// Firebase'e geçişte `FirebaseProfileRepository` DI'da tek satırla takılır.
library;

import '../models/models.dart';
import '../models/profile_models.dart';

/// Kod ya da QR doğrulaması hatalıysa fırlatılır (5.19).
class InvalidCodeException implements Exception {
  const InvalidCodeException();
}

abstract class ProfileRepository {
  /// Herhangi bir veri değişince (kabul, teslim, iade, düzenleme) haber verir.
  Stream<void> watch();

  // 5.01 / 5.02
  Future<ProfileDetails> details(AppUser user);
  Future<void> saveDetails(String userId, ProfileDetails details);

  /// Teslim noktası seçenekleri (topluluğa göre).
  Future<List<String>> deliveryPointOptions();

  /// 5.01 Bekleyenler.
  Future<List<ProfilePending>> pending();

  /// 5.01 · Profildeki puan / işlem / zamanında iade sayıları. `null`:
  /// kullanıcı modelindeki ([AppUser]) değerler gösterilir (mock).
  Future<ProfileStats?> stats();

  /// 5.18 · "Örnek okutma" düğmesi (karşı tarafın ekranı olmadan deneme).
  /// Yalnızca mock'ta; gerçek veride kodu karşı taraf okutur.
  bool get sampleScan;

  // 5.03
  Future<ReviewSummary> mySummary();
  Future<List<Review>> myReviews();

  // 5.04–5.06
  /// [name] "Zeynep T." biçimi. Bilinmeyen kişide adla temel profil döner.
  Future<PublicProfile> publicProfile(String name);

  // 5.07–5.14, 5.17
  Future<List<Deal>> deals();
  Future<Deal?> deal(String id);

  /// 5.09 · Ödünç alan erken iade ister.
  Future<void> requestEarlyReturn(String id, EarlyReturnRequest request);

  /// 5.08 · Ödünç veren erken iade isteğini kabul eder ya da reddeder.
  Future<void> answerEarlyReturn(String id, {required bool accept});

  /// 5.12 · İade hatırlatması gönderir.
  Future<void> sendReminder(String id);

  /// 5.14 · Sorun bildirir. [photos]: cihazdaki fotoğraf yolları.
  Future<void> reportIssue(
    String id,
    IssueKind kind,
    String description, {
    List<String> photos = const [],
  });

  /// 5.04 ⋯ · Kişiyi engeller: Ayarlar → Engellenenler (Kişi 1) listesine
  /// eklenir; sohbet deposu engellenenlerin sohbetlerini göstermez.
  Future<void> blockUser(String name);

  /// 5.04 ⋯ · Kullanıcıyı şikâyet eder.
  Future<void> reportUser(
    String name,
    UserReportReason reason,
    String description,
  );

  /// 5.21 · Teslim / iade için tek kullanımlık 6 haneli kod üretir.
  Future<String> issueCode(String id);

  /// 5.18 / 5.19 · Karşı tarafın kodunu doğrular ve adımı tamamlar.
  /// Hatalıysa [InvalidCodeException] fırlatır. Tamamlanan adımı döndürür.
  Future<CodeStep> confirmCode(String id, String code);

  /// 5.21 · Karşı taraf benim kodumu okuttu (mock'ta zamanlayıcıyla).
  Future<CodeStep> peerConfirmed(String id);

  /// 5.23 · Karşı tarafı değerlendirir.
  Future<void> rate(String id, MyReview review);

  // 5.15 / 5.16
  Future<List<MyNeed>> needs();

  /// Karşılığı kabul eder; ihtiyaç kapanır, yeni işlem açılır (kimliği döner).
  Future<String> acceptResponse(String needId, String responseId);
  Future<void> rejectResponse(String needId, String responseId);
}
