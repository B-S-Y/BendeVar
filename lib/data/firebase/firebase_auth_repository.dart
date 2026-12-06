import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/validators.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../school_directory.dart';
import 'firebase_mappers.dart';
import 'firebase_school.dart';

/// Firebase Auth (e-posta + şifre) ve users/{uid} belgesi.
/// Kurum e-postası denetimi uygulamada kalır (Validators).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Future<SchoolDirectory> Function()? loadSchools,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _loadSchools = loadSchools ?? SchoolDirectory.loadShared;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final Future<SchoolDirectory> Function() _loadSchools;

  /// "Beni hatırla" işareti. Firebase oturumu kendiliğinden saklar; işaret
  /// yoksa açılışta oturum kapatılır.
  static const String rememberKey = 'firebase_remember';

  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection(FirePaths.users).doc(uid);

  /// users/{uid} belgesinden kullanıcıyı kurar. Belge yoksa (kayıt 1.10'a
  /// varmadan yarım kalmışsa) e-postadan ad çıkarılıp tamamlanır.
  Future<AppUser> _loadUser(User fb) async {
    final email = (fb.email ?? '').trim().toLowerCase();
    var snap = await _userRef(fb.uid).get();
    var data = snap.data();
    if (data == null || data['schoolId'] == null) {
      final schoolId = Validators.schoolId(email);
      if (schoolId == null) {
        throw const AuthException(AuthFailure.accountNotFound);
      }
      final community = await joinSchoolCommunity(
        firestore: _db,
        uid: fb.uid,
        schoolId: schoolId,
        loadSchools: _loadSchools,
      );
      final name = Validators.nameFromEmail(email);
      return _writeProfile(fb.uid, email, name, community);
    }
    final directory = SchoolDirectory.cached ?? await _loadSchools();
    final schoolId = data['schoolId'] as String;
    final community = schoolCommunityOf(
      schoolId,
      school: directory.find(schoolId),
    );
    return appUserFromMap(fb.uid, data, community);
  }

  Future<AppUser> _writeProfile(
    String uid,
    String email,
    String displayName,
    Community community,
  ) async {
    final ref = _userRef(uid);
    final exists = (await ref.get()).data()?['createdAt'] != null;
    final name = displayName.trim();
    final short = shortNameOf(name);
    await ref.set({
      ...userToMap(
        displayName: name,
        shortName: short,
        email: email,
        schoolId: community.id,
        createdAt: exists ? null : FieldValue.serverTimestamp(),
      ),
      'communityIds': FieldValue.arrayUnion([community.id]),
    }, SetOptions(merge: true));
    final data = (await ref.get()).data() ?? const <String, dynamic>{};
    return appUserFromMap(uid, data, community);
  }

  @override
  Future<AppUser?> restoreSession() async {
    final prefs = await _prefs();
    // Kalıcı oturum SDK'da yüklenene kadar ilk değeri bekle.
    final fb = await _auth.authStateChanges().first.timeout(
      const Duration(seconds: 5),
      onTimeout: () => null,
    );
    if (fb == null) return null;
    if (prefs?.getBool(rememberKey) != true) {
      await _auth.signOut();
      return null;
    }
    try {
      await fb.reload();
    } on FirebaseAuthException catch (e) {
      // Hesap silinmiş ya da devre dışı; ağ hatasında eldeki oturumla devam.
      if (e.code == 'user-not-found' || e.code == 'user-disabled') {
        await _auth.signOut();
        await prefs?.remove(rememberKey);
        return null;
      }
    }
    final current = _auth.currentUser;
    if (current == null || !current.emailVerified) return null;
    return _user = await _loadUser(current);
  }

  @override
  Future<AppUser> signIn(
    String email,
    String password, {
    bool remember = false,
  }) async {
    final key = email.trim().toLowerCase();
    try {
      await _auth.signInWithEmailAndPassword(email: key, password: password);
    } on FirebaseAuthException catch (e) {
      final failure = authFailureFromCode(e.code);
      if (failure == null) rethrow;
      throw AuthException(failure);
    }
    var fb = _auth.currentUser!;
    await fb.reload();
    fb = _auth.currentUser!;
    if (!fb.emailVerified) {
      // Oturum açık kalır: 1.04'teki "Bağlantıyı tekrar gönder" bununla
      // çalışır. Uygulama kullanıcıyı yine de içeri almaz.
      throw const AuthException(AuthFailure.notVerified);
    }
    final prefs = await _prefs();
    if (remember) {
      await prefs?.setBool(rememberKey, true);
    } else {
      await prefs?.remove(rememberKey);
    }
    return _user = await _loadUser(fb);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    await (await _prefs())?.remove(rememberKey);
    await _auth.signOut();
  }

  @override
  Future<void> sendVerification(String email) async {
    final fb = _auth.currentUser;
    if (fb == null || (fb.email ?? '').toLowerCase() != email.toLowerCase()) {
      return;
    }
    try {
      await fb.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      // Çok sık istenirse Firebase reddeder; ekran zaten bekletiyor.
      if (e.code != 'too-many-requests') rethrow;
    }
  }

  @override
  Future<void> signUp(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      await cred.user?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      final failure = authFailureFromCode(e.code);
      if (failure == null) rethrow;
      throw AuthException(failure);
    }
  }

  @override
  Future<VerificationStatus> checkVerification(String email) async {
    var fb = _auth.currentUser;
    // Oturum yoksa kayıt yarım kalmış: baştan başlanır (1.12).
    if (fb == null) return VerificationStatus.expired;
    await fb.reload();
    fb = _auth.currentUser;
    if (fb == null) return VerificationStatus.expired;
    if (!fb.emailVerified) return VerificationStatus.pending;
    // Güvenlik kuralları emailVerified'a bakabilir: token yenilenir.
    await fb.getIdToken(true);
    return VerificationStatus.verified;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (e) {
      // Hesap var mı yok mu açıklanmaz.
      if (e.code != 'user-not-found') rethrow;
    }
  }

  /// Sıfırlama Firebase'in kendi sayfasında biter; uygulama tıklandığını
  /// öğrenemez. Ekran bu durumda 1.07'ye geçmez (bkz. DEVIATIONS.md).
  @override
  Future<VerificationStatus> checkPasswordReset(String email) async =>
      VerificationStatus.pending;

  /// Yeni şifre Firebase sayfasında belirlenir; 1.07 bu yolda kullanılmaz.
  @override
  Future<void> confirmPasswordReset(String email, String newPassword) =>
      throw UnsupportedError('Şifre Firebase sayfasında belirlenir.');

  @override
  Future<AppUser> completeSignUp({
    required String email,
    required String displayName,
    required Community community,
  }) async {
    var fb = _auth.currentUser;
    if (fb == null) throw const AuthException(AuthFailure.accountNotFound);
    await fb.reload();
    fb = _auth.currentUser;
    if (fb == null || !fb.emailVerified) {
      throw const AuthException(AuthFailure.notVerified);
    }
    final user = await _writeProfile(
      fb.uid,
      email.trim().toLowerCase(),
      displayName,
      community,
    );
    return _user = user;
  }
}
