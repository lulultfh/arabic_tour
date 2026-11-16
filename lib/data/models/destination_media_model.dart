class DestinationMediaModel {
  final String id;
  final String destinationId;
  final String mediaType;
  final String storagePath;
  final String? altText;
  final int sortOrder;
  final bool isPrimary;

  DestinationMediaModel({
    required this.id,
    required this.destinationId,
    required this.mediaType,
    required this.storagePath,
    this.altText,
    this.sortOrder = 0,
    this.isPrimary = false,
  });

  factory DestinationMediaModel.fromJson(Map<String, dynamic> json) {
    return DestinationMediaModel(
      id: json['id'] as String,
      destinationId: json['destination_id'] as String,
      mediaType: json['media_type'] as String? ?? 'image',
      storagePath: json['storage_path'] as String,
      altText: json['alt_text'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'destination_id': destinationId,
      'media_type': mediaType,
      'storage_path': storagePath,
      'alt_text': altText,
      'sort_order': sortOrder,
      'is_primary': isPrimary,
    };
  }
}