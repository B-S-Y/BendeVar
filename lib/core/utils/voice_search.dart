import 'package:speech_to_text/speech_to_text.dart';

/// Sesli arama (2.05/2.06). Cihazın konuşma tanıma servisini kullanır;
/// mikrofon izni ilk kullanımda Android tarafından sorulur.
abstract class VoiceSearch {
  /// Servis hazır mı (izin verildi ve tanıma servisi var mı).
  Future<bool> init();

  /// Dinlemeye başlar. [onText] her ara sonuçta, [onDone] dinleme bitince
  /// (son metinle; hiçbir şey duyulmadıysa boş) çağrılır.
  Future<void> listen({
    required String localeId,
    required void Function(String text) onText,
    required void Function(String text) onDone,
  });

  Future<void> stop();
}

class SpeechVoiceSearch implements VoiceSearch {
  SpeechVoiceSearch();

  /// Bir aramada en uzun dinleme ve sessizlikte bitirme süresi.
  static const Duration listenFor = Duration(seconds: 10);
  static const Duration pauseFor = Duration(seconds: 3);

  final SpeechToText _stt = SpeechToText();
  bool _ready = false;
  String _last = '';
  void Function(String)? _onDone;
  bool _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    _onDone?.call(_last);
  }

  @override
  Future<bool> init() async {
    if (_ready) return true;
    try {
      _ready = await _stt.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus ||
              status == SpeechToText.notListeningStatus) {
            _finish();
          }
        },
        onError: (_) => _finish(),
      );
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String text) onText,
    required void Function(String text) onDone,
  }) async {
    _last = '';
    _finished = false;
    _onDone = onDone;
    await _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenFor: listenFor,
        pauseFor: pauseFor,
      ),
      onResult: (r) {
        _last = r.recognizedWords;
        onText(_last);
        if (r.finalResult) _finish();
      },
    );
  }

  @override
  Future<void> stop() async {
    _finished = true;
    await _stt.stop();
  }
}
