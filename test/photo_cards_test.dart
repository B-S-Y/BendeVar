import 'package:bende_var/core/widgets/listing_card.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

Listing listing({
  List<String> photos = const [],
  ListingKind kind = ListingKind.ilan,
}) => Listing(
  id: 'x',
  kind: kind,
  title: 'Test eşyası',
  category: ListingCategory.book,
  mode: ListingMode.lend,
  ownerName: 'Mert Y.',
  ownerId: 'u-mert',
  postedAt: DateTime.now(),
  condition: kind == ListingKind.ilan ? ListingCondition.used : null,
  photos: photos,
);

void main() {
  setUpAll(initTestEnv);

  Future<void> pump(WidgetTester tester, Listing l) async {
    useAndroidScreen(tester);
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: ListingCard(listing: l, onTap: () {}, onFavorite: () {}),
        ),
      ),
    );
    await tester.pump();
  }

  test('coverPhoto yalnızca ilanda ve gerçek yolla verilir', () {
    expect(listing().coverPhoto, isNull);
    expect(listing(photos: ['']).coverPhoto, isNull);
    expect(listing(photos: ['/a.jpg', '/b.jpg']).coverPhoto, '/a.jpg');
    expect(
      listing(photos: ['/a.jpg'], kind: ListingKind.ihtiyac).coverPhoto,
      isNull,
    );
  });

  testWidgets('Ana Sayfa kartı: fotoğraf varsa Image, yoksa simge', (
    tester,
  ) async {
    await pump(tester, listing(photos: ['/yok/foto.jpg']));
    expect(find.byType(Image), findsOneWidget);
    await pump(tester, listing());
    expect(find.byType(Image), findsNothing);
    await pump(tester, listing(photos: ['']));
    expect(find.byType(Image), findsNothing);
  });
}
