abstract class QiblaEvent {}

// Ambil arah kiblat dari Aladhan berdasarkan koordinat lokasi saat ini
class FetchQibla extends QiblaEvent {
  final double latitude;
  final double longitude;
  final String city;
  final String country;

  FetchQibla({
    required this.latitude,
    required this.longitude,
    this.city = '',
    this.country = '',
  });
}
