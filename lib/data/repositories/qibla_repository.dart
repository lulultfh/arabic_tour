import 'dart:convert';

import 'package:arabic_tour/data/models/qibla.dart';
import 'package:http/http.dart' as http;

class QiblaRepository {
  // --- ALADHAN API: GET /v1/qibla/{latitude}/{longitude} ---
  Future<QiblaModel> fetchQibla({
    required double latitude,
    required double longitude,
    String city = '',
    String country = '',
  }) async {
    final uri = Uri.https('api.aladhan.com', '/v1/qibla/$latitude/$longitude');

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Aladhan mengembalikan status ${response.statusCode}');
    }

    final data =
        (jsonDecode(response.body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;

    return QiblaModel(
      latitude: latitude,
      longitude: longitude,
      direction: (data['direction'] as num).toDouble(),
      city: city,
      country: country,
    );
  }
}
