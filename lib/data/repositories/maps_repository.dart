import 'dart:convert';

import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/data/models/osm_mosque.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/place_model.dart';

class MapsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Nominatim & Overpass mewajibkan User-Agent yang jelas
  static const _osmHeaders = {
    'User-Agent': 'arabic_tour/1.0',
    'Accept': 'application/json',
  };

  // Tempat wisata & restoran untuk marker peta.
  // Masjid tidak diambil dari sini karena tabel `mosques` tidak punya koordinat.
  Future<List<PlaceModel>> getNearbyPlaces() async {
    List<PlaceModel> allPlaces = [];

    try {
      final destData = await _supabase.from('destinations').select();
      for (var item in destData) {
        final destination = PlaceModel.fromDestination(item);
        if (destination != null) {
          allPlaces.add(destination);
        }
      }

      final restData = await _supabase.from('restaurants').select();
      for (var item in restData) {
        allPlaces.add(PlaceModel.fromSupabase(item, 'restaurant'));
      }
    } catch (e) {
      throw Exception('Gagal mengambil data dari database: $e');
    }

    return allPlaces;
  }

  /// Cari masjid di sekitar pusat kota yang diketik user.
  /// Nominatim mengubah nama kota menjadi koordinat, lalu Overpass mencari masjid.
  Future<OsmMosqueSearch> searchMosquesByCity({
    required String city,
    String country = 'Indonesia',
    int radiusMeters = 15000,
  }) async {
    final geoUri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': '$city, $country',
      'format': 'json',
      'limit': '1',
    });
    final geoRes = await http
        .get(geoUri, headers: _osmHeaders)
        .timeout(const Duration(seconds: 15));
    if (geoRes.statusCode != 200) {
      throw Exception('Nominatim mengembalikan status ${geoRes.statusCode}');
    }

    final geo = jsonDecode(geoRes.body) as List<dynamic>;
    if (geo.isEmpty) {
      throw Exception('Kota "$city" tidak ditemukan di OpenStreetMap');
    }
    final center = LatLng(
      double.parse(geo.first['lat'] as String),
      double.parse(geo.first['lon'] as String),
    );

    // city & country dikosongkan: diisi dari reverse geocoding saat masjid dipilih
    final mosques = await _overpassMosques(
      center: center,
      radiusMeters: radiusMeters,
      city: '',
      country: '',
    );
    return OsmMosqueSearch(center: center, mosques: mosques);
  }

  /// Alamat dari koordinat masjid (Nominatim reverse).
  /// Kota memakai kabupaten (county) seperti di fitur jadwal sholat.
  Future<OsmAddress> reverseGeocode(LatLng point) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'lat': '${point.latitude}',
      'lon': '${point.longitude}',
      'format': 'json',
      'addressdetails': '1',
      'zoom': '18',
    });
    final res = await http
        .get(uri, headers: _osmHeaders)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Nominatim mengembalikan status ${res.statusCode}');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final a = (body['address'] as Map<String, dynamic>?) ?? {};

    String pick(List<String> keys) {
      for (final k in keys) {
        final v = a[k];
        if (v is String && v.isNotEmpty) return v;
      }
      return '';
    }

    final street = [
      pick(['road', 'pedestrian', 'footway']),
      pick(['house_number']),
    ].where((s) => s.isNotEmpty).join(' ');

    return OsmAddress(
      address: street.isNotEmpty ? street : pick(['suburb', 'village']),
      city: pick(['county', 'city', 'town', 'municipality', 'village']),
      province: pick(['state', 'region']),
      country: pick(['country']),
    );
  }

  /// Cari masjid terdekat dari posisi GPS user.
  Future<OsmMosqueSearch> searchNearbyMosques({
    required LatLng center,
    int radiusMeters = 3000,
  }) async {
    final mosques = await _overpassMosques(
      center: center,
      radiusMeters: radiusMeters,
      city: '',
      country: '',
    );
    return OsmMosqueSearch(center: center, mosques: mosques);
  }

  Future<List<OsmMosque>> _overpassMosques({
    required LatLng center,
    required int radiusMeters,
    required String city,
    required String country,
  }) async {
    final lat = center.latitude;
    final lon = center.longitude;
    final query = '''
[out:json][timeout:50];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusMeters,$lat,$lon);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusMeters,$lat,$lon);
);
out center 50;
''';

    final res = await http
        .post(
          Uri.parse('https://overpass-api.de/api/interpreter'),
          headers: _osmHeaders,
          body: {'data': query},
        )
        .timeout(const Duration(seconds: 60));
    if (res.statusCode != 200) {
      throw Exception('Overpass mengembalikan status ${res.statusCode}');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final elements =
        (body['elements'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    final result = <OsmMosque>[];
    for (final e in elements) {
      final center = e['center'] as Map<String, dynamic>?;
      final eLat = (e['lat'] ?? center?['lat']) as num?;
      final eLon = (e['lon'] ?? center?['lon']) as num?;
      if (eLat == null || eLon == null) continue;

      final point = LatLng(eLat.toDouble(), eLon.toDouble());
      final tags = (e['tags'] as Map<String, dynamic>?) ?? {};
      final mosque = MosqueModel.fromOsm(
        tags,
        city: city,
        country: country,
        point: point,
        navigationUrl:
            'https://www.openstreetmap.org/?mlat=${point.latitude}'
            '&mlon=${point.longitude}#map=18/${point.latitude}/${point.longitude}',
      );
      result.add(OsmMosque(mosque: mosque, point: point));
    }
    return result;
  }
}
