import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/create_listing/view/listing_facts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

Listing listing({String description = ''}) => Listing(
  id: 'x',
  kind: ListingKind.ilan,
  title: 'Test eşyası',
  description: description,
  category: ListingCategory.other,
  mode: ListingMode.lend,
  ownerName: 'Mert Y.',
  ownerId: 'u-mert',
  postedAt: DateTime.now(),
  condition: ListingCondition.used,
);

void main() {
  setUpAll(initTestEnv);

  Future<void> pump(WidgetTester tester, Listing l) async {
    useAndroidScreen(tester);
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: Column(
            children: [
              ListingHeader(listing: l, ownerLine: 'Mert Y.'),
              ListingFacts(listing: l),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'önizleme ve sahip sayfası: açıklama başlık bölümünde, bilgi satırlarından önce görünür',
    (tester) async {
      await pump(
        tester,
        listing(description: 'Az kullanıldı, çantası da var.'),
      );
      expect(find.text('Az kullanıldı, çantası da var.'), findsOneWidget);
      expect(find.text('Diğer'), findsOneWidget);
      final desc = tester.getTopLeft(
        find.text('Az kullanıldı, çantası da var.'),
      );
      final row = tester.getTopLeft(find.text('Diğer'));
      expect(desc.dy, lessThan(row.dy));
    },
  );

  testWidgets('açıklama boşsa ek metin çıkmaz', (tester) async {
    await pump(tester, listing());
    expect(find.text('Diğer'), findsOneWidget);
  });
}
