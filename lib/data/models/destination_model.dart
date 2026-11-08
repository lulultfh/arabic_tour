class DestinationModel {
  final String id;
  final String nameAr;
  final String? nameEn;
  final String? nameId;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;
  final String destinationType;
  final String? address;
  final String city;
  final String? province;
  final String country;
  final double? latitude;
  final double? longitude;
  final double ticketPrice;
  final String currency;
  final Map<String, dynamic> openingHours;
  final String? navigationUrl;
  final double ratingAvg;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;

  DestinationModel({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    required this.destinationType,
    this.address,
    required this.city,
    this.province,
    required this.country,
    this.latitude,
    this.longitude,
    required this.ticketPrice,
    required this.currency,
    required this.openingHours,
    this.navigationUrl,
    required this.ratingAvg,
    required this.reviewCount,
    required this.isFeatured,
    required this.isActive,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    return DestinationModel(
      id: json['id'] as String,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String?,
      nameId: json['name_id'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      descriptionId: json['description_id'] as String?,
      destinationType: json['destination_type'] as String,
      address: json['address'] as String?,
      city: json['city'] as String,
      province: json['province'] as String?,
      country: json['country'] as String,
      ticketPrice: (json['ticket_price'] as num).toDouble(),
      currency: json['currency'] as String,
      openingHours: Map<String, dynamic>.from(
        json['opening_hours'] as Map,
      ),
      navigationUrl: json['navigation_url'] as String?,
      ratingAvg: (json['rating_avg'] as num).toDouble(),
      reviewCount: json['review_count'] as int,
      isFeatured: json['is_featured'] as bool,
      isActive: json['is_active'] as bool,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'name_id': nameId,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'description_id': descriptionId,
      'destination_type': destinationType,
      'address': address,
      'city': city,
      'province': province,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'ticket_price': ticketPrice,
      'currency': currency,
      'opening_hours': openingHours,
      'navigation_url': navigationUrl,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
    };
  }
}
