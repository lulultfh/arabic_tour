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