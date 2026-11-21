class HotelMenuItemModel {
  final String id;
  final String hotelId;

  final String nameAr;
  final String? nameEn;
  final String? nameId;

  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;

  final double price;
  final String currency;
  final String? imageUrl;
  final bool isAvailable;

  HotelMenuItemModel({
    required this.id,
    required this.hotelId,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    required this.price,
    this.currency = 'IDR',
    this.imageUrl,
    this.isAvailable = true,
  });

  factory HotelMenuItemModel.fromJson(Map<String, dynamic> json) {
    final rawCurrency = json['currency']?.toString().trim();

    return HotelMenuItemModel(
      id: json['id']?.toString() ?? '',
      hotelId: json['hotel_id']?.toString() ?? '',
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'],
      nameId: json['name_id'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      descriptionId: json['description_id'],
      price: json['price'] != null ? (json['price'] as num).toDouble() : 0.0,
      currency: (rawCurrency == null || rawCurrency.isEmpty) ? 'IDR' : rawCurrency,
      imageUrl: json['image_url'],
      isAvailable: json['is_available'] ?? true,
    );
  }

  HotelMenuItemModel copyWith({
    String? id,
    String? hotelId,
    String? nameAr,
    String? nameEn,
    String? nameId,
    String? descriptionAr,
    String? descriptionEn,
    String? descriptionId,
    double? price,
    String? currency,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return HotelMenuItemModel(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      nameId: nameId ?? this.nameId,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionId: descriptionId ?? this.descriptionId,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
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
}