// import 'package:arabic_tour/core/services/supabase_services.dart';
// import 'package:arabic_tour/data/models/destination_media_model.dart';

// class DestinationModel {
//   final String id;
//   final String nameAr;
//   final String? nameEn;
//   final String? nameId;
//   final String? descriptionAr;
//   final String? descriptionEn;
//   final String? descriptionId;
//   final String destinationType;
//   final String? address;
//   final String city;
//   final String? province;
//   final String country;
//   final double? latitude;
//   final double? longitude;
//   final double ticketPrice;
//   final String currency;
//   final Map<String, dynamic> openingHours;
//   final String? navigationUrl;
//   final double ratingAvg;
//   final int reviewCount;
//   final bool isFeatured;
//   final bool isActive;
//   final List<DestinationMediaModel> media;

//   DestinationModel({
//     required this.id,
//     required this.nameAr,
//     this.nameEn,
//     this.nameId,
//     this.descriptionAr,
//     this.descriptionEn,
//     this.descriptionId,
//     required this.destinationType,
//     this.address,
//     required this.city,
//     this.province,
//     required this.country,
//     this.latitude,
//     this.longitude,
//     required this.ticketPrice,
//     required this.currency,
//     required this.openingHours,
//     this.navigationUrl,
//     required this.ratingAvg,
//     required this.reviewCount,
//     required this.isFeatured,
//     required this.isActive,
//     this.media = const [],
//   });

//   String? get primaryImageUrl {
//     if (media.isEmpty) return null;
//     final primary = media.where((m) => m.isPrimary).firstOrNull ?? media.first;
//     return SupabaseServices.client.storage
//         .from('destination-image')
//         .getPublicUrl(primary.storagePath);
//   }

//   List<String> get galleryImageUrls {
//     return media
//         .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
//         .map(
//           (m) => SupabaseServices.client.storage
//               .from('destination-image')
//               .getPublicUrl(m.storagePath),
//         )
//         .toList();
//   }

//   factory DestinationModel.fromJson(Map<String, dynamic> json) {
//     final rawMedia = json['destination_media'] as List<dynamic>? ?? [];
//     final parsedMedia =
//         rawMedia
//             .map(
//               (e) => DestinationMediaModel.fromJson(e as Map<String, dynamic>),
//             )
//             .toList()
//           ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

//     return DestinationModel(
//       id: json['id'] as String,
//       nameAr: json['name_ar'] as String? ?? '',
//       nameEn: json['name_en'] as String?,
//       nameId: json['name_id'] as String?,
//       descriptionAr: json['description_ar'] as String?,
//       descriptionEn: json['description_en'] as String?,
//       descriptionId: json['description_id'] as String?,
//       destinationType: json['destination_type'] as String? ?? 'attraction',
//       address: json['address'] as String?,
//       city: json['city'] as String? ?? '',
//       province: json['province'] as String?,
//       country: json['country'] as String? ?? 'Indonesia',
//       ticketPrice: (json['ticket_price'] as num?)?.toDouble() ?? 0.0,
//       currency: (json['currency'] as String? ?? 'IDR').trim(),
//       openingHours: json['opening_hours'] != null
//           ? Map<String, dynamic>.from(json['opening_hours'] as Map)
//           : {},
//       navigationUrl: json['navigation_url'] as String?,
//       ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
//       reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
//       isFeatured: json['is_featured'] as bool? ?? false,
//       isActive: json['is_active'] as bool? ?? true,
//       media: parsedMedia,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       if (id.isNotEmpty) 'id': id,
//       'name_ar': nameAr.isNotEmpty ? nameAr : (nameId ?? ''),
//       'name_en': nameEn,
//       'name_id': nameId,
//       'description_ar': descriptionAr,
//       'description_en': descriptionEn,
//       'description_id': descriptionId,
//       'destination_type': destinationType,
//       'address': address,
//       'city': city,
//       'province': province,
//       'country': country,
//       if (latitude != null && longitude != null)
//         'location': 'POINT($longitude $latitude)',
//       'ticket_price': ticketPrice,
//       'currency': currency.isEmpty ? 'IDR' : currency,
//       'opening_hours': openingHours,
//       'navigation_url': navigationUrl,
//       'rating_avg': ratingAvg,
//       'review_count': reviewCount,
//       'is_featured': isFeatured,
//       'is_active': isActive,
//     };
//   }
// }
import 'dart:typed_data';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_media_model.dart';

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
  final List<DestinationMediaModel> media;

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
    this.media = const [],
  });

  String? get primaryImageUrl {
    if (media.isEmpty) return null;
    final primary = media.where((m) => m.isPrimary).firstOrNull ?? media.first;
    return SupabaseServices.client.storage
        .from('destination-image')
        .getPublicUrl(primary.storagePath);
  }

  List<String> get galleryImageUrls {
    return media
        .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
        .map(
          (m) => SupabaseServices.client.storage
              .from('destination-image')
              .getPublicUrl(m.storagePath),
        )
        .toList();
  }

  static (double?, double?) _parseCoordinates(Map<String, dynamic> json) {
    final loc = json['location'];

    if (loc is Map<String, dynamic> && loc['coordinates'] is List) {
      final coords = loc['coordinates'] as List;
      if (coords.length >= 2) {
        return (
          (coords[1] as num?)?.toDouble(),
          (coords[0] as num?)?.toDouble(),
        );
      }
    } else if (loc is String) {
      if (loc.startsWith('POINT(')) {
        final inner = loc.replaceAll('POINT(', '').replaceAll(')', '').trim();
        final parts = inner.split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          return (double.tryParse(parts[1]), double.tryParse(parts[0]));
        }
      } else if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(loc) && loc.length >= 42) {
        return _parseEwkbHex(loc);
      }
    }

    final lat = (json['latitude'] as num?)?.toDouble();
    final lng = (json['longitude'] as num?)?.toDouble();
    return (lat, lng);
  }

  static (double?, double?) _parseEwkbHex(String hex) {
    try {
      final bytes = Uint8List(hex.length ~/ 2);
      for (int i = 0; i < bytes.length; i++) {
        bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
      }
      final byteData = ByteData.sublistView(bytes);
      final endian = bytes[0] == 1 ? Endian.little : Endian.big;
      final geomType = byteData.getUint32(1, endian);
      final hasSrid = (geomType & 0x20000000) != 0;
      final offset = hasSrid ? 9 : 5;
      if (bytes.length < offset + 16) return (null, null);

      final lng = byteData.getFloat64(offset, endian);
      final lat = byteData.getFloat64(offset + 8, endian);
      return (lat, lng);
    } catch (_) {
      return (null, null);
    }
  }

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['destination_media'] as List<dynamic>? ?? [];
    final parsedMedia =
        rawMedia
            .map(
              (e) => DestinationMediaModel.fromJson(e as Map<String, dynamic>),
            )
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final (lat, lng) = _parseCoordinates(json);

    return DestinationModel(
      id: json['id'] as String,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String?,
      nameId: json['name_id'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      descriptionId: json['description_id'] as String?,
      destinationType: json['destination_type'] as String? ?? 'attraction',
      address: json['address'] as String?,
      city: json['city'] as String? ?? '',
      province: json['province'] as String?,
      country: json['country'] as String? ?? 'Indonesia',
      latitude: lat,
      longitude: lng,
      ticketPrice: (json['ticket_price'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] as String? ?? 'IDR').trim(),
      openingHours: json['opening_hours'] != null
          ? Map<String, dynamic>.from(json['opening_hours'] as Map)
          : {},
      navigationUrl: json['navigation_url'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      isFeatured: json['is_featured'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      media: parsedMedia,
    );
  }

  Map<String, dynamic> toJson() {
    final hasCoords = latitude != null && longitude != null;
    final osmUrl = hasCoords
        ? 'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=17/$latitude/$longitude'
        : navigationUrl;

    return {
      if (id.isNotEmpty) 'id': id,
      'name_ar': nameAr.isNotEmpty ? nameAr : (nameId ?? ''),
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
      if (hasCoords) 'location': 'POINT($longitude $latitude)',
      'ticket_price': ticketPrice,
      'currency': currency.isEmpty ? 'IDR' : currency,
      'opening_hours': openingHours,
      'navigation_url': osmUrl,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
    };
  }
}