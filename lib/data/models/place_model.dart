class PlaceModel {
  final String id;
  final String name;
  final String category; // 'destination', 'restaurant', 'mosque', dll
  final double latitude;
  final double longitude;
  final String? address;
  final String? image;

  const PlaceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.address,
    this.image,
  });

  // Konversi dari tabel Supabase Anda
  factory PlaceModel.fromSupabase(Map<String, dynamic> map, String categoryType) {
    return PlaceModel(
      id: map['id'].toString(),
      name: map['name'] ?? 'Tanpa Nama',
      category: categoryType,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] ?? map['location'],
      image: map['image_url'] ?? map['photo'],
    );
  }

  // Konversi dari OpenStreetMap (Overpass API)
  factory PlaceModel.fromOSM(Map<String, dynamic> element) {
    return PlaceModel(
      id: element['id'].toString(),
      name: element['tags']?['name'] ?? 'Fasilitas Sekitar',
      category: element['tags']?['amenity'] ?? 'osm_place',
      latitude: (element['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (element['lon'] as num?)?.toDouble() ?? 0.0,
      address: element['tags']?['addr:street'] ?? 'Area Sekitar',
      image: null,
    );
  }
}