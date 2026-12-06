import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/core/utils/mail_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void handle(Future<Object?>? Function(MethodCall) h) =>
      messenger.setMockMethodCallHandler(MailLauncher.channel, h);

  tearDown(
    () => messenger.setMockMethodCallHandler(MailLauncher.channel, null),
  );

  test('uygulama açılırsa true', () async {
    String? method;
    handle((call) async {
      method = call.method;
      return true;
    });
    expect(await const MailLauncher().openMailApp(), isTrue);
    expect(method, 'openMailApp');
  });

  test('mail uygulaması yoksa false', () async {
    handle((_) async => false);
    expect(await const MailLauncher().openMailApp(), isFalse);
  });

  test('boş yanıt false sayılır', () async {
    handle((_) async => null);
    expect(await const MailLauncher().openMailApp(), isFalse);
  });

  test('hata (PlatformException) false', () async {
    handle((_) async => throw PlatformException(code: 'x'));
    expect(await const MailLauncher().openMailApp(), isFalse);
  });

  test('kanal yoksa (MissingPluginException) false', () async {
    expect(await const MailLauncher().openMailApp(), isFalse);
  });
}
