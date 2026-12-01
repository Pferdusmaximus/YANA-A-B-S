import 'package:flutter_test/flutter_test.dart';

import '../lib/features/help/data/help_model.dart';
import '../lib/features/help/data/help_repository.dart';
import '../lib/features/help/logic/help_controller.dart';
import '../lib/features/help/logic/help_filter.dart';

// Der bisherige Test enthielt ein inzwischen entferntes Datenbankfeld.
// Der Repository-Fake vermeidet echte HTTP-Anfragen.
class FakeHelpRepository extends HelpRepository {
  FakeHelpRepository(this.loader);

  final Future<List<HelpFacility>> Function() loader;

  @override
  Future<List<HelpFacility>> getHelpFacilities() => loader();
}

const exampleFacility = HelpFacility(
  id: 1,
  name: 'YANA Test-Beratungsstelle',
  type: '',
  categoryId: 3,
  categoryName: HelpCategories.mentalHealth,
  address: null,
  latitude: null,
  longitude: null,
  phone: null,
  email: null,
  openingHours: null,
  website: 'https://example.org',
);

void main() {
  test('Das neue Modell liest aktuelle API-Daten mit optionalem Typ', () {
    final facility = HelpFacility.fromJson({
      'facility_id': 9,
      'name': 'YANA Test',
      'facility_type': null,
      'category_id': 4,
      'category_name': 'Frauenhaus',
      'address': null,
      'latitude': null,
      'longitude': null,
      'phone': null,
      'email': null,
      'opening_hours': null,
      'website': 'https://example.org',
    });

    expect(facility.id, 9);
    expect(facility.type, '');
    expect(facility.categoryName, HelpCategories.shelter);
    expect(facility.website, 'https://example.org');
    expect(facility.address, isNull);
  });

  test('Controller lädt Hilfestellen über Repository', () async {
    final controller = HelpController(
      repository: FakeHelpRepository(() async => [exampleFacility]),
    );
    addTearDown(controller.dispose);

    expect(controller.facilities, isEmpty);
    await controller.loadFacilities();

    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, isNull);
    expect(controller.facilities, hasLength(1));
    expect(controller.facilities.single.name, 'YANA Test-Beratungsstelle');
  });

  test('Controller meldet Ladefehler ohne Absturz', () async {
    final controller = HelpController(
      repository: FakeHelpRepository(() async => throw Exception('offline')),
    );
    addTearDown(controller.dispose);

    await controller.loadFacilities();
    expect(controller.isLoading, isFalse);
    expect(controller.errorMessage, isNotNull);
    expect(controller.facilities, isEmpty);
  });

  test('Nur die vier festen Kategorien sind Filteroptionen', () {
    expect(HelpCategories.filters, [
      'Alle',
      'Rechtliche Hilfe',
      'Hilfetelefon',
      'Frauenhaus',
      'Psychische Hilfe',
    ]);
  });

  test('Kategorienfilter nutzt categoryName, nicht facility_type', () {
    final misleading = HelpFacility(
      id: 2,
      name: 'Frauenhaus im Namen',
      type: 'Eriks Folterkammer',
      categoryId: 5,
      categoryName: HelpCategories.legal,
      address: null,
      latitude: null,
      longitude: null,
      phone: null,
      email: null,
      openingHours: null,
      website: null,
    );
    final all = [exampleFacility, misleading];

    expect(filterHelpFacilities(all, category: HelpCategories.shelter), isEmpty);
    expect(filterHelpFacilities(all, category: HelpCategories.legal), [misleading]);
    expect(filterHelpFacilities(all, category: HelpCategories.mentalHealth), [exampleFacility]);
    expect(filterHelpFacilities(all, query: 'eriks'), [misleading]);
  });
}
