// Arah kiblat dari Aladhan: sudut (derajat) searah jarum jam dari utara sejati
class QiblaModel {
  final double latitude;
  final double longitude;
  final double direction;
  final String city;
  final String country;

  const QiblaModel({
    required this.latitude,
    required this.longitude,
    required this.direction,
    this.city = '',
    this.country = '',
  });
}
