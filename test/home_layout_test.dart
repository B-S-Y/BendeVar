import 'dart:ui' show Tristate;

import 'package:bende_var/core/theme/app_spacing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

/// Ana Sayfa düzen değişiklikleri: açılır arama, sıralama Filtrele'de,
/// "Yukarı çık" düğmesi.
void main() {
  setUpAll(initTestEnv);

  Future<void> openHome(WidgetTester tester) async {
    await pumpApp(tester);
    await signIn(tester);
    expect(find.byKey(const Key('community-picker')), findsOneWidget);
  }

  Finder key(String k) => find.byKey(Key(k));

  testWidgets('Normalde seçici + büyüteç + filtre aynı satırda', (
    tester,
  ) async {
    await openHome(tester);
    final picker = tester.getRect(key('community-picker'));
    final search = tester.getRect(key('search-open'));
    final filter = tester.getRect(key('filter-button'));
    expect((picker.center.dy - search.center.dy).abs(), lessThan(4));
    expect((picker.center.dy - filter.center.dy).abs(), lessThan(4));
    expect(search.left, greaterThanOrEqualTo(picker.right));
    expect(key('search-field'), findsNothing);
    expect(key('search-dot'), findsNothing);
    expect(key('sort-button'), findsNothing);
  });

  testWidgets(
    'Büyüteç: alan açılır, seçici gizlenir; × ile geri, nokta kalır',
    (tester) async {
      await openHome(tester);
      await tester.tap(key('search-open'));
      await tester.pumpAndSettle();
      expect(key('community-picker'), findsNothing);
      expect(key('search-close'), findsOneWidget);
      final field = tester.widget<EditableText>(
        find.descendant(
          of: key('search-field'),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.focusNode.hasFocus, isTrue);

      await tester.enterText(key('search-field'), 'Casio');
      await tester.pumpAndSettle();
      expect(find.text('1 ilan'), findsOneWidget);

      await tester.tap(key('search-close'));
      await tester.pumpAndSettle();
      expect(key('community-picker'), findsOneWidget);
      expect(key('search-field'), findsNothing);
      expect(key('search-dot'), findsOneWidget);
      expect(find.text('1 ilan'), findsOneWidget);

      // Yeniden açınca arama yerinde; temizleyip kapatınca nokta gider.
      await tester.tap(key('search-open'));
      await tester.pumpAndSettle();
      await tester.tap(key('search-clear'));
      await tester.pumpAndSettle();
      await tester.tap(key('search-close'));
      await tester.pumpAndSettle();
      expect(key('search-dot'), findsNothing);
    },
  );

  testWidgets('Arama açıkken geri tuşu aramayı kapatır', (tester) async {
    await openHome(tester);
    await tester.tap(key('search-open'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(key('community-picker'), findsOneWidget);
    expect(key('search-field'), findsNothing);
  });

  for (final width in [360.0, 320.0]) {
    testWidgets('Üst satır dar ekranda taşmaz: $width dp', (tester) async {
      await openHome(tester);
      tester.view.physicalSize = Size(width * 2, 1600);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(key('search-open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(key('search-field'), findsOneWidget);
    });
  }

  testWidgets('Sıralama Filtrele panelinde; seçim korunur', (tester) async {
    await openHome(tester);
    await tester.tap(find.byKey(const Key('filter-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sort-newest')), findsOneWidget);
    await tester.tap(find.byKey(const Key('sort-freeFirst')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-apply')));
    await tester.pumpAndSettle();

    // Rozet: varsayılan dışı sıralama da sayılır.
    expect(
      find.descendant(
        of: find.byKey(const Key('filter-button')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('filter-button')));
    await tester.pumpAndSettle();
    final selected = tester.getSemantics(
      find.byKey(const Key('sort-freeFirst')),
    );
    expect(selected.flagsCollection.isSelected, Tristate.isTrue);
  });

  testWidgets('Yukarı çık: kaydırınca görünür, dokununca başa döner', (
    tester,
  ) async {
    await openHome(tester);
    // Kısa ekran: mock listesi eşiği aşacak kadar kaysın.
    tester.view.physicalSize = const Size(824, 1000);
    await tester.pumpAndSettle();
    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    ScrollPosition position() =>
        tester.state<ScrollableState>(scrollable).position;

    IgnorePointer gate() => tester.widget<IgnorePointer>(
      find
          .ancestor(
            of: find.byKey(const Key('back-to-top')),
            matching: find.byType(IgnorePointer),
          )
          .first,
    );
    expect(gate().ignoring, isTrue);

    await tester.drag(scrollable, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(position().pixels, greaterThan(AppSizes.backToTopThreshold));
    expect(gate().ignoring, isFalse);

    await tester.tap(find.byKey(const Key('back-to-top')));
    await tester.pumpAndSettle();
    expect(position().pixels, 0);
    expect(gate().ignoring, isTrue);
  });
}
