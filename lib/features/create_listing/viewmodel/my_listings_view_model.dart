import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/repositories.dart';

/// Kullanıcının kendi ilanları ve ihtiyaçları (Profil → "İhtiyaçlarım ve
/// ilanlarım"). Bunlar Ana Sayfa'da görünmez.
class MyListingsViewModel extends ChangeNotifier {
  MyListingsViewModel(this._repo, this.ownerName) {
    _all = _repo.current;
    _sub = _repo.watchListings().listen((items) {
      _all = items;
      notifyListeners();
    });
  }

  final ListingRepository _repo;
  final String ownerName;
  StreamSubscription<List<Listing>>? _sub;
  List<Listing> _all = const [];
  ListingKind _kind = ListingKind.ilan;

  ListingKind get kind => _kind;

  void setKind(ListingKind k) {
    if (k == _kind) return;
    _kind = k;
    notifyListeners();
  }

  List<Listing> of(ListingKind k) {
    final list = _all
        .where((l) => l.kind == k && l.ownerName == ownerName)
        .toList();
    list.sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return list;
  }

  List<Listing> get visible => of(_kind);

  /// Karttaki "N yanıt" rozeti.
  int responseCount(String id) => _repo.responsesFor(id).length;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
