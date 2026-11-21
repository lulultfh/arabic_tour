abstract class PrayerTodayEvent {}

// Ambil jadwal sholat hari ini dari Aladhan berdasarkan koordinat GPS
class FetchPrayerByGps extends PrayerTodayEvent {
  final double latitude;
  final double longitude;
  final String city;
  final String country;

  FetchPrayerByGps({
    required this.latitude,
    required this.longitude,
    this.city = '',
    this.country = '',
  });
}
