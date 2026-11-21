import 'package:arabic_tour/core/services/supabase_services.dart';

class RestaurantMenuItemModel {
  final String id;
  final String restaurantId;
  final String nameAr;
  final String? nameEn;
  final String? nameId;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;
  final double price;
  final String currency;
  final String categoryMenu;
  final String? imageUrl;
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RestaurantMenuItemModel({
    required this.id,
    required this.restaurantId,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    required this.price,
    this.currency = 'IDR',
    this.categoryMenu = 'makanan',
    this.imageUrl,
    this.isAvailable = true,
    this.createdAt,
    this.updatedAt,
  });

  static const Set<String> validCategories = {
    'makanan',
    'minuman',
    'snack',
  };

  static String normalizeCategory(String? raw) {
    final val = (raw ?? '').trim().toLowerCase();
    if (validCategories.contains(val)) return val;
    return 'makanan';
  }

  String categoryLabel(String langCode) {
    switch (normalizeCategory(categoryMenu)) {
      case 'minuman':
        if (langCode == 'ar') return 'مشروبات';
        if (langCode == 'en') return 'Beverage';
        return 'Minuman';
      case 'snack':
        if (langCode == 'ar') return 'وجبات خفيفة';
        if (langCode == 'en') return 'Snack';
        return 'Snack';
      case 'makanan':
      default:
        if (langCode == 'ar') return 'طعام';
        if (langCode == 'en') return 'Food';
        return 'Makanan';
    }
  }

  bool get hasLocalImage {
    final raw = imageUrl?.trim();
    if (raw == null || raw.isEmpty) return false;
    return !raw.startsWith('http://') &&
        !raw.startsWith('https://') &&
        (raw.startsWith('/') || raw.contains(':\\'));
  }

  String? get resolvedImageUrl {
    final raw = imageUrl?.trim();
    if (raw == null || raw.isEmpty || hasLocalImage) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return SupabaseServices.client.storage
        .from('restaurant-image')
        .getPublicUrl(raw);
  }

  String localizedName(String langCode) {
    if (langCode == 'ar' && nameAr.trim().isNotEmpty) return nameAr;
    if (langCode == 'en' && (nameEn ?? '').trim().isNotEmpty) return nameEn!;
    if ((nameId ?? '').trim().isNotEmpty) return nameId!;
    if ((nameEn ?? '').trim().isNotEmpty) return nameEn!;
    return nameAr.trim().isNotEmpty ? nameAr : '-';
  }

  String localizedDescription(String langCode) {
    if (langCode == 'ar' && (descriptionAr ?? '').trim().isNotEmpty) {
      return descriptionAr!;
    }
    if (langCode == 'en' && (descriptionEn ?? '').trim().isNotEmpty) {
      return descriptionEn!;
    }
    if ((descriptionId ?? '').trim().isNotEmpty) return descriptionId!;
    if ((descriptionEn ?? '').trim().isNotEmpty) return descriptionEn!;
    return descriptionAr ?? '';
  }

  String get formattedPrice {
    if (price <= 0) return 'Gratis';
    final amount = price.round().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => '.',
        );
    final symbol = currency.trim() == 'IDR' ? 'Rp ' : '${currency.trim()} ';
    return '$symbol$amount';
  }

  RestaurantMenuItemModel copyWith({
    String? id,
    String? restaurantId,
    String? nameAr,
    String? nameEn,
    String? nameId,
    String? descriptionAr,
    String? descriptionEn,
    String? descriptionId,
    double? price,
    String? currency,
    String? categoryMenu,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return RestaurantMenuItemModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      nameId: nameId ?? this.nameId,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionId: descriptionId ?? this.descriptionId,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      categoryMenu: categoryMenu ?? this.categoryMenu,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory RestaurantMenuItemModel.fromJson(Map<String, dynamic> json) {
    return RestaurantMenuItemModel(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String?,
      nameId: json['name_id'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      descriptionId: json['description_id'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] as String? ?? 'IDR').trim(),
      categoryMenu: normalizeCategory(json['category_menu']?.toString()),
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'restaurant_id': restaurantId,
      'name_ar': nameAr.isNotEmpty ? nameAr : (nameId ?? ''),
      'name_en': nameEn,
      'name_id': nameId,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'description_id': descriptionId,
      'price': price,
      'currency': currency.trim().isEmpty ? 'IDR' : currency.trim(),
      'category_menu': normalizeCategory(categoryMenu),
      'image_url': imageUrl,
      'is_available': isAvailable,
    };
  }
}