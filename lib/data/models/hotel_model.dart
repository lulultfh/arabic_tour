class HotelModel {
  final String id;

  // Multilingual Name
  final String nameAr;
  final String? nameEn;
  final String? nameId;

  // Multilingual Description
  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;

  // Multilingual Category
  final String? categoryAr;
  final String? categoryEn;
  final String? categoryId;

  final String? address;
  final String city;
  final String? province;
  final String country;
  final double? latitude;
  final double? longitude;

  // Muslim-Friendly Features (FR-5)
  final bool familyRoomAvailable;
  final String? familyRoomDescAr;
  final String? familyRoomDescEn;
  final String? familyRoomDescId;

  final bool halalBreakfast;
  final String? halalBreakfastDescAr;
  final String? halalBreakfastDescEn;
  final String? halalBreakfastDescId;

  final String? prayerFacilities;
  final double? qiblaDirectionDeg;

  // General Info & UI
  final String? priceRange;
  final String? navigationUrl;
  final List<String> imageUrls;
  final double ratingAvg;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final bool isFavorite;

  HotelModel({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    this.categoryAr,
    this.categoryEn,
    this.categoryId,
    this.address,
    required this.city,
    this.province,
    required this.country,
    this.latitude,
    this.longitude,
    required this.familyRoomAvailable,
    this.familyRoomDescAr,
    this.familyRoomDescEn,
    this.familyRoomDescId,
    required this.halalBreakfast,
    this.halalBreakfastDescAr,
    this.halalBreakfastDescEn,
    this.halalBreakfastDescId,
    this.prayerFacilities,
    this.qiblaDirectionDeg,
    this.priceRange,
    this.navigationUrl,
    this.imageUrls = const [],
    required this.ratingAvg,
    required this.reviewCount,
    required this.isFeatured,
    required this.isActive,
    this.isFavorite = false,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id']?.toString() ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'],
      nameId: json['name_id'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      descriptionId: json['description_id'],
      categoryAr: json['category_ar'],
      categoryEn: json['category_en'],
      categoryId: json['category_id'],
      address: json['address'],
      city: json['city'] ?? '',
      province: json['province'],
      country: json['country'] ?? 'Indonesia',
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
      familyRoomAvailable: json['family_room_available'] ?? true,
      familyRoomDescAr: json['family_room_desc_ar'],
      familyRoomDescEn: json['family_room_desc_en'],
      familyRoomDescId: json['family_room_desc_id'],
      halalBreakfast: json['halal_breakfast'] ?? true,
      halalBreakfastDescAr: json['halal_breakfast_desc_ar'],
      halalBreakfastDescEn: json['halal_breakfast_desc_en'],
      halalBreakfastDescId: json['halal_breakfast_desc_id'],
      prayerFacilities: json['prayer_facilities'],
      qiblaDirectionDeg: json['qibla_direction_deg'] != null
          ? (json['qibla_direction_deg'] as num).toDouble()
          : null,
      priceRange: json['price_range'],
      navigationUrl: json['navigation_url'],
      imageUrls: (json['image_urls'] as List?)
              ?.map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      ratingAvg: json['rating_avg'] != null
          ? (json['rating_avg'] as num).toDouble()
          : 0.0,
      reviewCount: json['review_count'] ?? 0,
      isFeatured: json['is_featured'] ?? false,
      isActive: json['is_active'] ?? true,
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  HotelModel copyWith({
    String? id,
    String? nameAr,
    String? nameEn,
    String? nameId,
    String? descriptionAr,
    String? descriptionEn,
    String? descriptionId,
    String? categoryAr,
    String? categoryEn,
    String? categoryId,
    String? address,
    String? city,
    String? province,
    String? country,
    double? latitude,
    double? longitude,
    bool? familyRoomAvailable,
    String? familyRoomDescAr,
    String? familyRoomDescEn,
    String? familyRoomDescId,
    bool? halalBreakfast,
    String? halalBreakfastDescAr,
    String? halalBreakfastDescEn,
    String? halalBreakfastDescId,
    String? prayerFacilities,
    double? qiblaDirectionDeg,
    String? priceRange,
    String? navigationUrl,
    List<String>? imageUrls,
    double? ratingAvg,
    int? reviewCount,
    bool? isFeatured,
    bool? isActive,
    bool? isFavorite,
  }) {
    return HotelModel(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      nameId: nameId ?? this.nameId,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionId: descriptionId ?? this.descriptionId,
      categoryAr: categoryAr ?? this.categoryAr,
      categoryEn: categoryEn ?? this.categoryEn,
      categoryId: categoryId ?? this.categoryId,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      familyRoomAvailable: familyRoomAvailable ?? this.familyRoomAvailable,
      familyRoomDescAr: familyRoomDescAr ?? this.familyRoomDescAr,
      familyRoomDescEn: familyRoomDescEn ?? this.familyRoomDescEn,
      familyRoomDescId: familyRoomDescId ?? this.familyRoomDescId,
      halalBreakfast: halalBreakfast ?? this.halalBreakfast,
      halalBreakfastDescAr: halalBreakfastDescAr ?? this.halalBreakfastDescAr,
      halalBreakfastDescEn: halalBreakfastDescEn ?? this.halalBreakfastDescEn,
      halalBreakfastDescId: halalBreakfastDescId ?? this.halalBreakfastDescId,
      prayerFacilities: prayerFacilities ?? this.prayerFacilities,
      qiblaDirectionDeg: qiblaDirectionDeg ?? this.qiblaDirectionDeg,
      priceRange: priceRange ?? this.priceRange,
      navigationUrl: navigationUrl ?? this.navigationUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      reviewCount: reviewCount ?? this.reviewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'name_id': nameId,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'description_id': descriptionId,
      'category_ar': categoryAr,
      'category_en': categoryEn,
      'category_id': categoryId,
      'address': address,
      'city': city,
      'province': province,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'family_room_available': familyRoomAvailable,
      'family_room_desc_ar': familyRoomDescAr,
      'family_room_desc_en': familyRoomDescEn,
      'family_room_desc_id': familyRoomDescId,
      'halal_breakfast': halalBreakfast,
      'halal_breakfast_desc_ar': halalBreakfastDescAr,
      'halal_breakfast_desc_en': halalBreakfastDescEn,
      'halal_breakfast_desc_id': halalBreakfastDescId,
      'prayer_facilities': prayerFacilities,
      'qibla_direction_deg': qiblaDirectionDeg,
      'price_range': priceRange,
      'navigation_url': navigationUrl,
      'image_urls': imageUrls,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
      'is_favorite': isFavorite,
    };
  }

  String getName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return nameEn ?? nameAr;
      case 'id':
        return nameId ?? nameAr;
      case 'ar':
      default:
        return nameAr;
    }
  }

  String? getDescription(String languageCode) {
    switch (languageCode) {
      case 'en':
        return descriptionEn ?? descriptionAr;
      case 'id':
        return descriptionId ?? descriptionAr;
      case 'ar':
      default:
        return descriptionAr;
    }
  }

  String? getCategory(String languageCode) {
    switch (languageCode) {
      case 'en':
        return categoryEn ?? categoryAr;
      case 'id':
        return categoryId ?? categoryAr;
      case 'ar':
      default:
        return categoryAr;
    }
  }

  String? getHalalBreakfastDesc(String languageCode) {
    switch (languageCode) {
      case 'en':
        return halalBreakfastDescEn ?? halalBreakfastDescAr;
      case 'id':
        return halalBreakfastDescId ?? halalBreakfastDescAr;
      case 'ar':
      default:
        return halalBreakfastDescAr;
    }
  }

  String? getFamilyRoomDesc(String languageCode) {
    switch (languageCode) {
      case 'en':
        return familyRoomDescEn ?? familyRoomDescAr;
      case 'id':
        return familyRoomDescId ?? familyRoomDescAr;
      case 'ar':
      default:
        return familyRoomDescAr;
    }
  }
}