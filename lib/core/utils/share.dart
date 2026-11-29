import 'package:flutter/services.dart';

/// Android'in kendi paylaşım penceresi (ek paket yok). Kanal karşılığı:
/// `android/app/src/main/kotlin/com/bendevar/bende_var/MainActivity.kt`.
abstract final class ShareService {
  static const MethodChannel _channel = MethodChannel('bendevar/share');

  /// Paylaşım penceresini açar. Kanal yoksa (test, başka platform) metni
  /// panoya kopyalar ve `false` döner.
  static Future<bool> shareText(String text, {String? title}) async {
    try {
      await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'title': title,
      });
      return true;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    } on PlatformException {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }
}
