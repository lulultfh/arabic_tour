class MosqueModel {
  final String? id;
  final String nameAr;
  final String? nameEn;
  final String? nameId;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;
  final String address;
  final String city;
  final String? province;
  final String country;
  final String? location;
  final double? qiblaDirectionDeg;
  final bool womenPrayerArea;
  final bool ablutionFacility;
  final String? navigationUrl;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MosqueModel({
    this.id,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    required this.address,
    required this.city,
    this.province,
    required this.country,
    this.location,
    this.qiblaDirectionDeg,
    required this.womenPrayerArea,
    required this.ablutionFacility,
    this.navigationUrl,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  /// Nama yang ditampilkan di UI: prioritas Indonesia, lalu Inggris, lalu Arab.
  String get displayName {
    if (nameId != null && nameId!.isNotEmpty) return nameId!;
    if (nameEn != null && nameEn!.isNotEmpty) return nameEn!;
    return nameAr;
  }

  factory MosqueModel.fromJson(Map<String, dynamic> json) {
    return MosqueModel(
      id: json['id'],
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'],
      nameId: json['name_id'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      descriptionId: json['description_id'],
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      province: json['province'],
      country: json['country'] ?? '',
      location: json['location'],
      qiblaDirectionDeg: json['qibla_direction_deg'] != null
          ? (json['qibla_direction_deg'] as num).toDouble()
          : null,
      womenPrayerArea: json['women_prayer_area'] ?? false,
      ablutionFacility: json['ablution_facility'] ?? false,
      navigationUrl: json['navigation_url'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  /// Konversi elemen Overpass API (OpenStreetMap) menjadi draft masjid.
  /// Hanya mengisi field yang ada di tabel `mosques`; koordinat dipakai
  /// terpisah (lihat OsmMosque) dan tidak disimpan.
  factory MosqueModel.fromOsm(
    Map<String, dynamic> tags, {
    required String city,
    required String country,
    String? navigationUrl,
  }) {
    final name = (tags['name'] ?? tags['name:id'] ?? tags['name:en'] ?? 'Masjid tanpa nama') as String;
    final street = [
      tags['addr:street'],
      tags['addr:housenumber'],
    ].whereType<String>().join(' ');

    return MosqueModel(
      nameAr: (tags['name:ar'] as String?) ?? name,
      nameEn: tags['name:en'] as String?,
      nameId: (tags['name:id'] as String?) ?? name,
      address: street.isNotEmpty ? street : (tags['addr:full'] as String? ?? ''),
      city: (tags['addr:city'] as String?) ?? city,
      province: tags['addr:state'] as String?,
      country: country,
      navigationUrl: navigationUrl,
      womenPrayerArea: false,
      ablutionFacility: false,
      isActive: true,
    );
  }

  /// Salinan dengan field tertentu diganti. Parameter null = pakai nilai lama.
  MosqueModel copyWith({
    String? address,
    String? city,
    String? province,
    String? country,
    String? navigationUrl,
  }) {
    return MosqueModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      nameId: nameId,
      descriptionAr: descriptionAr,
      descriptionEn: descriptionEn,
      descriptionId: descriptionId,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      country: country ?? this.country,
      location: location,
      qiblaDirectionDeg: qiblaDirectionDeg,
      womenPrayerArea: womenPrayerArea,
      ablutionFacility: ablutionFacility,
      navigationUrl: navigationUrl ?? this.navigationUrl,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_ar': nameAr,
      'name_en': nameEn,
      'name_id': nameId,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'description_id': descriptionId,
      'address': address,
      'city': city,
      'province': province,
      'country': country,
      'location': location,
      'qibla_direction_deg': qiblaDirectionDeg,
      'women_prayer_area': womenPrayerArea,
      'ablution_facility': ablutionFacility,
      'navigation_url': navigationUrl,
      'is_active': isActive,
    };
  }
}
