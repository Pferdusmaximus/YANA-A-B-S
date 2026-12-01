class HelpFacility {
  final int id;
  final String name;

  // Das Feld ist seit der Datenbankmigration optional.
  // Ein leerer String verhindert Fehler in vorhandenen Widgets.
  final String type;

  final int? categoryId;
  final String? categoryName;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? phone;
  final String? email;
  final String? openingHours;
  final String? website;

  const HelpFacility({
    required this.id,
    required this.name,
    required this.type,
    required this.categoryId,
    required this.categoryName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.email,
    required this.openingHours,
    required this.website,
  });

  factory HelpFacility.fromJson(Map<String, dynamic> json) {
    return HelpFacility(
      id: json['facility_id'] as int,
      name: json['name'] as String,
      type: (json['facility_type'] as String?) ?? '',
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      openingHours: json['opening_hours'] as String?,
      website: json['website'] as String?,
    );
  }
}
