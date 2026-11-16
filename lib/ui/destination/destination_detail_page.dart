import 'dart:async';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/scrollable_info.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;

class DestinationDetailPage extends StatefulWidget {
  final DestinationModel destination;
  const DestinationDetailPage({super.key, required this.destination});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  final MapController _mapController = MapController();

  LatLng? _userLocation;
  List<OsmRouteOption> _routes = [];
  int _selectedRouteIndex = 0;

  bool _isLoadingRoute = false;
  bool _isLiveTracking = false;
  StreamSubscription<Position>? _positionSubscription;

  LatLng get _destinationPoint => LatLng(
    widget.destination.latitude ?? -7.7956,
    widget.destination.longitude ?? 110.3695,
  );

  bool get _hasValidDestinationCoords =>
      widget.destination.latitude != null &&
      widget.destination.longitude != null;

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<Position?> _getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aktifkan layanan GPS terlebih dahulu.'),
          ),
        );
      }
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin akses lokasi ditolak.')),
          );
        }
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin lokasi diblokir permanen. Ubah di pengaturan aplikasi.',
            ),
          ),
        );
      }
      return null;
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Langkah 1: Hitung & tampilkan pilihan rute di peta (seperti tampilan GMaps)
  Future<void> _fetchAndShowRoutes() async {
    if (!_hasValidDestinationCoords) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Titik koordinat destinasi ini belum diatur.'),
        ),
      );
      return;
    }

    setState(() => _isLoadingRoute = true);

    try {
      final position = await _getCurrentPosition();
      if (position == null) return;

      final origin = LatLng(position.latitude, position.longitude);
      final fetchedRoutes = await OsmRoutingService.getRoutes(
        origin: origin,
        destination: _destinationPoint,
      );

      if (!mounted) return;
      setState(() {
        _userLocation = origin;
        _routes = fetchedRoutes;
        _selectedRouteIndex = 0;
      });

      _fitMapToRouteBounds();
    } finally {
      if (mounted) setState(() => _isLoadingRoute = false);
    }
  }

  /// Langkah 2: Mulai live GPS tracking mengikuti pergerakan pengguna
  Future<void> _startLiveTracking() async {
    setState(() => _isLiveTracking = true);

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5, // update setiap berpindah 5 meter
    );

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position pos) async {
      if (!mounted) return;
      final updatedLoc = LatLng(pos.latitude, pos.longitude);

      setState(() => _userLocation = updatedLoc);
      _mapController.move(updatedLoc, 17.0);

      // Perbarui rute & estimasi waktu dari posisi terbaru
      final updatedRoutes = await OsmRoutingService.getRoutes(
        origin: updatedLoc,
        destination: _destinationPoint,
      );

      if (!mounted || !_isLiveTracking) return;
      if (updatedRoutes.isNotEmpty) {
        setState(() {
          _routes = updatedRoutes;
          if (_selectedRouteIndex >= _routes.length) {
            _selectedRouteIndex = 0;
          }
        });
      }
    });
  }

  void _stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    setState(() {
      _isLiveTracking = false;
      _routes = [];
      _selectedRouteIndex = 0;
    });
    _mapController.move(_destinationPoint, 15.0);
  }

  void _fitMapToRouteBounds() {
    if (_routes.isEmpty) return;

    final allPoints = <LatLng>[
      if (_userLocation != null) _userLocation!,
      _destinationPoint,
      ..._routes.expand((r) => r.points),
    ];

    final bounds = LatLngBounds.fromPoints(allPoints);
    final bottomSheetPadding = MediaQuery.of(context).size.height * 0.42;

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: EdgeInsets.fromLTRB(48, 95, 48, bottomSheetPadding),
      ),
    );
  }

  String get _actionButtonLabel {
    if (_isLoadingRoute) return 'Mencari Rute...';
    if (_isLiveTracking) return 'Hentikan Tracking';
    if (_routes.isNotEmpty) return 'Mulai Tracking';
    return 'Rute Jalan';
  }

  Future<void> _handleActionButton() async {
    if (_isLoadingRoute) return;

    if (_isLiveTracking) {
      _stopTracking();
    } else if (_routes.isNotEmpty) {
      await _startLiveTracking();
    } else {
      await _fetchAndShowRoutes();
    }
  }

  List<Polyline> _buildRoutePolylines() {
    if (_routes.isEmpty) return [];

    final List<Polyline> polylines = [];

    // Gambar rute alternatif terlebih dahulu agar berada di lapisan bawah
    for (int i = 0; i < _routes.length; i++) {
      if (i == _selectedRouteIndex) continue;
      polylines.add(
        Polyline(
          points: _routes[i].points,
          color: const Color(0xFF60A5FA),
          strokeWidth: 5.5,
          borderColor: const Color(0xFF2563EB),
          borderStrokeWidth: 1.5,
        ),
      );
    }

    // Gambar rute utama/terpilih di lapisan paling atas (biru tua pekat)
    final activeRoute = _routes[_selectedRouteIndex];
    polylines.add(
      Polyline(
        points: activeRoute.points,
        color: const Color(0xFF1D1CE5),
        strokeWidth: 7.0,
        borderColor: const Color(0xFF0F172A),
        borderStrokeWidth: 2.0,
      ),
    );

    return polylines;
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // 1. Marker titik mulai (Posisi Pengguna)
    if (_userLocation != null) {
      markers.add(
        Marker(
          point: _userLocation!,
          width: 34,
          height: 34,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.22),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(6),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black87, width: 3.5),
              ),
            ),
          ),
        ),
      );
    }

    // 2. Marker tujuan (Destinasi)
    markers.add(
      Marker(
        point: _destinationPoint,
        width: 48,
        height: 48,
        alignment: Alignment.topCenter,
        child: const Icon(
          Icons.location_pin,
          color: Color(0xFFDC2626),
          size: 46,
        ),
      ),
    );

    // 3. Callout badge durasi & jarak di atas jalur rute
    for (int i = 0; i < _routes.length; i++) {
      final route = _routes[i];
      final isSelected = i == _selectedRouteIndex;

      markers.add(
        Marker(
          point: route.labelPosition,
          width: 118,
          height: 54,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () {
              setState(() => _selectedRouteIndex = i);
            },
            child: _RouteCalloutBadge(
              durationText: route.formattedDuration,
              distanceText: route.formattedDistance,
              isSelected: isSelected,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final activeRoute = _routes.isNotEmpty
        ? _routes[_selectedRouteIndex]
        : null;

    return Scaffold(
      body: Stack(
        children: [
          // Peta OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _destinationPoint,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.arabictour.app',
              ),
              if (_routes.isNotEmpty)
                PolylineLayer(polylines: _buildRoutePolylines()),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),

          // Tombol Kembali
          Positioned(
            top: 44,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Banner Info Live Tracking / Rute di Bagian Atas
          if (activeRoute != null)
            Positioned(
              top: 44,
              left: 70,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _isLiveTracking
                      ? const Color(0xFF1D1CE5)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      _isLiveTracking ? Icons.navigation : Icons.directions,
                      color: _isLiveTracking
                          ? Colors.white
                          : const Color(0xFF1D1CE5),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isLiveTracking
                                ? 'Navigasi Aktif • ${activeRoute.formattedDuration}'
                                : 'Estimasi ${activeRoute.formattedDuration} (${activeRoute.formattedDistance})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _isLiveTracking
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            _isLiveTracking
                                ? 'Sisa jarak ${activeRoute.formattedDistance}'
                                : 'Tap badge di peta untuk ganti rute',
                            style: TextStyle(
                              fontSize: 11,
                              color: _isLiveTracking
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: _isLiveTracking ? Colors.white : Colors.black54,
                      ),
                      onPressed: _stopTracking,
                    ),
                  ],
                ),
              ),
            ),

          // Tombol Fokus Kamera ke Rute / Lokasi Pengguna
          if (_routes.isNotEmpty)
            Positioned(
              right: 16,
              bottom: MediaQuery.of(context).size.height * 0.46,
              child: FloatingActionButton.small(
                heroTag: 'recenter_route_btn',
                backgroundColor: Colors.white,
                onPressed: _fitMapToRouteBounds,
                child: const Icon(
                  Icons.center_focus_strong,
                  color: AppColors.darkRed,
                ),
              ),
            ),

          // Bottom Sheet Informasi Destinasi
          DraggableScrollableSheet(
            initialChildSize: 0.42,
            minChildSize: 0.25,
            maxChildSize: 0.75,
            builder: (context, scrollController) {
              return ScrollableInfo(
                scrollController: scrollController,
                category: widget.destination.destinationType,
                title: widget.destination.nameId ?? widget.destination.nameAr,
                timeStatus:
                    widget.destination.openingHours['status'] ??
                    'Buka Saat Ini',
                description:
                    widget.destination.descriptionId ??
                    'Belum ada deskripsi untuk destinasi ini.',
                rating: widget.destination.ratingAvg,
                features: const ['Mushola', 'Restoran', 'Area Parkir'],
                actionButtonText: _actionButtonLabel,
                imageUrl: widget.destination.primaryImageUrl ?? '',
                onActionPressed: _handleActionButton,
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Widget callout badge waktu & jarak di atas jalur rute (biru untuk aktif, putih untuk alternatif)
class _RouteCalloutBadge extends StatelessWidget {
  final String durationText;
  final String distanceText;
  final bool isSelected;

  const _RouteCalloutBadge({
    required this.durationText,
    required this.distanceText,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected ? const Color(0xFF1D1CE5) : Colors.white;
    final primaryTextColor = isSelected ? Colors.white : Colors.black87;
    final secondaryTextColor = isSelected ? Colors.white70 : Colors.black54;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: isSelected
                ? null
                : Border.all(color: Colors.black12, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.directions_car,
                    size: 13,
                    color: primaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    durationText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                    ),
                  ),
                ],
              ),
              Text(
                distanceText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        CustomPaint(
          size: const Size(10, 6),
          painter: _TrianglePointerPainter(color: bgColor),
        ),
      ],
    );
  }
}

class _TrianglePointerPainter extends CustomPainter {
  final Color color;
  const _TrianglePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePointerPainter oldDelegate) =>
      oldDelegate.color != color;
}