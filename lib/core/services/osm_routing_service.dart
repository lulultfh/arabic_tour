import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:latlong2/latlong.dart';

class OsmRouteOption {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final LatLng labelPosition;

  const OsmRouteOption({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.labelPosition,
  });

  String get formattedDuration {
    final totalMinutes = (durationSeconds / 60).round();
    if (totalMinutes < 60) {
      return '${math.max(1, totalMinutes)} min';
    }
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return mins > 0 ? '$hours jam $mins min' : '$hours jam';
  }

  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = (distanceMeters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }
}

class OsmRoutingService {
  static Future<List<OsmRouteOption>> getRoutes({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final path =
          '/route/v1/driving/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';
      final uri = Uri.https('router.project-osrm.org', path, {
        'overview': 'full',
        'geometries': 'geojson',
        'alternatives': 'true',
      });

      final request = await client.getUrl(uri);
      request.headers.set('User-Agent', 'ArabicTourApp/1.0');
      final response = await request.close();

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final routesJson = data['routes'] as List<dynamic>? ?? [];

        final List<OsmRouteOption> parsedRoutes = [];
        for (int i = 0; i < routesJson.length; i++) {
          final route = routesJson[i] as Map<String, dynamic>;
          final geometry = route['geometry'] as Map<String, dynamic>;
          final coords = geometry['coordinates'] as List<dynamic>;

          final points = coords.map((c) {
            final pair = c as List<dynamic>;
            return LatLng(
              (pair[1] as num).toDouble(),
              (pair[0] as num).toDouble(),
            );
          }).toList();

          if (points.isEmpty) continue;

          final ratio = i == 0 ? 0.45 : (i == 1 ? 0.62 : 0.30);
          final labelIdx = (points.length * ratio).floor().clamp(
            0,
            points.length - 1,
          );

          parsedRoutes.add(
            OsmRouteOption(
              points: points,
              distanceMeters: (route['distance'] as num).toDouble(),
              durationSeconds: (route['duration'] as num).toDouble(),
              labelPosition: points[labelIdx],
            ),
          );
        }

        if (parsedRoutes.isNotEmpty) {
          return parsedRoutes;
        }
      }
    } catch (_) {} finally {
      client.close();
    }

    final straightDistance = const Distance().as(
      LengthUnit.Meter,
      origin,
      destination,
    );
    final midLat = (origin.latitude + destination.latitude) / 2;
    final midLng = (origin.longitude + destination.longitude) / 2;

    return [
      OsmRouteOption(
        points: [origin, destination],
        distanceMeters: straightDistance,
        durationSeconds: (straightDistance / 8.33), 
        labelPosition: LatLng(midLat, midLng),
      ),
    ];
  }
}