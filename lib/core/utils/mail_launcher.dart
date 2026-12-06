import 'package:flutter/services.dart';

/// Cihazın mail uygulamasını açar (Android: MainActivity.kt, "openMailApp").
/// Ek paket yok. Uygulama bulunamazsa ya da kanal yoksa (testlerde) false.
class MailLauncher {
  const MailLauncher();

  static const MethodChannel channel = MethodChannel(
    'com.bendevar.bende_var/mail',
  );

  Future<bool> openMailApp() async {
    try {
      return await channel.invokeMethod<bool>('openMailApp') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
