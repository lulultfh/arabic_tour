import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/core/helper/prayer_time_resolver.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/mosque/mosque_form_page.dart';

class MosqueDetailPage extends StatefulWidget {
  final MosqueModel mosque;
  final MosqueBloc mosqueBloc;

  /// Titik tujuan rute, dari OsmMosque.point. Null untuk masjid tersimpan.
  final LatLng? destination;

  /// True jika masih draft dari hasil pencarian OSM (belum tersimpan).
  final bool isDraft;

  const MosqueDetailPage({
    super.key,
    required this.mosque,
    required this.mosqueBloc,
    this.destination,
    this.isDraft = false,
  });

  @override
  State<MosqueDetailPage> createState() => _MosqueDetailPageState();
}

class _MosqueDetailPageState extends State<MosqueDetailPage> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSubscription;

  List<OsmRouteOption> _routes = [];
  int _selectedRouteIndex = 0;
  LatLng? _userLocation;
  bool _isLoadingRoute = false;
  bool _isLiveTracking = false;

  MosqueModel get _mosque => widget.mosque;
  /// Sama seperti destinasi: koordinat dari data masjid (DB), atau dari hasil OSM.
  LatLng? get _point => widget.destination ?? _mosque.point;
  LatLng get _mapCenter => _point ?? PrayerTimeResolver.defaultLocation;

  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    MosqueRepository().isCurrentUserAdmin().then((admin) {
      if (mounted && admin) setState(() => _isAdmin = true);
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Draft dari OSM: buka form untuk disimpan. Masjid tersimpan: buka form edit.
  Future<void> _openForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: widget.mosqueBloc,
          child: widget.isDraft
              ? MosqueFormPage(initialMosque: _mosque)
              : MosqueFormPage(existingMosque: _mosque),
        ),
      ),
    );
    if (result == true && mounted) Navigator.pop(context, true);
  }

  Future<Position?> _currentPosition() async {
    final l10n = AppLocalizations.of(context)!;
    if (!await Geolocator.isLocationServiceEnabled()) {
      _snack(l10n.gpsServiceDisabled);
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack(l10n.locationPermissionDenied);
      return null;
    }

    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _fetchRoutes() async {
    final destination = _point;
    if (destination == null) {
      _snack(AppLocalizations.of(context)!.mosqueCoordinatesMissing);
      return;
    }

    setState(() => _isLoadingRoute = true);
    try {
      final position = await _currentPosition();
      if (position == null) return;

      final origin = LatLng(position.latitude, position.longitude);
      final routes = await OsmRoutingService.getRoutes(
        origin: origin,
        destination: destination,
      );
      if (!mounted) return;

      setState(() {
        _userLocation = origin;
        _routes = routes;
        _selectedRouteIndex = 0;
      });
      _fitRoutes();
    } finally {
      if (mounted) setState(() => _isLoadingRoute = false);
    }
  }

  void _startTracking() {
    final destination = _point;
    if (destination == null) return;

    setState(() => _isLiveTracking = true);
    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen((Position pos) async {
      if (!mounted || !_isLiveTracking) return;
      final current = LatLng(pos.latitude, pos.longitude);

      setState(() => _userLocation = current);
      _mapController.move(current, 17.0);

      final routes = await OsmRoutingService.getRoutes(
        origin: current,
        destination: destination,
      );
      if (!mounted || !_isLiveTracking) return;
      if (routes.isNotEmpty) {
        setState(() {
          _routes = routes;
          if (_selectedRouteIndex >= routes.length) _selectedRouteIndex = 0;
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
    if (_point != null) _mapController.move(_point!, 16.0);
  }

  void _fitRoutes() {
    final destination = _point;
    if (_routes.isEmpty || destination == null) return;

    final points = <LatLng>[
      ?_userLocation,
      destination,
      ..._routes.expand((r) => r.points),
    ];
    final sheetHeight = MediaQuery.of(context).size.height * 0.45;

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: EdgeInsets.fromLTRB(48, 110, 48, sheetHeight),
      ),
    );
  }

  String _actionLabel(AppLocalizations l10n) {
    if (_isLoadingRoute) return l10n.findingBestRoute;
    if (_isLiveTracking) return l10n.stopTracking;
    if (_routes.isNotEmpty) return l10n.startTracking;
    return l10n.roadRoute;
  }

  Future<void> _onAction() async {
    if (_isLoadingRoute) return;
    if (_isLiveTracking) {
      _stopTracking();
    } else if (_routes.isNotEmpty) {
      _startTracking();
    } else {
      await _fetchRoutes();
    }
  }

  List<Polyline> _buildPolylines() {
    final polylines = <Polyline>[];
    for (var i = 0; i < _routes.length; i++) {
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
    polylines.add(
      Polyline(
        points: _routes[_selectedRouteIndex].points,
        color: const Color(0xFF1D1CE5),
        strokeWidth: 7.0,
        borderColor: const Color(0xFF0F172A),
        borderStrokeWidth: 2.0,
      ),
    );
    return polylines;
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    if (_userLocation != null) {
      markers.add(
        Marker(
          point: _userLocation!,
          width: 34,
          height: 34,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.22),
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

    final destination = _point;
    if (destination != null) {
      markers.add(
        Marker(
          point: destination,
          width: 46,
          height: 46,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: const Icon(Icons.mosque, color: AppColors.darkRed, size: 26),
          ),
        ),
      );
    }

    for (var i = 0; i < _routes.length; i++) {
      final route = _routes[i];
      markers.add(
        Marker(
          point: route.labelPosition,
          width: 118,
          height: 54,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            onTap: () => setState(() => _selectedRouteIndex = i),
            child: _RouteCalloutBadge(
              durationText: route.formattedDuration,
              distanceText: route.formattedDistance,
              isSelected: i == _selectedRouteIndex,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeRoute =
        _routes.isNotEmpty ? _routes[_selectedRouteIndex] : null;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _mapCenter,
              initialZoom: _point != null ? 16.0 : 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.arabictour.app',
              ),
              if (_routes.isNotEmpty) PolylineLayer(polylines: _buildPolylines()),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),

          Positioned(
            top: 44,
            left: 16,
            child: _circleButton(
              icon: Icons.arrow_back,
              tooltip: l10n.backAction,
              onPressed: () => Navigator.pop(context),
            ),
          ),

          Positioned(
            top: 44,
            right: 16,
            child: widget.isDraft
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.darkOlive,
                      foregroundColor: AppColors.white,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _openForm,
                    icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                    label: Text(l10n.save),
                  )
                : _isAdmin
                    ? _circleButton(
                        icon: Icons.edit_outlined,
                        tooltip: l10n.edit,
                        onPressed: _openForm,
                      )
                    : const SizedBox.shrink(),
          ),

          if (activeRoute != null)
            Positioned(
              top: 44,
              left: 68,
              right: 68,
              child: _routeBanner(activeRoute, l10n),
            ),

          if (_routes.isNotEmpty)
            Positioned(
              right: 16,
              bottom: MediaQuery.of(context).size.height * 0.48,
              child: FloatingActionButton.small(
                heroTag: 'mosque_recenter_btn',
                backgroundColor: Colors.white,
                onPressed: _fitRoutes,
                child: const Icon(Icons.center_focus_strong, color: AppColors.darkRed),
              ),
            ),

          DraggableScrollableSheet(
            initialChildSize: 0.45,
            minChildSize: 0.22,
            maxChildSize: 0.85,
            snap: true,
            builder: (context, scrollController) =>
                _sheet(scrollController, l10n),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.black87),
        onPressed: onPressed,
      ),
    );
  }

  Widget _routeBanner(OsmRouteOption route, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _isLiveTracking ? const Color(0xFF1D1CE5) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Icon(
            _isLiveTracking ? Icons.navigation : Icons.directions,
            color: _isLiveTracking ? Colors.white : const Color(0xFF1D1CE5),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isLiveTracking
                      ? l10n.navigationActiveWithDuration(
                          route.formattedDuration,
                        )
                      : l10n.estimatedDurationWithDistance(
                          route.formattedDuration,
                          route.formattedDistance,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: _isLiveTracking ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  _isLiveTracking
                      ? l10n.remainingDistance(route.formattedDistance)
                      : l10n.tapBadgeToSwitchRoute,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: _isLiveTracking ? Colors.white70 : Colors.black54,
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
    );
  }

  Widget _sheet(
    ScrollController scrollController,
    AppLocalizations l10n,
  ) {
    final m = _mosque;
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();
    final description = m.localizedDescription(langCode);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            m.localizedName(langCode),
            textDirection:
                langCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkOlive,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [m.city, m.country].where((s) => s.isNotEmpty).join(', '),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _facilityChip(
                Icons.woman_outlined,
                l10n.womenPrayerArea,
                m.womenPrayerArea,
                l10n,
              ),
              _facilityChip(
                Icons.water_drop_outlined,
                l10n.ablutionFacility,
                m.ablutionFacility,
                l10n,
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.darkOlive,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: const StadiumBorder(),
            ),
            onPressed: _point == null ? null : _onAction,
            icon: Icon(
              _isLiveTracking ? Icons.stop_circle_outlined : Icons.directions_walk,
              size: 18,
            ),
            label: Text(_actionLabel(l10n)),
          ),
          if (_point == null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.mosqueCoordinatesMissing,
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
          const SizedBox(height: 20),
          _sectionTitle(l10n.address),
          const SizedBox(height: 10),
          _card([
            _infoRow(Icons.place_outlined, _orDash(m.address)),
            _infoRow(Icons.location_city_outlined, _orDash(m.city)),
            _infoRow(Icons.map_outlined, _orDash(m.province)),
            _infoRow(Icons.public_outlined, _orDash(m.country)),
          ]),
          if (description != null) ...[
            const SizedBox(height: 20),
            _sectionTitle(l10n.aboutSectionTitle),
            const SizedBox(height: 10),
            _card([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  description,
                  textDirection:
                      langCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }

  String _orDash(String? value) =>
      (value == null || value.trim().isEmpty) ? '-' : value;

  Widget _facilityChip(
    IconData icon,
    String label,
    bool available,
    AppLocalizations l10n,
  ) {
    final color = available ? AppColors.darkOlive : Colors.black38;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            available ? label : l10n.facilityUnavailable(label),
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mediumBrown, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkOlive,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.darkOlive,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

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
            border: isSelected ? null : Border.all(color: Colors.black12),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.directions_car, size: 13, color: primaryTextColor),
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
