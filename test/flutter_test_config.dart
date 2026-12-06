import 'dart:async';

import 'package:bende_var/data/mock/mock_data.dart';

/// Tüm testlerden önce çalışır. Uygulama varsayılan olarak boş (örnek verisiz)
/// açılır; testlerin çoğu örnek veriye dayandığı için burada açılır. Boş
/// başlangıcı deneyen test (empty_start_test.dart) kendisi kapatır.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  MockSeed.enabled = true;
  await testMain();
}
