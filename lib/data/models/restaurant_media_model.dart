class RestaurantMediaModel {
  final String id;
  final String restaurantId;
  final String mediaType;
  final String storagePath;
  final String? altText;
  final int sortOrder;
  final bool isPrimary;

  RestaurantMediaModel({
    required this.id,
    required this.restaurantId,
    required this.mediaType,
    required this.storagePath,
    this.altText,
    this.sortOrder = 0,
    this.isPrimary = false,
  });

  factory RestaurantMediaModel.fromJson(Map<String, dynamic> json) {
    return RestaurantMediaModel(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String,
      mediaType: json['media_type'] as String? ?? 'photo',
      storagePath: json['storage_path'] as String,
      altText: json['alt_text'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'restaurant_id': restaurantId,
      'media_type': mediaType,
      'storage_path': storagePath,
      'alt_text': altText,
      'sort_order': sortOrder,
      'is_primary': isPrimary,
    };
  }
}