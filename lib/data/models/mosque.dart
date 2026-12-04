import 'dart:typed_data';
import 'package:latlong2/latlong.dart';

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
  /// Titik lokasi masjid (kolom `location` berbentuk POINT). Null jika belum ada.
  final LatLng? point;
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
    this.point,
    this.qiblaDirectionDeg,
    required this.womenPrayerArea,
    required this.ablutionFacility,
    this.navigationUrl,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  /// Nama yang ditampilkan di UI: prioritas Indonesia, lalu Inggris, lalu Arab.
  String get displayName {
    if (nameId != null && nameId!.isNotEmpty) return nameId!;
    if (nameEn != null && nameEn!.isNotEmpty) return nameEn!;
    return nameAr;
  }

  /// Nama sesuai bahasa aplikasi aktif ('ar', 'en', 'id'), dengan fallback
  /// ke bahasa lain jika nama di bahasa tersebut kosong.
  String localizedName(String langCode) {
    if (langCode == 'ar' && nameAr.trim().isNotEmpty) return nameAr;
    if (langCode == 'en' && (nameEn ?? '').trim().isNotEmpty) return nameEn!;
    if ((nameId ?? '').trim().isNotEmpty) return nameId!;
    if ((nameEn ?? '').trim().isNotEmpty) return nameEn!;
    return nameAr.trim().isNotEmpty ? nameAr : '-';
  }

  /// Deskripsi sesuai bahasa aplikasi aktif, null jika tidak ada sama sekali.
  String? localizedDescription(String langCode) {
    String? pick(String? s) =>
        (s == null || s.trim().isEmpty) ? null : s;
    if (langCode == 'ar') return pick(descriptionAr) ?? pick(descriptionEn) ?? pick(descriptionId);
    if (langCode == 'en') return pick(descriptionEn) ?? pick(descriptionId) ?? pick(descriptionAr);
    return pick(descriptionId) ?? pick(descriptionEn) ?? pick(descriptionAr);
  }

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
      point: _parsePoint(json['location']),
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

  /// Membaca kolom geografi dari DB: teks `POINT(lng lat)`, EWKB hex (format
  /// default PostGIS), atau GeoJSON. Null jika tidak valid.
  static LatLng? _parsePoint(dynamic loc) {
    if (loc is Map && loc['coordinates'] is List) {
      final c = loc['coordinates'] as List;
      if (c.length < 2) return null;
      return LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble());
    }
    if (loc is! String || loc.isEmpty) return null;

    if (loc.startsWith('POINT(')) {
      final end = loc.lastIndexOf(')');
      if (end <= 6) return null;
      final parts = loc.substring(6, end).trim().split(RegExp(r'\s+'));
      if (parts.length < 2) return null;
      final lng = double.tryParse(parts[0]);
      final lat = double.tryParse(parts[1]);
      if (lat == null || lng == null) return null;
      return LatLng(lat, lng);
    }

    if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(loc) && loc.length >= 42) {
      try {
        final bytes = Uint8List(loc.length ~/ 2);
        for (var i = 0; i < bytes.length; i++) {
          bytes[i] = int.parse(loc.substring(i * 2, i * 2 + 2), radix: 16);
        }
        final data = ByteData.sublistView(bytes);
        final endian = bytes[0] == 1 ? Endian.little : Endian.big;
        final type = data.getUint32(1, endian);
        var offset = 5;
        if (type & 0x20000000 != 0) offset += 4; // flag SRID
        final x = data.getFloat64(offset, endian);
        final y = data.getFloat64(offset + 8, endian);
        return LatLng(y, x);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Konversi elemen Overpass API (OpenStreetMap) menjadi draft masjid.
  /// [point] adalah koordinat hasil OSM (OsmMosque.point) dan ikut disimpan.
  factory MosqueModel.fromOsm(
    Map<String, dynamic> tags, {
    required String city,
    required String country,
    String? navigationUrl,
    LatLng? point,
  }) {
    final name = (tags['name'] ?? tags['name:id'] ?? tags['name:en'] ?? 'Masjid tanpa nama') as String;
    final street = [
      tags['addr:street'],
      tags['addr:housenumber'],
    ].whereType<String>().join(' ');

    return MosqueModel(
      nameAr: (tags['name:ar'] as String?) ?? name,
      nameEn: tags['name:en'] as String?,
      nameId: (tags['name:id'] as String?) ?? name,
      address: street.isNotEmpty ? street : (tags['addr:full'] as String? ?? ''),
      city: (tags['addr:city'] as String?) ?? city,
      province: tags['addr:state'] as String?,
      country: country,
      point: point,
      navigationUrl: navigationUrl,
      womenPrayerArea: false,
      ablutionFacility: false,
      isActive: true,
    );
  }

  /// Salinan dengan field tertentu diganti. Parameter null = pakai nilai lama.
  MosqueModel copyWith({
    String? address,
    String? city,
    String? province,
    String? country,
    String? navigationUrl,
    LatLng? point,
  }) {
    return MosqueModel(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      nameId: nameId,
      descriptionAr: descriptionAr,
      descriptionEn: descriptionEn,
      descriptionId: descriptionId,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      country: country ?? this.country,
      point: point ?? this.point,
      qiblaDirectionDeg: qiblaDirectionDeg,
      womenPrayerArea: womenPrayerArea,
      ablutionFacility: ablutionFacility,
      navigationUrl: navigationUrl ?? this.navigationUrl,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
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
      // Seperti destinasi: hanya dikirim jika ada koordinat
      if (point != null)
        'location': 'POINT(${point!.longitude} ${point!.latitude})',
      'qibla_direction_deg': qiblaDirectionDeg,
      'women_prayer_area': womenPrayerArea,
      'ablution_facility': ablutionFacility,
      'navigation_url': navigationUrl,
      'is_active': isActive,
    };
  }
}
