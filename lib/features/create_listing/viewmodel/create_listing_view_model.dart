import 'package:flutter/foundation.dart';

import '../../../core/utils/validators.dart';
import '../../../data/models/community_models.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// 3.02 (ilan) ve 3.11 (ihtiyaç) formlarının, 3.06 / 3.12 önizlemesinin ve
/// 3.14a / 3.15a düzenlemesinin ortak ViewModel'i.
class CreateListingViewModel extends ChangeNotifier {
  CreateListingViewModel({
    required this.kind,
    required this.repo,
    required this.ownerName,
    required this.ownerId,
    this.communities = const [],
    this.schoolShort = '',
    this.editing,
  }) {
    final e = editing;
    if (e != null) {
      title = e.title;
      description = e.description;
      category = e.category;
      condition = e.condition;
      urgency = e.urgency ?? Urgency.thisWeek;
      paid = !e.isFree;
      priceText = e.isFree ? '' : _plain(e.price!);
      priceUnit = e.priceUnit ?? PriceUnit.daily;
      from = e.availableFrom;
      to = e.availableTo;
      maxLoanText = e.maxLoanDays?.toString() ?? '';
      pickupPlace = e.pickupPlace;
      photos = [...e.photos];
      selectedCommunityIds = {...e.sharedCommunityIds};
    }
    _selectSchoolByDefault();
  }

  /// Okul topluluğu varsayılan olarak seçili gelir.
  void _selectSchoolByDefault() {
    if (selectedCommunityIds.isNotEmpty) return;
    for (final c in communities) {
      if (c.isSchool) selectedCommunityIds = {c.id};
    }
  }

  /// Topluluk listesi sonradan (yüklenince) gelirse.
  void setCommunities(List<CommunityInfo> list) {
    if (_disposed) return;
    communities = list;
    _selectSchoolByDefault();
    notifyListeners();
  }

  final ListingKind kind;
  final ListingRepository repo;
  final String ownerName;

  /// Giriş yapmış kullanıcının kimliği ([AppUser.id]); ilanın `ownerId`'si.
  final String ownerId;

  /// "Paylaşılacak topluluklar" seçenekleri (üyesi olunanlar).
  List<CommunityInfo> communities;

  /// Okul topluluğunun kısa adı (Ana Sayfa süzgeci bununla eşleşir).
  final String schoolShort;

  /// Düzenleme modunda var olan kayıt.
  final Listing? editing;

  /// En fazla eklenebilir fotoğraf sayısı.
  static const int maxPhotos = 5;

  String title = '';
  String description = '';
  ListingCategory? category;
  ListingCondition? condition;
  Urgency urgency = Urgency.thisWeek;
  bool paid = false;
  String priceText = '';
  PriceUnit priceUnit = PriceUnit.daily;
  DateTime? from;
  DateTime? to;
  String maxLoanText = '';
  String pickupPlace = '';
  List<String> photos = [];
  int get photoCount => photos.length;
  Set<String> selectedCommunityIds = {};

  bool _submitted = false;
  bool _saving = false;
  bool _previewing = false;
  bool _publishFailed = false;
  bool _dirty = false;
  bool _disposed = false;

  bool get isIlan => kind == ListingKind.ilan;
  bool get isEdit => editing != null;
  bool get saving => _saving;
  bool get previewing => _previewing;
  bool get publishFailed => _publishFailed;

  /// Kullanıcı formda bir şey değiştirdi mi? (çıkış onayı)
  bool get isDirty => _dirty;

  static String _plain(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toString();

  // --- Hatalar (yalnızca gönderimden sonra görünür) -------------------------

  bool get photoError => _submitted && isIlan && photoCount == 0;
  bool get titleError => _submitted && Validators.requiredText(title) != null;
  bool get categoryError => _submitted && category == null;
  bool get conditionError => _submitted && isIlan && condition == null;
  bool get datesMissingError => _submitted && (from == null || to == null);
  bool get datesOrderError =>
      _submitted && from != null && to != null && to!.isBefore(from!);
  bool get priceError =>
      _submitted && paid && !Validators.validPrice(priceText);
  bool get communityError =>
      _submitted && communities.isNotEmpty && selectedCommunityIds.isEmpty;

  /// Kırmızı işaretli alan sayısı ("N alanı kontrol etmen gerekiyor").
  int get errorCount => [
    photoError,
    titleError,
    categoryError,
    conditionError,
    datesMissingError || datesOrderError,
    priceError,
    communityError,
  ].where((e) => e).length;

  bool get isValid {
    final wasSubmitted = _submitted;
    _submitted = true;
    final ok = errorCount == 0;
    _submitted = wasSubmitted;
    return ok;
  }

  // --- Alan değiştiriciler --------------------------------------------------

  void _touch(VoidCallback change) {
    change();
    _dirty = true;
    notifyListeners();
  }

  void setTitle(String v) => _touch(() => title = v);
  void setDescription(String v) {
    description = v;
    _dirty = true;
  }

  void setCategory(ListingCategory c) => _touch(() => category = c);
  void setCondition(ListingCondition c) => _touch(() => condition = c);
  void setUrgency(Urgency u) => _touch(() => urgency = u);
  void setPaid(bool v) => _touch(() => paid = v);
  void setPriceText(String v) => _touch(() => priceText = v);
  void setPriceUnit(PriceUnit u) => _touch(() => priceUnit = u);
  void setMaxLoan(String v) {
    maxLoanText = v;
    _dirty = true;
  }

  void setPickup(String v) {
    pickupPlace = v;
    _dirty = true;
  }

  /// 3.05 · Tarih aralığı.
  void setRange(DateTime start, DateTime end) => _touch(() {
    from = start;
    to = end;
  });

  /// 3.04 · Seçilen/çekilen fotoğrafın yolunu ekler; sınır [maxPhotos].
  void addPhoto(String path) {
    if (photoCount >= maxPhotos) return;
    _touch(() => photos.add(path));
  }

  void removePhotoAt(int index) {
    if (index < 0 || index >= photos.length) return;
    _touch(() => photos.removeAt(index));
  }

  void toggleCommunity(String id) => _touch(() {
    if (!selectedCommunityIds.remove(id)) selectedCommunityIds.add(id);
  });

  // --- Önizleme / yayın -----------------------------------------------------

  /// "Önizle": hatalıysa false döner ve hatalar görünür; değilse önizlemeye
  /// geçer.
  bool goPreview() {
    _submitted = true;
    if (errorCount > 0) {
      notifyListeners();
      return false;
    }
    _previewing = true;
    _publishFailed = false;
    notifyListeners();
    return true;
  }

  /// Önizlemeden forma ("Düzenle").
  void backToForm() {
    _previewing = false;
    _publishFailed = false;
    notifyListeners();
  }

  int? get _maxLoanDays => int.tryParse(maxLoanText.trim());

  String get _primaryCommunityShort {
    for (final c in communities) {
      if (selectedCommunityIds.contains(c.id) && c.isSchool) return schoolShort;
    }
    for (final c in communities) {
      if (selectedCommunityIds.contains(c.id)) return c.id;
    }
    return editing?.communityShort ?? schoolShort;
  }

  double? get _price =>
      paid ? double.parse(priceText.trim().replaceAll(',', '.')) : null;

  /// Formdaki değerlerden kayıt (önizleme ve yayın için).
  Listing build({String id = 'preview', DateTime? at}) {
    return Listing(
      id: id,
      kind: kind,
      title: title.trim(),
      category: category ?? ListingCategory.other,
      condition: isIlan ? condition : null,
      mode: ListingMode.lend,
      price: _price,
      priceUnit: paid ? priceUnit : null,
      description: description.trim(),
      availableFrom: from,
      availableTo: to,
      urgency: isIlan ? null : urgency,
      maxLoanDays: isIlan ? _maxLoanDays : null,
      pickupPlace: pickupPlace.trim(),
      photos: isIlan ? List.of(photos) : const [],
      sharedCommunityIds: selectedCommunityIds.toList(),
      communityShort: _primaryCommunityShort,
      ownerName: ownerName,
      ownerId: ownerId,
      postedAt: at ?? DateTime.now(),
    );
  }

  /// Düzenlenen kaydın yeni hâli (favori, tarih gibi diğer alanlar korunur).
  Listing _edited() => editing!.copyWith(
    title: title.trim(),
    category: category,
    condition: isIlan ? condition : null,
    price: _price,
    priceUnit: paid ? priceUnit : null,
    clearPrice: !paid,
    description: description.trim(),
    availableFrom: from,
    availableTo: to,
    urgency: isIlan ? null : urgency,
    maxLoanDays: isIlan ? _maxLoanDays : null,
    clearMaxLoanDays: !isIlan || _maxLoanDays == null,
    pickupPlace: pickupPlace.trim(),
    photos: isIlan ? List.of(photos) : const [],
    sharedCommunityIds: selectedCommunityIds.toList(),
    communityShort: _primaryCommunityShort,
  );

  /// "Yayınla" (3.06 / 3.12). Ağ hatasında null döner ve [publishFailed] olur.
  Future<Listing?> publish() async {
    if (_saving) return null;
    _saving = true;
    _publishFailed = false;
    notifyListeners();
    try {
      final id = await repo.nextId();
      final listing = await repo.add(build(id: id));
      return listing;
    } on PublishException {
      _publishFailed = true;
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// "Değişiklikleri kaydet" (3.14a / 3.15a). Geçersizse ya da ağ hatasında
  /// null döner.
  Future<Listing?> saveEdit() async {
    _submitted = true;
    if (errorCount > 0) {
      notifyListeners();
      return null;
    }
    if (_saving) return null;
    _saving = true;
    _publishFailed = false;
    notifyListeners();
    try {
      final saved = await repo.update(_edited());
      // Kaydedildi: sayfadan çıkarken "yarıda bırak" onayı sorulmaz.
      if (saved != null) _dirty = false;
      return saved;
    } on PublishException {
      _publishFailed = true;
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
