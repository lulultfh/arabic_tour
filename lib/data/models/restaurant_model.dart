import 'dart:typed_data';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/restaurant_media_model.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';

class RestaurantModel {
  final String id;
  final String nameAr;
  final String? nameEn;
  final String? nameId;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? descriptionId;
  final String? address;
  final String city;
  final String? province;
  final String country;
  final double? latitude;
  final double? longitude;
  final String halalStatus;
  final String? halalCertificate;
  final String? priceRange;
  final Map<String, dynamic> openingHours;
  final String? navigationUrl;
  final double ratingAvg;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final List<RestaurantMediaModel> media;
  final List<RestaurantMenuItemModel> menuItems;

  RestaurantModel({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.nameId,
    this.descriptionAr,
    this.descriptionEn,
    this.descriptionId,
    this.address,
    required this.city,
    this.province,
    this.country = 'Indonesia',
    this.latitude,
    this.longitude,
    this.halalStatus = 'unknown',
    this.halalCertificate,
    this.priceRange,
    this.openingHours = const {},
    this.navigationUrl,
    this.ratingAvg = 0.0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    this.media = const [],
    this.menuItems = const [],
  });

  String? get primaryImageUrl {
    if (media.isNotEmpty) {
      final primary =
          media.where((m) => m.isPrimary).firstOrNull ?? media.first;
      return _resolveStorageUrl(primary.storagePath);
    }
    final menuWithPhoto = menuItems
        .where((m) => (m.resolvedImageUrl ?? '').isNotEmpty)
        .firstOrNull;
    return menuWithPhoto?.resolvedImageUrl;
  }

  List<String> get galleryImageUrls {
    return media
        .where((m) => m.mediaType == 'photo' || m.mediaType == 'image')
        .map((m) => _resolveStorageUrl(m.storagePath))
        .toList();
  }

  static String _resolveStorageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return SupabaseServices.client.storage
        .from('restaurant-image')
        .getPublicUrl(path);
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
    return descriptionAr ?? '-';
  }

  static const Set<String> validHalalStatuses = {
    'certified',
    'self_claimed',
    'unknown',
  };

  static String normalizeHalalStatus(String? raw) {
    final val = (raw ?? '').trim().toLowerCase();
    if (validHalalStatuses.contains(val)) return val;
    if (val == 'halal' || val == 'certified_halal') return 'certified';
    if (val == 'muslim_friendly' || val == 'no_pork_no_alcohol') {
      return 'self_claimed';
    }
    return 'unknown';
  }

  String get halalLabel {
    switch (halalStatus.toLowerCase()) {
      case 'certified':
        return 'Tersertifikasi Halal';
      case 'self_claimed':
        return 'Klaim Halal';
      default:
        return '';
    }
  }

  bool get isCertifiedHalal {
    return halalStatus.toLowerCase() == 'certified';
  }

  static const Set<String> validPriceRanges = {
    r'$',
    r'$$',
    r'$$$',
    r'$$$$',
  };

  static String? normalizePriceRange(String? raw) {
    final val = raw?.trim();
    if (val == null || val.isEmpty) return null;
    if (validPriceRanges.contains(val)) return val;
    return null;
  }

  String get formattedPriceRange {
    switch (priceRange?.trim()) {
      case r'$':
        return 'Terjangkau (< Rp 25rb)';
      case r'$$':
        return 'Menengah (Rp 25rb–75rb)';
      case r'$$$':
        return 'Atas (Rp 75rb–150rb)';
      case r'$$$$':
        return 'Mewah (> Rp 150rb)';
      default:
        return 'Harga bervariasi';
    }
  }

  bool get isOpenNow {
    if (openingHours.isEmpty) return true;
    if (openingHours['is_24_hours'] == true) return true;

    const dayKeys = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    const shortKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

    final now = DateTime.now();
    final idx = now.weekday - 1;
    final dayData = openingHours[dayKeys[idx]] ?? openingHours[shortKeys[idx]];

    if (dayData == null) return true;
    if (dayData is Map) {
      if (dayData['closed'] == true || dayData['is_closed'] == true) {
        return false;
      }
      final openStr = dayData['open']?.toString();
      final closeStr = dayData['close']?.toString();
      if (openStr != null && closeStr != null) {
        return _isWithinRange(now, openStr, closeStr);
      }
    } else if (dayData is String) {
      if (dayData.toLowerCase() == 'closed' ||
          dayData.toLowerCase() == 'tutup') {
        return false;
      }
      final parts = dayData.split('-');
      if (parts.length == 2) {
        return _isWithinRange(now, parts[0].trim(), parts[1].trim());
      }
    }
    return true;
  }

  String get todayHoursText {
    if (openingHours.isEmpty) return isOpenNow ? 'Buka' : 'Tutup';
    if (openingHours['is_24_hours'] == true) return 'Buka 24 Jam';

    const dayKeys = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    const shortKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

    final now = DateTime.now();
    final idx = now.weekday - 1;
    final dayData = openingHours[dayKeys[idx]] ?? openingHours[shortKeys[idx]];

    if (dayData is Map && dayData['open'] != null && dayData['close'] != null) {
      final status = isOpenNow ? 'Buka' : 'Tutup';
      return '$status • ${dayData['open']} - ${dayData['close']}';
    }
    if (dayData is String && dayData.contains('-')) {
      final status = isOpenNow ? 'Buka' : 'Tutup';
      return '$status • $dayData';
    }
    return isOpenNow ? 'Buka' : 'Tutup';
  }

  static bool _isWithinRange(DateTime now, String openStr, String closeStr) {
    final openMin = _parseMinutes(openStr);
    final closeMin = _parseMinutes(closeStr);
    if (openMin == null || closeMin == null) return true;
    final nowMin = now.hour * 60 + now.minute;
    if (closeMin < openMin) {
      return nowMin >= openMin || nowMin <= closeMin;
    }
    return nowMin >= openMin && nowMin <= closeMin;
  }

  static int? _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return null;
    return h * 60 + m;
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

  RestaurantModel copyWith({
    List<RestaurantMediaModel>? media,
    List<RestaurantMenuItemModel>? menuItems,
  }) {
    return RestaurantModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      nameId: nameId,
      descriptionAr: descriptionAr,
      descriptionEn: descriptionEn,
      descriptionId: descriptionId,
      address: address,
      city: city,
      province: province,
      country: country,
      latitude: latitude,
      longitude: longitude,
      halalStatus: halalStatus,
      halalCertificate: halalCertificate,
      priceRange: priceRange,
      openingHours: openingHours,
      navigationUrl: navigationUrl,
      ratingAvg: ratingAvg,
      reviewCount: reviewCount,
      isFeatured: isFeatured,
      isActive: isActive,
      media: media ?? this.media,
      menuItems: menuItems ?? this.menuItems,
    );
  }

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['restaurant_media'] as List<dynamic>? ?? [];
    final parsedMedia = rawMedia
        .map((e) => RestaurantMediaModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final rawMenu = json['restaurant_menu_items'] as List<dynamic>? ?? [];
    final parsedMenu = rawMenu
        .map((e) => RestaurantMenuItemModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) {
        if (a.isAvailable == b.isAvailable) return 0;
        return a.isAvailable ? -1 : 1;
      });

    final (lat, lng) = _parseCoordinates(json);

    return RestaurantModel(
      id: json['id'] as String,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String?,
      nameId: json['name_id'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      descriptionId: json['description_id'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String? ?? '',
      province: json['province'] as String?,
      country: json['country'] as String? ?? 'Indonesia',
      latitude: lat,
      longitude: lng,
      halalStatus: json['halal_status']?.toString() ?? 'unknown',
      halalCertificate: json['halal_certificate'] as String?,
      priceRange: json['price_range'] as String?,
      openingHours: json['opening_hours'] != null
          ? Map<String, dynamic>.from(json['opening_hours'] as Map)
          : {},
      navigationUrl: json['navigation_url'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      isFeatured: json['is_featured'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      media: parsedMedia,
      menuItems: parsedMenu,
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
      'address': address,
      'city': city,
      'province': province,
      'country': country,
      if (hasCoords) 'location': 'POINT($longitude $latitude)',
      'halal_status': normalizeHalalStatus(halalStatus),
      'halal_certificate': halalCertificate,
      'price_range': normalizePriceRange(priceRange),
      'opening_hours': openingHours,
      'navigation_url': osmUrl,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
    };
  }
}