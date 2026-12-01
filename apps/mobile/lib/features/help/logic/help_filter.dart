import '../data/help_model.dart';

/// Die vier offiziellen Hilfestellen-Kategorien aus der YANA-API.
/// Nicht mit der optionalen Einrichtungsart (facility_type) verwechseln.
class HelpCategories {
  static const all = 'Alle';
  static const legal = 'Rechtliche Hilfe';
  static const hotline = 'Hilfetelefon';
  static const shelter = 'Frauenhaus';
  static const mentalHealth = 'Psychische Hilfe';

  static const List<String> filters = [
    all,
    legal,
    hotline,
    shelter,
    mentalHealth,
  ];
}

/// Filtert ausschließlich über category_name, niemals über facility_type.
/// Die Volltextsuche ist unabhängig davon und berücksichtigt sichtbare Felder.
List<HelpFacility> filterHelpFacilities(
  List<HelpFacility> facilities, {
  String category = HelpCategories.all,
  String query = '',
}) {
  final search = query.trim().toLowerCase();
  return facilities.where((facility) {
    if (category != HelpCategories.all &&
        facility.categoryName != category) {
      return false;
    }

    if (search.isEmpty) return true;

    final searchable = <String?>[
      facility.name,
      facility.categoryName,
      facility.type,
      facility.address,
      facility.openingHours,
    ].whereType<String>().join(' ').toLowerCase();

    return searchable.contains(search);
  }).toList();
}
