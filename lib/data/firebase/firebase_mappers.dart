import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/text_search.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../models/school.dart';
import '../models/settings_models.dart';
import '../repositories/repositories.dart';

/// Belge ↔ model dönüşümleri. Hepsi saf fonksiyon (Firebase'e bağlanmaz),
/// bu yüzden testle denenir. Alan adları şemadaki gibi camelCase İngilizce.

/// Firestore yolları (tek yerde).
abstract final class FirePaths {
  static const String users = 'users';
  static const String communities = 'communities';
  static const String members = 'members';
  static const String blocked = 'blocked';
  static const String private = 'private';
  static const String settingsDoc = 'settings';
}

/// Üye rolü (communities/{id}/members/{uid}.role).
abstract final class MemberRole {
  static const String founder = 'founder';
  static const String member = 'member';
}

DateTime? dateOf(Object? value) => value is Timestamp ? value.toDate() : null;

/// Enum'u metinden bulur; bilinmiyorsa [fallback].
T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// "Ada Lovelace" → "Ada L."; tek kelimeyse olduğu gibi.
String shortNameOf(String displayName) {
  final parts = displayName.trim().split(RegExp(r'\s+'));
  return parts.length > 1
      ? '${parts.first} ${parts.last[0].toUpperCase()}.'
      : parts.first;
}

/// "Mert Y." → "MY".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((w) => w[0].toUpperCase()).join();
}

// ── Hata kodları ────────────────────────────────────────────────────────────

/// Firebase Auth hata kodunu uygulamanın hata türüne çevirir; tanınmayan kod
/// için null (çağıran özgün hatayı yeniden fırlatır).
AuthFailure? authFailureFromCode(String code) {
  switch (code) {
    case 'user-not-found':
    case 'user-disabled':
      return AuthFailure.accountNotFound;
    // Hesap sızdırmama korumasında yanlış şifre ve kayıtsız hesap aynı kodla
    // gelir; ikisi de "şifre yanlış" gösterilir.
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return AuthFailure.wrongPassword;
    case 'too-many-requests':
      return AuthFailure.tooManyAttempts;
    case 'email-already-in-use':
      return AuthFailure.emailInUse;
  }
  return null;
}

// ── Kullanıcı ───────────────────────────────────────────────────────────────

/// users/{uid} için bu modülün yazdığı alanlar. Profil ve puan alanlarına
/// (department, bio, ratingAvg...) dokunulmaz. [createdAt] verilmezse yazılmaz.
Map<String, Object?> userToMap({
  required String displayName,
  required String shortName,
  required String email,
  required String schoolId,
  Object? createdAt,
}) => {
  'displayName': displayName,
  'shortName': shortName,
  'email': email,
  'schoolId': schoolId,
  'createdAt': ?createdAt,
};

List<String> communityIdsOf(Map<String, dynamic>? data) =>
    List<String>.from(data?['communityIds'] as List? ?? const []);

num _num(Object? v) => v is num ? v : 0;

/// users/{uid} belgesinden [AppUser]. Profil alanları başkasının yazdığı için
/// yoksa varsayılan verilir.
AppUser appUserFromMap(
  String uid,
  Map<String, dynamic> data,
  Community school,
) {
  final name = (data['displayName'] as String?) ?? '';
  return AppUser(
    id: uid,
    displayName: name,
    shortName: (data['shortName'] as String?) ?? shortNameOf(name),
    email: (data['email'] as String?) ?? '',
    community: school,
    department: (data['department'] as String?) ?? '',
    bio: (data['bio'] as String?) ?? '',
    rating: _num(data['ratingAvg']).toDouble(),
    transactions: _num(data['transactionCount']).toInt(),
    onTimeRate: _num(data['onTimeRate']).toInt(),
  );
}

// ── Topluluk ────────────────────────────────────────────────────────────────

/// Okul topluluğunun belge kimliği okul kimliğinin kendisidir (çift açılmasın).
Map<String, Object?> schoolCommunityToMap({
  required String schoolId,
  required String name,
  required Object? createdAt,
}) => {
  'name': name,
  'nameLower': TextSearch.normalize(name),
  'shortName': name,
  'description': '',
  'visibility': CommunityVisibility.schoolOnly.name,
  'isSchool': true,
  'schoolId': schoolId,
  'memberCount': 1,
  'createdAt': createdAt,
};

Map<String, Object?> communityToMap({
  required String name,
  required String description,
  required CommunityVisibility visibility,
  required String? schoolId,
  required String founderUid,
  required String? inviteCode,
  required Object? createdAt,
}) => {
  'name': name,
  'nameLower': TextSearch.normalize(name),
  'shortName': name,
  'description': description,
  'visibility': visibility.name,
  'isSchool': false,
  'schoolId': schoolId,
  'founderUid': founderUid,
  'memberCount': 1,
  'inviteCode': inviteCode,
  'createdAt': createdAt,
};

Map<String, Object?> memberToMap({
  required String role,
  required Object? joinedAt,
}) => {'role': role, 'joinedAt': joinedAt};

/// Topluluk belgesinden satır. [joinedAt] üyenin members belgesinden gelir;
/// okul topluluğunda "Yeni" rozeti çıkmasın diye boş bırakılır.
CommunityInfo communityInfoFromMap(
  String id,
  Map<String, dynamic> data, {
  bool joined = false,
  String? uid,
  DateTime? joinedAt,
}) {
  final isSchool = data['isSchool'] == true;
  return CommunityInfo(
    id: id,
    name: (data['name'] as String?) ?? '',
    description: (data['description'] as String?) ?? '',
    memberCount: _num(data['memberCount']).toInt(),
    visibility: enumByName(
      CommunityVisibility.values,
      data['visibility'],
      CommunityVisibility.open,
    ),
    schoolId: data['schoolId'] as String?,
    isSchool: isSchool,
    isFounder: uid != null && data['founderUid'] == uid,
    joined: joined,
    inviteCode: data['inviteCode'] as String?,
    joinedAt: isSchool ? null : joinedAt,
  );
}

/// Kullanıcının okul topluluğu modeli. İngilizce ad belge şemasında yok,
/// okul rehberinden gelir.
Community schoolCommunityOf(
  String schoolId, {
  School? school,
  String? docName,
}) {
  final name = school?.nameTr ?? docName ?? _capitalize(schoolId);
  return Community(
    id: school?.id ?? schoolId,
    name: name,
    shortName: name,
    nameEn: school?.nameEn,
  );
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ── Ayarlar ─────────────────────────────────────────────────────────────────

Map<String, Object?> prefsToMap(NotificationPrefs p) => {
  'messages': p.messages,
  'responses': p.responses,
  'reminders': p.reminders,
  'reminderTiming': p.reminderTiming.name,
};

NotificationPrefs prefsFromMap(Map<String, dynamic>? data) {
  if (data == null) return const NotificationPrefs();
  const d = NotificationPrefs();
  return NotificationPrefs(
    messages: data['messages'] as bool? ?? d.messages,
    responses: data['responses'] as bool? ?? d.responses,
    reminders: data['reminders'] as bool? ?? d.reminders,
    reminderTiming: enumByName(
      ReminderTiming.values,
      data['reminderTiming'],
      d.reminderTiming,
    ),
  );
}

BlockedUser blockedFromMap(String id, Map<String, dynamic> data) {
  final name = (data['name'] as String?) ?? '';
  return BlockedUser(
    id: id,
    name: name,
    initials: initialsOf(name),
    communityName: (data['communityName'] as String?) ?? '',
  );
}
