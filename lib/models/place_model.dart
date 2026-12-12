/// A study place from the Places API (or a saved favourite).
class PlaceModel {
  const PlaceModel({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.category = '',
    this.distanceMeters,
    this.openingHours,
    this.website,
    this.phone,
    this.photoUrl,
    this.description,
    this.isFeatured = false,
    this.createdAt,
  });

  final DateTime? createdAt;

  /// Prefix for places that admins added (vs Geoapify ids).
  static const String adminPrefix = 'admin:';

  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String category;
  final double? distanceMeters;
  final String? openingHours;
  final String? website;
  final String? phone;
  final String? photoUrl;
  final String? description;

  /// true = added by an admin (our own listed place).
  final bool isFeatured;

  /// uuid of the row in `places` (only for admin places).
  String get adminId => id.replaceFirst(adminPrefix, '');

  PlaceModel withDistance(double d) => PlaceModel(
    id: id,
    name: name,
    address: address,
    lat: lat,
    lng: lng,
    category: category,
    distanceMeters: d,
    openingHours: openingHours,
    website: website,
    phone: phone,
    photoUrl: photoUrl,
    description: description,
    isFeatured: isFeatured,
  );

  /// Row of the `places` table (admin-added).
  factory PlaceModel.fromAdminRow(Map<String, dynamic> j) => PlaceModel(
    id: '$adminPrefix${j['id']}',
    name: (j['name'] as String?) ?? '',
    address: (j['address'] as String?) ?? '',
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    category: (j['category'] as String?) ?? '',
    description: j['description'] as String?,
    photoUrl: j['photo_url'] as String?,
    isFeatured: true,
    createdAt: j['created_at'] == null
        ? null
        : DateTime.parse(j['created_at'] as String).toLocal(),
  );

  /// Parses one GeoJSON feature from Geoapify /v2/places.
  static PlaceModel? fromGeoapify(Map<String, dynamic> feature) {
    final p = (feature['properties'] as Map?)?.cast<String, dynamic>();
    if (p == null || p['lat'] == null || p['lon'] == null) return null;
    final name = (p['name'] as String?) ?? (p['address_line1'] as String?);
    if (name == null || name.trim().isEmpty) return null;
    final cats = (p['categories'] as List?)?.cast<String>() ?? const [];
    final contact = (p['contact'] as Map?)?.cast<String, dynamic>();
    return PlaceModel(
      id: p['place_id'].toString(),
      name: name,
      address:
          (p['formatted'] as String?) ?? (p['address_line2'] as String?) ?? '',
      lat: (p['lat'] as num).toDouble(),
      lng: (p['lon'] as num).toDouble(),
      category: _label(cats),
      openingHours: p['opening_hours'] as String?,
      website: p['website'] as String?,
      phone: contact?['phone'] as String?,
    );
  }

  static String _label(List<String> cats) {
    if (cats.any((c) => c.startsWith('education.library'))) return 'Library';
    if (cats.any((c) => c.startsWith('catering.cafe'))) return 'Café';
    if (cats.any((c) => c.startsWith('education'))) return 'Study centre';
    return cats.isEmpty ? '' : cats.first.split('.').last;
  }

  /// For cache + favourites table.
  Map<String, dynamic> toJson() => {
    'place_id': id,
    'name': name,
    'address': address,
    'lat': lat,
    'lng': lng,
    'category': category,
    'opening_hours': openingHours,
    'website': website,
    'phone': phone,
    'photo_url': photoUrl,
    'description': description,
    'is_featured': isFeatured,
  };

  factory PlaceModel.fromJson(Map<String, dynamic> j) => PlaceModel(
    id: j['place_id'].toString(),
    name: (j['name'] as String?) ?? '',
    address: (j['address'] as String?) ?? '',
    lat: (j['lat'] as num).toDouble(),
    lng: (j['lng'] as num).toDouble(),
    category: (j['category'] as String?) ?? '',
    openingHours: j['opening_hours'] as String?,
    website: j['website'] as String?,
    phone: j['phone'] as String?,
    photoUrl: j['photo_url'] as String?,
    description: j['description'] as String?,
    isFeatured:
        (j['is_featured'] as bool?) ??
        j['place_id'].toString().startsWith(adminPrefix),
  );
}
