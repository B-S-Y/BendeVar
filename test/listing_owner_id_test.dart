import 'package:bende_var/data/mock/mock_data.dart';
import 'package:bende_var/data/mock/mock_repositories.dart';
import 'package:bende_var/data/models/models.dart';
import 'package:bende_var/features/create_listing/viewmodel/create_listing_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('örnek ilanların hepsinde ownerId dolu, aynı kişi aynı kimlikte', () {
    final byName = <String, String>{};
    for (final l in seedListings()) {
      expect(l.ownerId, isNotEmpty, reason: l.title);
      expect(byName.putIfAbsent(l.ownerName, () => l.ownerId), l.ownerId);
    }
  });

  test('kullanıcının kendi örnek ilanları mockUser.id taşır', () {
    final own = seedListings().where((l) => l.ownerName == mockUser.shortName);
    expect(own, isNotEmpty);
    for (final l in own) {
      expect(l.ownerId, mockUser.id);
    }
  });

  test('copyWith ownerId korur', () {
    final l = seedListings().first;
    expect(l.copyWith(title: 'Yeni').ownerId, l.ownerId);
  });

  test('oluşturulan ilan giriş yapan kullanıcının kimliğini taşır', () {
    final vm = CreateListingViewModel(
      kind: ListingKind.ihtiyac,
      repo: MockListingRepository(),
      ownerName: mockUser.shortName,
      ownerId: mockUser.id,
    );
    vm.setTitle('Uzatma kablosu');
    final l = vm.build(id: 'n1');
    expect(l.ownerId, mockUser.id);
  });
}
