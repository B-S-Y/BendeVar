import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// 3.14 / 3.15 · Sahibin görünümü: kayıt, yanıt verenler, yayından kaldırma.
class OwnerListingViewModel extends ChangeNotifier {
  OwnerListingViewModel(this._repo, this.id) {
    _listing = _repo.byId(id);
    _sub = _repo.watchListings().listen((_) {
      _listing = _repo.byId(id);
      notifyListeners();
    });
  }

  final ListingRepository _repo;
  final String id;
  StreamSubscription<List<Listing>>? _sub;
  Listing? _listing;
  bool _busy = false;

  Listing? get listing => _listing;
  bool get busy => _busy;

  List<ListingResponse> get responses => _repo.responsesFor(id);

  /// 3.14b / 3.15b · Yayından kaldırır. Başarılıysa true.
  Future<bool> unpublish() async {
    if (_busy) return false;
    _busy = true;
    notifyListeners();
    try {
      await _repo.unpublish(id);
      return true;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
