import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/scrollable_info.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DestinationDetailPage extends StatefulWidget {
  final DestinationModel destination;
  final bool? isAdminMode;

  const DestinationDetailPage({
    super.key,
    required this.destination,
    this.isAdminMode,
  });

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  final MapController _mapController = MapController();

  late DestinationModel _destination;
  late bool _isAdmin;
  LatLng? _userLocation;
  List<OsmRouteOption> _routes = [];
  int _selectedRouteIndex = 0;

  bool _isLoadingRoute = false;
  bool _isLiveTracking = false;
  StreamSubscription<Position>? _positionSubscription;

  bool _checkSyncAdmin() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final role = authState.user.role?.trim().toLowerCase();
      if (role == 'admin') return true;
      if (role != null && role.isNotEmpty) return false;
    }

    final metaRole = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['role']
        ?.toString()
        .trim()
        .toLowerCase();
    return metaRole == 'admin';
  }

  Future<void> _resolveAdminFromStorage() async {
    if (_isAdmin) return;
    const storage = FlutterSecureStorage();
    final storedRole =
        (await storage.read(key: 'user_role'))?.trim().toLowerCase();
    if (storedRole == 'admin' && mounted) {
      setState(() => _isAdmin = true);
    }
  }

  @override
  void initState() {
    super.initState();
    _destination = widget.destination;
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
  }

  LatLng get _destinationPoint => LatLng(
        _destination.latitude ?? -7.7956,
        _destination.longitude ?? 110.3695,
      );

  bool get _hasValidDestinationCoords =>
      _destination.latitude != null && _destination.longitude != null;

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _onEditDestination() async {
    if (!_isAdmin) return;
    final isUpdated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationFormPage(destination: _destination),
      ),
    );

    if (isUpdated == true && mounted) {
      context.read<DestinationBloc>().add(
            FetchDestinationById(_destination.id),
          );
      context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
    }
  }

  Future<void> _onDeleteDestination() async {
    if (!_isAdmin) return;
    final l10n = AppLocalizations.of(context)!;
    final destName = _destination.nameId ?? _destination.nameAr;

    final confirmed = await CustomAlertDialog.showDeleteDialog(
      context: context,
      title: l10n.deleteDestination,
      content: l10n.confirmDeleteDestination(destName),
      isDelete: true,
    );

    if (confirmed == true && mounted) {
      context.read<DestinationBloc>().add(DeleteDestination(_destination.id));
    }
  }

  Future<Position?> _getCurrentPosition() async {
    final l10n = AppLocalizations.of(context)!;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.gpsServiceDisabled)),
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
            SnackBar(content: Text(l10n.locationPermissionDenied)),
          );
        }
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.locationPermissionPermanentlyDenied)),
        );
      }
      return null;
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> _fetchAndShowRoutes() async {
    final l10n = AppLocalizations.of(context)!;

    if (!_hasValidDestinationCoords) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorInvalidLocation)),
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

  Future<void> _startLiveTracking() async {
    setState(() => _isLiveTracking = true);

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
    );

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position pos) async {
      if (!mounted) return;
      final updatedLoc = LatLng(pos.latitude, pos.longitude);

      setState(() => _userLocation = updatedLoc);
      _mapController.move(updatedLoc, 17.0);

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

  String _actionButtonLabel(AppLocalizations l10n) {
    if (_isLoadingRoute) return l10n.findingBestRoute;
    if (_isLiveTracking) return l10n.stopTracking;
    if (_routes.isNotEmpty) return l10n.startTracking;
    return l10n.roadRoute;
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
    final l10n = AppLocalizations.of(context)!;
    final activeRoute =
        _routes.isNotEmpty ? _routes[_selectedRouteIndex] : null;
    final isFavorite = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(_destination.id),
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (widget.isAdminMode != null) return;
            if (authState is Authenticated) {
              final isAdmin =
                  authState.user.role?.trim().toLowerCase() == 'admin';
              if (isAdmin != _isAdmin) {
                setState(() => _isAdmin = isAdmin);
              }
            }
          },
        ),
        BlocListener<FavoriteBloc, FavoriteState>(
          listenWhen: (prev, curr) =>
              curr.error != null && prev.error != curr.error,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(AppErrorMessage.from(state.error!, l10n)),
                ),
              );
          },
        ),
      ],
      child: BlocConsumer<DestinationBloc, DestinationState>(
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent != true) return;

          if (state is DestinationLoaded) {
            setState(() => _destination = state.destination);
            _mapController.move(_destinationPoint, 15.0);
          } else if (state is DestinationActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
            context.read<DestinationBloc>().add(
                  FetchDestinations(isRefresh: true),
                );
            Navigator.pop(context);
          } else if (state is DestinationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
            );
          }
        },
        builder: (context, state) {
          final isDeleting = state is DestinationLoading &&
              ModalRoute.of(context)?.isCurrent == true;

          return Scaffold(
            body: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _destinationPoint,
                    initialZoom: 15.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.arabictour.app',
                    ),
                    if (_routes.isNotEmpty)
                      PolylineLayer(polylines: _buildRoutePolylines()),
                    MarkerLayer(markers: _buildMarkers()),
                  ],
                ),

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

                Positioned(
                  top: 44,
                  right: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          tooltip: isFavorite
                              ? l10n.removeFromFavorites
                              : l10n.saveToFavorites,
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorite
                                ? const Color(0xFF7A4341)
                                : Colors.black87,
                          ),
                          onPressed: () {
                            context
                                .read<FavoriteBloc>()
                                .add(ToggleFavorite(_destination));
                          },
                        ),
                      ),
                      if (_isAdmin) ...[
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: PopupMenuButton<String>(
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.black87,
                            ),
                            color: Colors.white,
                            elevation: 6,
                            offset: const Offset(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _onEditDestination();
                              } else if (value == 'delete') {
                                _onDeleteDestination();
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                      color: AppColors.mediumBrown,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.editDestination,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const PopupMenuDivider(height: 1),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.deleteDestination,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (activeRoute != null)
                  Positioned(
                    top: 44,
                    left: 68,
                    right: _isAdmin ? 116 : 68,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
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
                            _isLiveTracking
                                ? Icons.navigation
                                : Icons.directions,
                            color: _isLiveTracking
                                ? Colors.white
                                : const Color(0xFF1D1CE5),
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
                                          activeRoute.formattedDuration,
                                        )
                                      : l10n.estimatedDurationWithDistance(
                                          activeRoute.formattedDuration,
                                          activeRoute.formattedDistance,
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: _isLiveTracking
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                                Text(
                                  _isLiveTracking
                                      ? l10n.remainingDistance(
                                          activeRoute.formattedDistance,
                                        )
                                      : l10n.tapBadgeToSwitchRoute,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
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
                              color: _isLiveTracking
                                  ? Colors.white
                                  : Colors.black54,
                            ),
                            onPressed: _stopTracking,
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_routes.isNotEmpty)
                  Positioned(
                    right: 16,
                    bottom: MediaQuery.of(context).size.height * 0.46,
                    child: FloatingActionButton.small(
                      heroTag: 'recenter_route_btn',
                      tooltip: l10n.centerRouteTooltip,
                      backgroundColor: Colors.white,
                      onPressed: _fitMapToRouteBounds,
                      child: const Icon(
                        Icons.center_focus_strong,
                        color: AppColors.darkRed,
                      ),
                    ),
                  ),

                DraggableScrollableSheet(
                  initialChildSize: 0.42,
                  minChildSize: 0.25,
                  maxChildSize: 0.85,
                  builder: (context, scrollController) {
                    return ScrollableInfo(
                      scrollController: scrollController,
                      category: _destination.destinationType,
                      title: _destination.nameId ?? _destination.nameAr,
                      timeStatus: (_destination.openingHours['status'] ?? '')
                              .toString()
                              .trim()
                              .isNotEmpty
                          ? _destination.openingHours['status'].toString()
                          : l10n.openNowStatus,
                      description: (_destination.descriptionId ?? '')
                              .trim()
                              .isNotEmpty
                          ? _destination.descriptionId!
                          : l10n.noDestinationDescription,
                      rating: _destination.ratingAvg,
                      features: [
                        l10n.facilityPrayerRoom,
                        l10n.facilityRestaurant,
                        l10n.facilityParkingArea,
                      ],
                      actionButtonText: _actionButtonLabel(l10n),
                      imageUrl: _destination.primaryImageUrl,
                      imageUrls: _destination.galleryImageUrls,
                      onActionPressed: _handleActionButton,
                    );
                  },
                ),

                if (isDeleting)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
              ],
            ),
          );
        },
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