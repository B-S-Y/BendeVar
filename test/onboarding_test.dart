import 'package:bende_var/features/auth/view/auth_stage.dart';
import 'package:bende_var/features/auth/view/help_page.dart';
import 'package:bende_var/features/onboarding/view/onboarding_page.dart';
import 'package:bende_var/features/onboarding/viewmodel/onboarding_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

const _next = Key('onboarding-next');
const _skip = Key('onboarding-skip');

double _dotWidth(WidgetTester tester, int i) =>
    tester.getSize(find.byKey(Key('onboarding-dot-$i'))).width;

Future<bool> _seenSaved() async =>
    (await SharedPreferences.getInstance()).getBool(OnboardingViewModel.key) ??
    false;

void main() {
  setUpAll(initTestEnv);

  testWidgets('İlk açılış: splash → tanıtım; 4 sayfa, Başla → Karşılama', (
    tester,
  ) async {
    await pumpApp(tester, onboardingSeen: false);

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(AuthStage), findsNothing);
    expect(find.text('İhtiyacın topluluğunda'), findsOneWidget);
    expect(find.text('İleri'), findsOneWidget);
    expect(find.byKey(_skip), findsOneWidget);
    expect(_dotWidth(tester, 0), greaterThan(_dotWidth(tester, 1)));

    await tester.tap(find.byKey(_next));
    await tester.pumpAndSettle();
    expect(find.text('Bende var'), findsOneWidget);
    expect(_dotWidth(tester, 1), greaterThan(_dotWidth(tester, 0)));

    await tester.tap(find.byKey(_next));
    await tester.pumpAndSettle();
    expect(find.text('İhtiyacım var'), findsOneWidget);

    await tester.tap(find.byKey(_next));
    await tester.pumpAndSettle();
    expect(find.text('Anlaş, teslim et, puanla'), findsOneWidget);
    // Son sayfa: "Başla", "Atla" görünmez.
    expect(find.text('Başla'), findsOneWidget);
    expect(find.text('İleri'), findsNothing);
    expect(
      tester.widget<Visibility>(
        find.ancestor(of: find.byKey(_skip), matching: find.byType(Visibility)),
      ).visible,
      isFalse,
    );

    await tester.tap(find.byKey(_next));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(AuthStage), findsOneWidget);
    expect(await _seenSaved(), isTrue);
  });

  testWidgets('Kaydırarak sayfa değişir', (tester) async {
    await pumpApp(tester, onboardingSeen: false);
    await tester.fling(
      find.byKey(const Key('onboarding-pages')),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Bende var'), findsOneWidget);
    expect(_dotWidth(tester, 1), greaterThan(_dotWidth(tester, 0)));
  });

  testWidgets('Atla → Karşılama, bir daha gösterilmez', (tester) async {
    await pumpApp(tester, onboardingSeen: false);
    await tester.tap(find.byKey(_skip));
    await tester.pumpAndSettle();
    expect(find.byType(AuthStage), findsOneWidget);
    expect(await _seenSaved(), isTrue);
  });

  testWidgets('Daha önce görüldüyse doğrudan Karşılama', (tester) async {
    await pumpApp(
      tester,
      onboardingSeen: false,
      prefsValues: {OnboardingViewModel.key: true},
    );
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(AuthStage), findsOneWidget);
  });

  testWidgets('EN: metinler İngilizce, son sayfada "Get started"', (
    tester,
  ) async {
    await pumpApp(tester, onboardingSeen: false, locale: const Locale('en'));
    expect(find.text('Your community has it'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(_next));
      await tester.pumpAndSettle();
    }
    expect(find.text('Agree, hand over, rate'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('Yardım ve destek → Tanıtımı tekrar göster → Başla → geri', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);
    await tester.tap(find.byIcon(LucideIcons.user));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gizlilik ve destek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yardım ve destek'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tanıtımı tekrar göster'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('İhtiyacın topluluğunda'), findsOneWidget);

    await tester.tap(find.byKey(_skip));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(HelpPage), findsOneWidget);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Küçük ekran + büyük yazı ($theme): taşma yok', (
      tester,
    ) async {
      useAndroidScreen(tester);
      tester.view.physicalSize = const Size(640, 1136);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => OnboardingViewModel(),
          child: wrap(const OnboardingPage(), theme: theme),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(_next));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
