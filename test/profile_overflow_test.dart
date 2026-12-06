import 'package:bende_var/data/mock/mock_profile_repository.dart';
import 'package:bende_var/features/profile/view/loans_page.dart';
import 'package:bende_var/features/profile/view/needs_pages.dart';
import 'package:bende_var/features/profile/viewmodel/profile_view_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'test_helpers.dart';

/// Gerçek telefon (360 dp genişlik) ve büyük yazı boyutunda "right overflowed"
/// çıkmamalı (İşlem geçmişi ve Ödünçlerim süzgeç çipleri).
void main() {
  setUpAll(initTestEnv);

  Future<void> pumpPage<T extends ChangeNotifier>(
    WidgetTester tester,
    T vm,
    Widget page,
    double scale,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340); // 360×780 dp
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ChangeNotifierProvider<T>.value(value: vm, child: wrap(page)),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    testWidgets('İşlem geçmişi taşmaz (yazı ×$scale)', (tester) async {
      final vm = HistoryViewModel(MockProfileRepository());
      await pumpPage(tester, vm, const HistoryPage(), scale);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ödünçlerim taşmaz (yazı ×$scale)', (tester) async {
      final vm = LoansViewModel(MockProfileRepository());
      await pumpPage(tester, vm, const LoansPage(), scale);
      expect(tester.takeException(), isNull);
    });
  }
}
