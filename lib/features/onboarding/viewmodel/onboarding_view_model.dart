import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tanıtım (onboarding): ilk açılışta bir kez gösterilir. "Atla" ya da
/// "Başla" ile bitirilince `shared_preferences`'a yazılır, bir daha açılmaz.
/// Yardım ve destek'ten tekrar izlenebilir.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel([this._prefs]) : _seen = false;

  /// Önceden görülmüş sayılan tanıtım (testler ve tanıtımsız açılışlar).
  OnboardingViewModel.seen() : _prefs = null, _seen = true;

  static const String key = 'onboarding_seen';

  /// Tanıtım sayfası sayısı.
  static const int pageCount = 4;

  final SharedPreferences? _prefs;
  bool _seen;
  int _page = 0;

  bool get seen => _seen;
  int get page => _page;
  bool get isLast => _page == pageCount - 1;

  Future<void> load() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    _seen = p.getBool(key) ?? false;
    notifyListeners();
  }

  /// Sayfa değişti (kaydırma ya da "İleri").
  void setPage(int index) {
    final i = index.clamp(0, pageCount - 1);
    if (i == _page) return;
    _page = i;
    notifyListeners();
  }

  /// Sayfa açılırken ilk sayfadan başlar. Sayfa henüz çizilmediği için
  /// dinleyicilere haber verilmez (çizim sırasında bildirim hatası olmasın).
  void restart() => _page = 0;

  /// "Atla" ya da "Başla": tanıtım görüldü.
  Future<void> complete() async {
    _seen = true;
    notifyListeners();
    final p = _prefs ?? await SharedPreferences.getInstance();
    await p.setBool(key, true);
  }
}
