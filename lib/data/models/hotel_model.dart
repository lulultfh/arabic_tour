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
    bool? isFavorite,
  }) {
    return HotelModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      nameId: nameId,
      descriptionAr: descriptionAr,
      descriptionEn: descriptionEn,
      descriptionId: descriptionId,
      categoryAr: categoryAr,
      categoryEn: categoryEn,
      categoryId: categoryId,
      address: address,
      city: city,
      province: province,
      country: country,
      familyRoomAvailable: familyRoomAvailable,
      familyRoomDescAr: familyRoomDescAr,
      familyRoomDescEn: familyRoomDescEn,
      familyRoomDescId: familyRoomDescId,
      halalBreakfast: halalBreakfast,
      halalBreakfastDescAr: halalBreakfastDescAr,
      halalBreakfastDescEn: halalBreakfastDescEn,
      halalBreakfastDescId: halalBreakfastDescId,
      prayerFacilities: prayerFacilities,
      qiblaDirectionDeg: qiblaDirectionDeg,
      priceRange: priceRange,
      navigationUrl: navigationUrl,
      imageUrls: imageUrls,
      ratingAvg: ratingAvg,
      reviewCount: reviewCount,
      isFeatured: isFeatured,
      isActive: isActive,
      isFavorite: isFavorite ?? this.isFavorite,
    );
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