import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/text_search.dart';
import '../models/community_models.dart';
import '../models/models.dart';
import '../models/school.dart';
import '../models/settings_models.dart';
import '../repositories/repositories.dart';
import '../school_directory.dart';
import 'mock_data.dart';

const Duration _latency = Duration(milliseconds: 250);

class _PendingSignUp {
  _PendingSignUp(this.password, this.sentAt);
  final String password;
  DateTime sentAt;
}

class MockAuthRepository implements AuthRepository {
  /// Örnek veri kapalıyken hesabın örnek puanı/işlem sayısı/biyografisi sıfırlanır.
  static AppUser _view(AppUser u) => MockSeed.enabled
      ? u
      : u.copyWith(bio: '', rating: 0, transactions: 0, onTimeRate: 0);

  MockAuthRepository({
    List<MockAccount>? accounts,
    this.verifyAfter = const Duration(seconds: 8),
    DateTime Function()? now,
  }) : _accounts = List.of(accounts ?? mockAccounts),
       _now = now ?? DateTime.now;

  /// Saat (testte sahte saat verilebilir).
  final DateTime Function() _now;

  final List<MockAccount> _accounts;
  final Map<String, _PendingSignUp> _pending = {};
  final Map<String, DateTime> _resets = {};
  AppUser? _user;
  final Map<String, int> _failures = {};
  final Map<String, DateTime> _lockedUntil = {};

  /// Bu kadar yanlış şifreden sonra hesap geçici kilitlenir.
  static const int maxFailures = 3;

  /// Kilit süresi (tek sabit). Dolunca kilit kalkar, yanlış deneme sayacı
  /// sıfırlanır. Arayüzde geri sayım gösterilmez.
  static const Duration lockDuration = Duration(seconds: 30);

  /// Kayıtta doğrulama bağlantısına "tıklanması" bu süre sonra taklit edilir.
  final Duration verifyAfter;

  /// Bu önekle başlayan e-postalarda bağlantı süresi dolar (1.12).
  static const String expiredPrefix = 'suredoldu';

  @override
  AppUser? get currentUser => _user;

  /// "Beni hatırla" için kalıcı anahtar (shared_preferences; Firebase'de
  /// oturum kalıcılığı SDK'da olacak). Mock'ta en iyi çaba: erişilemezse yok sayılır.
  static const String rememberKey = 'remember_email';

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser?> restoreSession() async {
    final prefs = await _prefs();
    final email = prefs?.getString(rememberKey);
    if (email == null) return null;
    // Yalnızca doğrulanmış hesap hatırlanır.
    final account = _accounts
        .where((a) => a.email == email && a.verified)
        .firstOrNull;
    if (account == null) {
      await prefs?.remove(rememberKey);
      return null;
    }
    return _user = _view(account.user);
  }

  @override
  Future<AppUser> signIn(
    String email,
    String password, {
    bool remember = false,
  }) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final pending = _pending[key];
    final account = _accounts.where((a) => a.email == key).firstOrNull;
    if (account == null && pending == null) {
      throw const AuthException(AuthFailure.accountNotFound);
    }
    final lockedUntil = _lockedUntil[key];
    if (lockedUntil != null) {
      if (_now().isBefore(lockedUntil)) {
        throw const AuthException(AuthFailure.tooManyAttempts);
      }
      // Süre doldu: kilit kalkar, sayaç sıfırlanır.
      _lockedUntil.remove(key);
      _failures.remove(key);
    }
    final expected = account?.password ?? pending!.password;
    if (password != expected) {
      final count = (_failures[key] ?? 0) + 1;
      _failures[key] = count;
      if (count >= maxFailures) _lockedUntil[key] = _now().add(lockDuration);
      throw const AuthException(AuthFailure.wrongPassword);
    }
    _failures.remove(key);
    _lockedUntil.remove(key);
    // Gerçekte: giriş olur, sonra e-posta doğrulaması denetlenir (1.04).
    if (account == null || !account.verified) {
      throw const AuthException(AuthFailure.notVerified);
    }
    _user = _view(account.user);
    // Doğrulanmamış hesap yukarıda reddedildi; buraya yalnızca doğrulanmış
    // hesap gelir. Hatırlama kapalıysa eski kayıt da silinir.
    final prefs = await _prefs();
    if (remember) {
      await prefs?.setString(rememberKey, account.email);
    } else {
      await prefs?.remove(rememberKey);
    }
    return _user!;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(_latency);
    _user = null;
    await (await _prefs())?.remove(rememberKey);
  }

  @override
  Future<void> sendVerification(String email) async {
    await Future<void>.delayed(_latency);
    _pending[email.trim().toLowerCase()]?.sentAt = DateTime.now();
  }

  @override
  Future<void> signUp(String email, String password) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    if (_accounts.any((a) => a.email == key) || _pending.containsKey(key)) {
      throw const AuthException(AuthFailure.emailInUse);
    }
    _pending[key] = _PendingSignUp(password, DateTime.now());
  }

  @override
  Future<VerificationStatus> checkVerification(String email) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final pending = _pending[key];
    if (pending == null) return VerificationStatus.verified;
    if (DateTime.now().difference(pending.sentAt) < verifyAfter) {
      return VerificationStatus.pending;
    }
    return key.startsWith(expiredPrefix)
        ? VerificationStatus.expired
        : VerificationStatus.verified;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await Future<void>.delayed(_latency);
    _resets[email.trim().toLowerCase()] = DateTime.now();
  }

  @override
  Future<VerificationStatus> checkPasswordReset(String email) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final sent = _resets[key];
    // Kayıtsız e-postaya bağlantı gitmez: hiç "tıklanmaz" (hesap sızdırılmaz).
    final known =
        _accounts.any((a) => a.email == key) || _pending.containsKey(key);
    if (sent == null || !known) return VerificationStatus.pending;
    if (DateTime.now().difference(sent) < verifyAfter) {
      return VerificationStatus.pending;
    }
    return key.startsWith(expiredPrefix)
        ? VerificationStatus.expired
        : VerificationStatus.verified;
  }

  @override
  Future<void> confirmPasswordReset(String email, String newPassword) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final i = _accounts.indexWhere((a) => a.email == key);
    if (i >= 0) {
      final a = _accounts[i];
      _accounts[i] = MockAccount(
        email: a.email,
        user: a.user,
        verified: a.verified,
        password: newPassword,
      );
    }
    _failures.remove(key); // kilit de açılır
    _lockedUntil.remove(key);
    _resets.remove(key);
  }

  @override
  Future<AppUser> completeSignUp({
    required String email,
    required String displayName,
    required Community community,
  }) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    final pending = _pending.remove(key);
    final parts = displayName.trim().split(RegExp(r'\s+'));
    final short = parts.length > 1
        ? '${parts.first} ${parts.last[0].toUpperCase()}.'
        : parts.first;
    final user = AppUser(
      id: 'u-$key', // tam e-posta: aynı yerel kısımlı hesaplar çakışmasın
      displayName: displayName.trim(),
      shortName: short,
      email: key,
      community: community,
      department: '',
      bio: '',
      rating: 0,
      transactions: 0,
      onTimeRate: 0,
    );
    _accounts.add(
      MockAccount(
        email: key,
        password: pending?.password ?? mockPassword,
        user: user,
      ),
    );
    _user = user;
    return user;
  }
}

class MockCommunityRepository implements CommunityRepository {
  MockCommunityRepository({
    Future<SchoolDirectory> Function()? loadSchools,
    DateTime Function()? now,
    this.seedDemoMembership = false,
  }) : _loadSchools = loadSchools ?? SchoolDirectory.loadShared,
       _now = now ?? DateTime.now;

  /// Zaman kaynağı (katılma zamanı damgası; testte sahte saat verilir).
  final DateTime Function() _now;

  /// true: her yeni kullanıcı demo için "3 saat önce" [_demoCommunityId]
  /// topluluğuna katılmış başlar ("Yeni" rozeti görünsün).
  final bool seedDemoMembership;
  static const String _demoCommunityId = 'yoga';
  static const Duration _demoJoinedAgo = Duration(hours: 3);

  /// Okul rehberi (JSON, bir kez yüklenir).
  final Future<SchoolDirectory> Function() _loadSchools;

  /// Rehberde olmayıp ilk kayıtla açılan okul toplulukları.
  final Map<String, Community> _created = {};

  Community _fromSchool(School s) => Community(
    id: s.id,
    name: s.nameTr,
    shortName: s.nameTr,
    nameEn: s.nameEn,
  );

  /// Tüm topluluklar (okul toplulukları ilk girişte eklenir).
  final Map<String, CommunityInfo> _all = {
    'yurt': const CommunityInfo(
      id: 'yurt',
      name: 'Yıldız Yurt Topluluğu',
      description: 'Yurtta kalanlar için ödünç alma ve verme.',
      memberCount: 86,
      visibility: CommunityVisibility.schoolOnly,
      schoolId: 'yildiz',
    ),
    'kamp': const CommunityInfo(
      id: 'kamp',
      name: 'Kamp Kulübü',
      description: 'Kamp malzemelerini paylaşan herkes.',
      memberCount: 42,
      visibility: CommunityVisibility.open,
    ),
    'yoga': const CommunityInfo(
      id: 'yoga',
      name: 'Yoga ve Esneme',
      memberCount: 18,
      visibility: CommunityVisibility.open,
    ),
    'istanbul': const CommunityInfo(
      id: 'istanbul',
      name: 'İstanbul Gezginleri',
      memberCount: 27,
      visibility: CommunityVisibility.open,
    ),
    'acik': const CommunityInfo(
      id: 'acik',
      name: 'Açık Hava Sporları',
      memberCount: 33,
      visibility: CommunityVisibility.open,
    ),
    'proje': const CommunityInfo(
      id: 'proje',
      name: 'Proje Ekibi',
      memberCount: 6,
      visibility: CommunityVisibility.secret,
      inviteCode: '482913',
    ),
  };

  /// Geçerli kullanıcı (myCommunities ile belirlenir) ve okulu.
  String _userId = '';
  String _schoolId = '';
  int _seq = 0;

  /// Kullanıcı kimliği → üye olduğu topluluklar. Katalogdaki `joined` /
  /// `isFounder` alanları kullanılmaz; her kullanıcı için buradan hesaplanır.
  final Map<String, Set<String>> _members = {};

  /// Topluluk → kurucu kullanıcı.
  final Map<String, String> _founders = {};

  Set<String> get _mine => _members.putIfAbsent(_userId, () => <String>{});

  /// Kullanıcı kimliği → topluluk → katılma zamanı.
  final Map<String, Map<String, DateTime>> _joinedAt = {};

  CommunityInfo _view(CommunityInfo c) => c.copyWith(
    joined: _mine.contains(c.id),
    isFounder: _founders[c.id] == _userId,
    joinedAt: _joinedAt[_userId]?[c.id],
  );

  @override
  Future<Community?> findBySchool(String schoolId) async {
    final directory = SchoolDirectory.cached ?? await _loadSchools();
    final school = directory.find(schoolId);
    return school == null ? _created[schoolId] : _fromSchool(school);
  }

  @override
  Future<Community> joinOrCreate(String schoolId) async {
    await Future<void>.delayed(_latency);
    final known = await findBySchool(schoolId);
    if (known != null) return known;
    return _created.putIfAbsent(schoolId, () {
      final name = schoolId[0].toUpperCase() + schoolId.substring(1);
      return Community(id: schoolId, name: name, shortName: name);
    });
  }

  @override
  Future<List<CommunityInfo>> myCommunities({
    required String userId,
    required Community school,
  }) async {
    await Future<void>.delayed(_latency);
    _userId = userId;
    _schoolId = school.id;
    _all.putIfAbsent(
      school.id,
      () => CommunityInfo(
        id: school.id,
        name: school.name,
        memberCount: 1240,
        visibility: CommunityVisibility.schoolOnly,
        schoolId: school.id,
        isSchool: true,
      ),
    );
    if (!_members.containsKey(userId)) {
      _members[userId] = <String>{}; // ilk görülen kullanıcı
      if (seedDemoMembership) {
        _mine.add(_demoCommunityId);
        _joinedAt[userId] = {_demoCommunityId: _now().subtract(_demoJoinedAgo)};
      }
    }
    _mine.add(school.id); // okul topluluğuna otomatik üye
    final mine = _all.values.where((c) => _mine.contains(c.id)).map(_view);
    final list = mine.toList()
      ..sort((a, b) => a.isSchool == b.isSchool ? 0 : (a.isSchool ? -1 : 1));
    return list;
  }

  bool _visibleToMe(CommunityInfo c) =>
      c.visibility == CommunityVisibility.open ||
      (c.visibility == CommunityVisibility.schoolOnly &&
          c.schoolId == _schoolId);

  @override
  Future<List<CommunityInfo>> search(String query) async {
    await Future<void>.delayed(_latency);
    if (query.trim().isEmpty) return const [];
    return _all.values
        .where((c) => _visibleToMe(c) && TextSearch.matches(c.name, query))
        .map(_view)
        .toList();
  }

  CommunityInfo _add(CommunityInfo c) {
    _mine.add(c.id);
    _joinedAt.putIfAbsent(_userId, () => {})[c.id] = _now();
    _all[c.id] = c.copyWith(memberCount: c.memberCount + 1);
    return _view(_all[c.id]!);
  }

  @override
  Future<CommunityInfo> join(String id) async {
    await Future<void>.delayed(_latency);
    final c = _all[id]!;
    if (_mine.contains(id)) return _view(c);
    // Okula özel topluluğa yalnızca aynı okulun üyeleri katılır (arama gizlese
    // de doğrudan istek burada da reddedilir).
    if (c.visibility == CommunityVisibility.schoolOnly &&
        c.schoolId != _schoolId) {
      throw const CommunityException(CommunityFailure.unknown);
    }
    return _add(c);
  }

  /// 6 haneli, yalnızca rakam; mevcut kodlarla çakışmaz.
  String _newCode() {
    var n = 100000 + (_seq * 7919 + 13579) % 900000;
    final used = _all.values.map((c) => c.inviteCode).toSet();
    while (used.contains('$n')) {
      n = 100000 + (n + 1) % 900000;
    }
    return '$n';
  }

  CommunityInfo _byCode(String code) {
    final key = code.trim();
    final found = _all.values.where((c) => c.inviteCode == key);
    if (key.isEmpty || found.isEmpty) {
      throw const CommunityException(CommunityFailure.invalidCode);
    }
    return found.first;
  }

  @override
  Future<CommunityInfo> previewByCode(String code) async {
    await Future<void>.delayed(_latency);
    final c = _byCode(code);
    if (_mine.contains(c.id)) {
      throw const CommunityException(CommunityFailure.alreadyMember);
    }
    return _view(c);
  }

  @override
  Future<CommunityInfo> joinByCode(String code) async {
    await Future<void>.delayed(_latency);
    final c = _byCode(code);
    if (_mine.contains(c.id)) {
      throw const CommunityException(CommunityFailure.alreadyMember);
    }
    return _add(c);
  }

  @override
  Future<CommunityInfo> create({
    required String name,
    required String description,
    required CommunityVisibility visibility,
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final id = 'c$_seq';
    _all[id] = CommunityInfo(
      id: id,
      name: name.trim(),
      description: description.trim(),
      memberCount: 1,
      visibility: visibility,
      schoolId: visibility == CommunityVisibility.schoolOnly ? _schoolId : null,
      // Davet kodu yalnızca gizli topluluklarda var; açık ve okula özel
      // topluluklara kodsuz katılınır.
      inviteCode: visibility == CommunityVisibility.secret ? _newCode() : null,
    );
    _founders[id] = _userId;
    _mine.add(id);
    // Oluşturan da "katılmış" sayılır: "Yeni" rozeti 24 saat görünür.
    _joinedAt.putIfAbsent(_userId, () => {})[id] = _now();
    return _view(_all[id]!);
  }

  @override
  Future<bool> isNameAvailable(String name) async {
    final key = TextSearch.normalize(name.trim());
    return !_all.values.any((c) => TextSearch.normalize(c.name.trim()) == key);
  }

  @override
  Future<CommunityInfo> setVisibility(
    String id,
    CommunityVisibility next,
  ) async {
    await Future<void>.delayed(_latency);
    final c = _all[id];
    if (c == null || c.isSchool || _founders[id] != _userId) {
      throw const CommunityException(CommunityFailure.unknown);
    }
    _all[id] = c.withVisibility(
      next,
      inviteCode: next == CommunityVisibility.secret
          ? (c.inviteCode ?? _newCode())
          : null,
      schoolId: next == CommunityVisibility.schoolOnly ? _schoolId : null,
    );
    return _view(_all[id]!);
  }

  @override
  Future<void> leave(String id) async {
    await Future<void>.delayed(_latency);
    final c = _all[id];
    if (c == null || c.isSchool || !_mine.remove(id)) return;
    _joinedAt[_userId]?.remove(id);
    _all[id] = c.copyWith(memberCount: c.memberCount - 1);
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(_latency);
    _all.remove(id);
    _founders.remove(id);
    for (final set in _members.values) {
      set.remove(id);
    }
    for (final times in _joinedAt.values) {
      times.remove(id);
    }
  }
}

class MockListingRepository implements ListingRepository {
  /// [failPublish]: 3.06a / 3.12a "Yayınlanamadı" durumunu denemek için ilk
  /// [failPublish] yayın denemesi hata verir.
  MockListingRepository({this.failPublish = 0})
    : _items = (MockSeed.enabled ? seedListings() : <Listing>[])
          .map(_withAvatar)
          .toList();

  int failPublish;

  /// Örnek kişilerin profil resmi (yeni ilanlarda da).
  static Listing _withAvatar(Listing l) => l.ownerAvatar != null
      ? l
      : l.copyWith(ownerAvatar: mockAvatars[l.ownerName]);

  final List<Listing> _items;
  final StreamController<List<Listing>> _ctrl =
      StreamController<List<Listing>>.broadcast();
  int _seq = 100;

  void _emit() => _ctrl.add(List.unmodifiable(_items));

  @override
  List<Listing> get current => List.unmodifiable(_items);

  @override
  Stream<List<Listing>> watchListings() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Listing? byId(String id) {
    for (final l in _items) {
      if (l.id == id) return l;
    }
    return null;
  }

  @override
  Future<String> nextId() async => 'new-${_seq++}';

  @override
  Future<Listing> add(Listing listing) async {
    await Future<void>.delayed(_latency);
    if (failPublish > 0) {
      failPublish--;
      throw const PublishException();
    }
    _items.insert(0, _withAvatar(listing));
    _emit();
    return listing;
  }

  @override
  Future<Listing?> update(Listing listing) async {
    await Future<void>.delayed(_latency);
    final i = _items.indexWhere((l) => l.id == listing.id);
    if (i < 0) return null;
    if (failPublish > 0) {
      failPublish--;
      throw const PublishException();
    }
    _items[i] = _withAvatar(listing);
    _emit();
    return _items[i];
  }

  @override
  Future<void> unpublish(String id) async {
    await Future<void>.delayed(_latency);
    _items.removeWhere((l) => l.id == id);
    _emit();
  }

  @override
  List<ListingResponse> responsesFor(String id) => seedResponses(byId(id));

  @override
  Future<void> toggleFavorite(String id) async {
    final i = _items.indexWhere((l) => l.id == id);
    if (i < 0) return;
    await setFavorite(id, !_items[i].isFavorite);
  }

  @override
  Future<void> setFavorite(String id, bool value, {DateTime? at}) async {
    final i = _items.indexWhere((l) => l.id == id);
    if (i < 0) return;
    final old = _items[i];
    if (old.isFavorite == value) return;
    _items[i] = value
        ? old.copyWith(
            isFavorite: true,
            favoritedAt: at ?? DateTime.now(),
            favoriteCount: old.favoriteCount + 1,
          )
        : old.copyWith(
            isFavorite: false,
            clearFavoritedAt: true,
            favoriteCount: old.favoriteCount > 0 ? old.favoriteCount - 1 : 0,
          );
    _emit();
  }
}

class MockChatRepository implements ChatRepository {
  MockChatRepository() : _chats = MockSeed.enabled ? seedChats() : <Chat>[];

  final List<Chat> _chats;
  final StreamController<List<Chat>> _ctrl =
      StreamController<List<Chat>>.broadcast();
  int _seq = 0;

  @override
  List<Chat> get current => List.unmodifiable(_chats);

  @override
  Stream<List<Chat>> watchChats() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  @override
  Chat? byId(String id) {
    for (final c in _chats) {
      if (c.id == id) return c;
    }
    for (final c in _drafts) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// [openDirectChat] ile açılıp henüz mesaj yazılmamış sohbetler: listede
  /// görünmez (`Chat.last` boş listede çalışmaz), ilk mesajla listeye geçer.
  final List<Chat> _drafts = [];

  void _emit() => _ctrl.add(List.unmodifiable(_chats));

  @override
  Future<void> sendMessage(String chatId, String text) async {
    final d = _drafts.indexWhere((c) => c.id == chatId);
    if (d >= 0) _chats.insert(0, _drafts.removeAt(d));
    final i = _chats.indexWhere((c) => c.id == chatId);
    if (i < 0) return;
    final msg = Message(
      id: 'sent-${_seq++}',
      text: text,
      sentAt: DateTime.now(),
      fromMe: true,
    );
    final chat = _chats.removeAt(i);
    // Son yazışma en üstte görünür.
    _chats.insert(0, chat.copyWith(messages: [...chat.messages, msg]));
    _emit();
  }

  @override
  Future<void> markRead(String chatId) async {
    final i = _chats.indexWhere((c) => c.id == chatId);
    if (i < 0 || _chats[i].unread == 0) return;
    _chats[i] = _chats[i].copyWith(unread: 0);
    _emit();
  }

  @override
  Future<void> respond(
    String chatId,
    String messageId, {
    required bool accept,
  }) async {
    final i = _chats.indexWhere((c) => c.id == chatId);
    if (i < 0) return;
    final chat = _chats[i];
    _chats[i] = chat.copyWith(
      messages: [
        for (final m in chat.messages)
          m.id == messageId
              ? m.copyWith(accepted: accept, rejected: !accept)
              : m,
      ],
    );
    _emit();
  }

  final Set<String> _blocked = <String>{};

  @override
  Future<void> removeChat(String chatId) async {
    _chats.removeWhere((c) => c.id == chatId);
    _emit();
  }

  @override
  Future<void> blockPeer(String chatId) async {
    final chat = byId(chatId);
    if (chat != null) _blocked.add(chat.peerName);
    await removeChat(chatId);
  }

  @override
  String? chatIdForPeer(String peerName) {
    for (final c in _chats) {
      if (c.peerName == peerName) return c.id;
    }
    return null;
  }

  @override
  Future<Chat> startChat({
    required String peerName,
    required String listingTitle,
    required ListingKind listingKind,
    required String firstMessage,
    String peerId = '',
    String listingId = '',
  }) async {
    for (final c in _chats) {
      final samePeer = peerId.isNotEmpty && c.peerId.isNotEmpty
          ? c.peerId == peerId
          : c.peerName == peerName;
      final sameItem = listingId.isNotEmpty && c.listingId.isNotEmpty
          ? c.listingId == listingId
          : c.listingTitle == listingTitle;
      if (samePeer && sameItem) return c;
    }
    final chat = Chat(
      id: 'chat-${_seq++}',
      peerId: peerId,
      listingId: listingId,
      peerName: peerName,
      peerInitials: initialsOf(peerName),
      peerTone: toneFor(peerName),
      listingTitle: listingTitle,
      listingKind: listingKind,
      messages: [
        Message(
          id: 'sent-${_seq++}',
          text: firstMessage,
          sentAt: DateTime.now(),
          fromMe: true,
          kind: MessageKind.response,
        ),
      ],
    );
    _chats.insert(0, chat);
    _emit();
    return chat;
  }

  @override
  Future<Chat> openDirectChat({
    required String peerName,
    String peerId = '',
    String listingTitle = '',
    ListingKind listingKind = ListingKind.ilan,
    String listingId = '',
  }) async {
    bool samePeer(Chat c) => peerId.isNotEmpty && c.peerId.isNotEmpty
        ? c.peerId == peerId
        : c.peerName == peerName;
    bool sameItem(Chat c) => listingId.isNotEmpty && c.listingId.isNotEmpty
        ? c.listingId == listingId
        : c.listingTitle == listingTitle;
    final all = [..._chats, ..._drafts];
    for (final c in all) {
      if (samePeer(c) && sameItem(c)) return c;
    }
    // Eşya verilmediyse (başka profil → Mesaj) kişiyle herhangi bir sohbet.
    if (listingTitle.isEmpty && listingId.isEmpty) {
      for (final c in all) {
        if (samePeer(c)) return c;
      }
    }
    final chat = Chat(
      id: 'chat-${_seq++}',
      peerId: peerId,
      listingId: listingId,
      peerName: peerName,
      peerInitials: initialsOf(peerName),
      peerTone: toneFor(peerName),
      listingTitle: listingTitle,
      listingKind: listingKind,
      messages: const [],
    );
    _drafts.add(chat);
    _emit();
    return chat;
  }
}

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository()
    : _items = MockSeed.enabled ? seedNotifications() : <AppNotification>[];

  final List<AppNotification> _items;
  final StreamController<List<AppNotification>> _ctrl =
      StreamController<List<AppNotification>>.broadcast();

  @override
  List<AppNotification> get current => List.unmodifiable(_items);

  @override
  Stream<List<AppNotification>> watchNotifications() => Stream.multi((c) {
    c.add(current);
    final sub = _ctrl.stream.listen(c.add);
    c.onCancel = sub.cancel;
  });

  void _emit() => _ctrl.add(List.unmodifiable(_items));

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    _emit();
  }

  @override
  Future<void> markRead(String id) async {
    final i = _items.indexWhere((n) => n.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(isRead: true);
    _emit();
  }

  @override
  Future<void> markReturned(String id) async {
    _items.removeWhere((n) => n.id == id);
    _emit();
  }
}

class MockUserRepository implements UserRepository {
  final List<Loan> _loans = MockSeed.enabled ? seedLoans() : <Loan>[];

  @override
  Future<List<Loan>> loans(LoanDirection direction) async {
    await Future<void>.delayed(_latency);
    return _loans.where((l) => l.direction == direction).toList();
  }

  @override
  Future<int> count(LoanDirection direction) async =>
      _loans.where((l) => l.direction == direction).length;

  @override
  Future<List<PendingItem>> pending() async {
    await Future<void>.delayed(_latency);
    return [
      const PendingItem(
        kind: PendingKind.newResponses,
        itemTitle: 'Kamp sandalyesi',
        count: 2,
      ),
      const PendingItem(kind: PendingKind.overdue, itemTitle: 'Darbeli matkap'),
      PendingItem(
        kind: PendingKind.handover,
        itemTitle: 'Kamp sandalyesi',
        when: DateTime(DateTime.now().year, 11, 21, 14),
      ),
    ];
  }
}

class MockSettingsRepository implements SettingsRepository {
  /// Her yeni kullanıcının başlangıç engel listesi (mock örneği).
  static const List<BlockedUser> _seedBlocked = [
    BlockedUser(
      id: 'u-mert',
      name: 'Mert Y.',
      initials: 'MY',
      communityName: 'Yıldız Teknik Üniversitesi',
    ),
    BlockedUser(
      id: 'u-kaan',
      name: 'Kaan D.',
      initials: 'KD',
      communityName: 'Yıldız Teknik Üniversitesi',
    ),
  ];

  /// Kullanıcı kimliği → tercihler / engel listesi (hesaplar arası sızmaz).
  final Map<String, NotificationPrefs> _prefs = {};
  final Map<String, List<BlockedUser>> _blocked = {};

  List<BlockedUser> _blockedOf(String userId) => _blocked.putIfAbsent(
    userId,
    () => MockSeed.enabled ? List.of(_seedBlocked) : <BlockedUser>[],
  );

  @override
  Future<NotificationPrefs> notificationPrefs(String userId) async {
    await Future<void>.delayed(_latency);
    return _prefs[userId] ?? const NotificationPrefs();
  }

  @override
  Future<void> saveNotificationPrefs(
    String userId,
    NotificationPrefs prefs,
  ) async {
    _prefs[userId] = prefs;
  }

  @override
  Future<List<BlockedUser>> blockedUsers(String userId) async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_blockedOf(userId));
  }

  @override
  Future<void> unblock(String userId, String id) async {
    await Future<void>.delayed(_latency);
    _blockedOf(userId).removeWhere((b) => b.id == id);
  }
}
