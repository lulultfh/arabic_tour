class PlaceModel {
  final String id;
  final String name;
  final String category; 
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

  factory PlaceModel.fromSupabase(
    Map<String, dynamic> map,
    String categoryType,
  ) {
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

  static PlaceModel? fromDestination(Map<String, dynamic> map) {
    final coordinates = _coordinatesFromLocation(map['location']);
    if (coordinates == null) return null;

    return PlaceModel(
      id: map['id'].toString(),
      name: map['name_id'] ?? map['name_en'] ?? map['name_ar'] ?? 'Tanpa Nama',
      category: 'destination',
      latitude: coordinates.$2,
      longitude: coordinates.$1,
      address: map['address'] ?? map['city'],
      image: map['image_url'] ?? map['photo'],
    );
  }

  static (double, double)? _coordinatesFromLocation(dynamic location) {
    if (location is Map<String, dynamic>) {
      final rawCoordinates = location['coordinates'];
      if (rawCoordinates is List && rawCoordinates.length >= 2) {
        final longitude = _asDouble(rawCoordinates[0]);
        final latitude = _asDouble(rawCoordinates[1]);
        if (longitude != null && latitude != null) {
          return (longitude, latitude);
        }
      }
    }

    if (location is String) {
      final match = RegExp(
        r'POINT\s*\(\s*([-+]?\d*\.?\d+)\s+([-+]?\d*\.?\d+)\s*\)',
        caseSensitive: false,
      ).firstMatch(location);
      if (match != null) {
        final longitude = double.tryParse(match.group(1)!);
        final latitude = double.tryParse(match.group(2)!);
        if (longitude != null && latitude != null) {
          return (longitude, latitude);
        }
      }
    }

    return null;
  }

  static double? _asDouble(dynamic value) {
    return value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '');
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
