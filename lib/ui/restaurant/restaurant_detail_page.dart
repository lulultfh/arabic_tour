import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/rating_section.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_detail_page.dart';
import 'package:arabic_tour/ui/restaurant/menu/restaurant_menu_list_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class RestaurantDetailPage extends StatefulWidget {
  final RestaurantModel restaurant;
  final bool? isAdminMode;

  const RestaurantDetailPage({
    super.key,
    required this.restaurant,
    this.isAdminMode,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final MapController _mapController = MapController();

  late RestaurantModel _restaurant;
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
    _restaurant = widget.restaurant;
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
    context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
  }

  LatLng get _restaurantPoint => LatLng(
        _restaurant.latitude ?? -7.7956,
        _restaurant.longitude ?? 110.3695,
      );

  bool get _hasValidRestaurantCoords =>
      _restaurant.latitude != null && _restaurant.longitude != null;

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _onEditRestaurant() async {
    if (!_isAdmin) return;
    final isUpdated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantFormPage(restaurant: _restaurant),
      ),
    );

    if (isUpdated == true && mounted) {
      context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
      context.read<FavoriteBloc>().add(LoadFavorites(showLoading: false));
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

    if (!_hasValidRestaurantCoords) {
      final fallbackUrl = _restaurant.navigationUrl;
      if (fallbackUrl != null && fallbackUrl.isNotEmpty) {
        final uri = Uri.tryParse(fallbackUrl);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorInvalidLocation)),
        );
      }
      return;
    }

    setState(() => _isLoadingRoute = true);

    try {
      final position = await _getCurrentPosition();
      if (position == null) return;

      final origin = LatLng(position.latitude, position.longitude);
      final fetchedRoutes = await OsmRoutingService.getRoutes(
        origin: origin,
        destination: _restaurantPoint,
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
        destination: _restaurantPoint,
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
    _mapController.move(_restaurantPoint, 15.0);
  }

  void _fitMapToRouteBounds() {
    if (_routes.isEmpty) return;

    final allPoints = <LatLng>[
      if (_userLocation != null) _userLocation!,
      _restaurantPoint,
      ..._routes.expand((r) => r.points),
    ];

    final bounds = LatLngBounds.fromPoints(allPoints);
    final bottomSheetPadding = MediaQuery.of(context).size.height * 0.44;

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
        point: _restaurantPoint,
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
            child: _RestaurantRouteCalloutBadge(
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

  Future<void> _openAllMenuPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantMenuListPage(
          restaurant: _restaurant,
          isAdminMode: _isAdmin,
        ),
      ),
    );

    if (mounted) {
      context.read<RestaurantBloc>().add(FetchRestaurantById(_restaurant.id));
    }
  }

  void _showPhotoPreview(String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = l10n.localeName;
    final activeRoute =
        _routes.isNotEmpty ? _routes[_selectedRouteIndex] : null;
    final isFavorite = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(_restaurant.id),
    );

    return BlocListener<FavoriteBloc, FavoriteState>(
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
      child: BlocListener<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantLoaded &&
              state.restaurant.id == _restaurant.id) {
            setState(() => _restaurant = state.restaurant);
            if (_routes.isEmpty) {
              _mapController.move(_restaurantPoint, 15.0);
            }
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _restaurantPoint,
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
                            ? 'Hapus dari favorit'
                            : 'Simpan ke favorit',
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
                              .add(ToggleFavorite(_restaurant));
                        },
                      ),
                    ),
                    if (_isAdmin) ...[
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          tooltip: l10n.editRestaurant,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppColors.mediumBrown,
                          ),
                          onPressed: _onEditRestaurant,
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
                    heroTag: 'recenter_restaurant_route_btn',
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
                initialChildSize: 0.44,
                minChildSize: 0.25,
                maxChildSize: 0.88,
                builder: (context, scrollController) {
                  final photos = _restaurant.galleryImageUrls;
                  final coverUrl = _restaurant.primaryImageUrl;
                  final extraCount = photos.length > 1 ? photos.length - 1 : 0;

                  return Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF7A4341),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 50,
                              height: 5,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9A8A6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          Row(
                            children: [
                              GestureDetector(
                                onTap: coverUrl != null
                                    ? () => _showPhotoPreview(coverUrl)
                                    : null,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (coverUrl != null)
                                        Image.network(
                                          coverUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.restaurant_outlined,
                                            color: Colors.white70,
                                            size: 32,
                                          ),
                                        )
                                      else
                                        const Icon(
                                          Icons.restaurant_outlined,
                                          color: Colors.white70,
                                          size: 32,
                                        ),
                                      if (extraCount > 0)
                                        Positioned(
                                          right: 4,
                                          bottom: 4,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.72),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '+$extraCount',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_restaurant.halalLabel.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _restaurant.isCertifiedHalal
                                              ? const Color(0xFF1E8E3E)
                                              : Colors.white
                                                  .withValues(alpha: 0.18),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          _restaurant.halalLabel,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _restaurant.localizedName(langCode),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.access_time,
                                          color: Colors.white70,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _restaurant.todayHoursText,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Color(0xFFFFD700),
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          RatingSectionCard(
                            target: RatingTarget.restaurant,
                            targetId: _restaurant.id,
                            itemName: _restaurant.localizedName(langCode),
                            initialRatingAvg: _restaurant.ratingAvg,
                            initialReviewCount: _restaurant.reviewCount,
                            onRatingUpdated: (_) {
                              context
                                  .read<RestaurantBloc>()
                                  .add(FetchRestaurantById(_restaurant.id));
                            },
                          ),
                          const SizedBox(height: 15),

                          Text(
                            l10n.description,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _restaurant.localizedDescription(langCode),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),

                          if (photos.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            Text(
                              l10n.photoGalleryWithCount(photos.length),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 84,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: photos.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () =>
                                        _showPhotoPreview(photos[index]),
                                    child: Container(
                                      width: 84,
                                      height: 84,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.25),
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Image.network(
                                        photos[index],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    l10n.restaurantMenuTitle,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_restaurant.menuItems.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_restaurant.menuItems.isNotEmpty || _isAdmin)
                                TextButton.icon(
                                  onPressed: _openAllMenuPage,
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFFFFD700),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                  ),
                                  icon: Text(
                                    _isAdmin
                                        ? l10n.manageMenu
                                        : l10n.viewAllMenu,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  label: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 13,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (_restaurant.menuItems.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                l10n.noMenuForRestaurant,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          else ...[
                            ..._restaurant.menuItems.take(2).map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: RestaurantMenuHorizontalCard(
                                      menuItem: item,
                                      restaurant: _restaurant,
                                      langCode: langCode,
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                RestaurantMenuDetailPage(
                                              restaurant: _restaurant,
                                              menuItem: item,
                                              isAdminMode: _isAdmin,
                                            ),
                                          ),
                                        );
                                        if (mounted) {
                                          context.read<RestaurantBloc>().add(
                                                FetchRestaurantById(
                                                  _restaurant.id,
                                                ),
                                              );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _openAllMenuPage,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  _isAdmin
                                      ? l10n.manageAllMenuWithCount(
                                          _restaurant.menuItems.length,
                                        )
                                      : l10n.viewAllMenuWithCount(
                                          _restaurant.menuItems.length,
                                        ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _handleActionButton,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF9A8A6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                _actionButtonLabel(l10n),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantRouteCalloutBadge extends StatelessWidget {
  final String durationText;
  final String distanceText;
  final bool isSelected;

  const _RestaurantRouteCalloutBadge({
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
          painter: _RestaurantTrianglePointerPainter(color: bgColor),
        ),
      ],
    );
  }
}

class _RestaurantTrianglePointerPainter extends CustomPainter {
  final Color color;
  const _RestaurantTrianglePointerPainter({required this.color});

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
  bool shouldRepaint(covariant _RestaurantTrianglePointerPainter oldDelegate) =>
      oldDelegate.color != color;
}