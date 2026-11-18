import 'package:arabic_tour/data/models/mosque.dart';
import 'package:latlong2/latlong.dart';

/// Hasil pencarian OpenStreetMap: draft masjid + titik koordinatnya.
/// Koordinat hanya untuk peta (tidak disimpan ke database).
class OsmMosque {
  final MosqueModel mosque;
  final LatLng point;

  const OsmMosque({required this.mosque, required this.point});
}

/// Alamat hasil reverse geocoding (Nominatim) dari koordinat masjid.
class OsmAddress {
  final String address;
  final String city;
  final String province;
  final String country;

  const OsmAddress({
    required this.address,
    required this.city,
    required this.province,
    required this.country,
  });
}

/// Pusat pencarian + daftar masjid di sekitarnya.
class OsmMosqueSearch {
  final LatLng center;
  final List<OsmMosque> mosques;

  const OsmMosqueSearch({required this.center, required this.mosques});
}
