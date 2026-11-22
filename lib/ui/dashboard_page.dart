import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_event.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/dashboard/dashboard_header.dart';
import 'package:arabic_tour/core/widget/dashboard/dashboard_prayer_card.dart';
import 'package:arabic_tour/core/widget/dashboard/dashboard_quick_menu.dart';
import 'package:arabic_tour/core/widget/dashboard/featured_destination_card.dart';
import 'package:arabic_tour/core/widget/dashboard/nearby_destination_row.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:arabic_tour/ui/destination/destination_page.dart';
import 'package:arabic_tour/ui/hotel/home_admin_hotel.dart';
import 'package:arabic_tour/ui/hotel/home_user_hotel.dart';
import 'package:arabic_tour/ui/maps/maps_page.dart';
import 'package:arabic_tour/ui/prayer/prayer_page.dart';
import 'package:arabic_tour/ui/qibla/qibla_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardPage extends StatefulWidget {
  final void Function({String? category, bool openSearch})? onOpenExplore;
  final VoidCallback? onOpenDestination;
  final VoidCallback? onOpenRestaurant;
  final VoidCallback? onOpenHotels;
  final VoidCallback? onOpenMasjid;
  final VoidCallback? onOpenQibla;
  final VoidCallback? onOpenPrayer;
  final void Function(HotelModel hotel)? onOpenHotelDetail;

  const DashboardPage({
    super.key,
    this.onOpenExplore,
    this.onOpenDestination,
    this.onOpenRestaurant,
    this.onOpenHotels,
    this.onOpenMasjid,
    this.onOpenQibla,
    this.onOpenPrayer,
    this.onOpenHotelDetail,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<DestinationModel> _featuredDestinations = [];
  List<_GeoDestinationItem> _allGeoDestinations = [];
  bool _isLoadingDestinations = true;
  String? _syncedPrayerCity;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _handleOpenDestination({String? category, bool openSearch = false}) {
    if (widget.onOpenExplore != null) {
      widget.onOpenExplore!(category: category, openSearch: openSearch);
      return;
    }
    context.read<DestinationBloc>().add(
          FetchDestinations(destinationType: category, isRefresh: true),
        );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DestinationPage()),
    );
  }

  void _handleOpenPrayer() {
    if (widget.onOpenPrayer != null) {
      widget.onOpenPrayer!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrayerPage()),
    );
  }

  void _handleOpenQibla() {
    if (widget.onOpenQibla != null) {
      widget.onOpenQibla!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QiblaPage()),
    );
  }

  void _handleOpenRestaurant() {
    if (widget.onOpenRestaurant != null) {
      widget.onOpenRestaurant!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RestaurantPage()),
    );
  }

  bool _isAdminUser() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final role = authState.user.role?.toLowerCase().trim();
      if (role == 'admin') return true;
      if (role != null && role.isNotEmpty) return false;
    }

    final metaRole = Supabase.instance.client.auth.currentUser
        ?.userMetadata?['role']
        ?.toString()
        .toLowerCase()
        .trim();
    if (metaRole == 'admin') return true;
    if (metaRole != null && metaRole.isNotEmpty) return false;

    return false;
  }

  Future<void> _handleOpenHotels() async {
    if (widget.onOpenHotels != null) {
      widget.onOpenHotels!();
      return;
    }

    bool isAdmin = _isAdminUser();

    if (!isAdmin) {
      const storage = FlutterSecureStorage();
      final storedRole = (await storage.read(key: 'user_role'))
          ?.toLowerCase()
          .trim();
      if (storedRole == 'admin') {
        isAdmin = true;
      }
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isAdmin
            ? const ManageHotelsScreen()
            : HotelsHomeScreen(
                onHotelTap: (hotel) {
                  if (widget.onOpenHotelDetail != null) {
                    widget.onOpenHotelDetail!(hotel);
                    return;
                  }
                  Navigator.pushNamed(
                    context,
                    '/maps',
                    arguments: {
                      'hotel': hotel,
                      'query': hotel.address?.trim().isNotEmpty == true
                          ? '${hotel.nameId ?? hotel.nameAr}, ${hotel.address}, ${hotel.city}'
                          : '${hotel.nameId ?? hotel.nameAr}, ${hotel.city}',
                    },
                  );
                },
                onMapViewTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapsPage()),
                  );
                },
              ),
      ),
    );
  }

  void _handleOpenMasjid() {
    if (widget.onOpenMasjid != null) {
      widget.onOpenMasjid!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrayerPage()),
    );
  }

  Future<void> _loadInitialData() async {
    final mapsState = context.read<MapsBloc>().state;
    if (mapsState is MapsLoadSuccess) {
      _syncPrayerByLocation(mapsState);
    }
    await _fetchDestinations();
  }

  void _syncPrayerByLocation(MapsLoadSuccess mapsState) {
    if (_syncedPrayerCity == mapsState.cityName) return;
    _syncedPrayerCity = mapsState.cityName;

    context.read<PrayerTodayBloc>().add(
          FetchPrayerByGps(
            latitude: mapsState.userLocation.latitude,
            longitude: mapsState.userLocation.longitude,
            city: mapsState.cityName,
            country: 'Indonesia',
          ),
        );
  }

  Future<void> _fetchDestinations() async {
    if (mounted) setState(() => _isLoadingDestinations = true);
    try {
      final repo = context.read<DestinationBloc>().repository;
      final results = await Future.wait([
        repo.getDestinations(isFeatured: true, limit: 6),
        repo.getDestinations(limit: 50),
      ]);
      final featuredList = results[0];
      final allList = results[1];
      final resolvedFeatured = featuredList.isNotEmpty
          ? featuredList
          : allList.take(5).toList();

      final geoItems = <_GeoDestinationItem>[];
      for (final item in allList) {
        final point = _extractLatLngFromJson(item.toJson());
        if (point != null) {
          geoItems.add(_GeoDestinationItem(destination: item, point: point));
        }
      }

      if (!mounted) return;
      setState(() {
        _featuredDestinations = resolvedFeatured;
        _allGeoDestinations = geoItems;
        _isLoadingDestinations = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingDestinations = false);
    }
  }

  LatLng? _extractLatLngFromJson(Map<String, dynamic> map) {
    final lat = (map['latitude'] as num?)?.toDouble();
    final lng = (map['longitude'] as num?)?.toDouble();
    if (lat != null && lng != null) return LatLng(lat, lng);

    final location = map['location'];
    if (location is Map<String, dynamic>) {
      final coords = location['coordinates'];
      if (coords is List && coords.length >= 2) {
        final lonVal = (coords[0] as num?)?.toDouble();
        final latVal = (coords[1] as num?)?.toDouble();
        if (latVal != null && lonVal != null) return LatLng(latVal, lonVal);
      }
    }
    return null;
  }

  List<_NearbyDestinationItem> _computeNearby(LatLng userLocation) {
    const distanceCalc = Distance();
    final list = <_NearbyDestinationItem>[
      for (final item in _allGeoDestinations)
        _NearbyDestinationItem(
          destination: item.destination,
          distanceMeters: distanceCalc.as(
            LengthUnit.Meter,
            userLocation,
            item.point,
          ),
        ),
    ];

    list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return list.take(5).toList();
  }

  String _localizedName(DestinationModel d, String langCode) {
    if (langCode == 'ar' && d.nameAr.trim().isNotEmpty) {
      return d.nameAr;
    }
    if (langCode == 'en' && (d.nameEn ?? '').trim().isNotEmpty) {
      return d.nameEn!;
    }
    if ((d.nameId ?? '').trim().isNotEmpty) {
      return d.nameId!;
    }
    if ((d.nameEn ?? '').trim().isNotEmpty) {
      return d.nameEn!;
    }
    return d.nameAr.trim().isNotEmpty ? d.nameAr : '-';
  }

  void _openDetail(DestinationModel destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationDetailPage(destination: destination),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

    return BlocListener<MapsBloc, MapsState>(
      listenWhen: (_, curr) => curr is MapsLoadSuccess,
      listener: (_, state) {
        if (state is MapsLoadSuccess) {
          _syncPrayerByLocation(state);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.landingForest,
            onRefresh: _loadInitialData,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const DashboardHeader(),
                      const SizedBox(height: 16),
                      DashboardSearchShortcut(
                        onTap: () => _handleOpenDestination(openSearch: true),
                      ),
                      const SizedBox(height: 20),
                      DashboardPrayerCard(
                        onOpenPrayer: _handleOpenPrayer,
                        onOpenQibla: _handleOpenQibla,
                      ),
                      const SizedBox(height: 22),
                      DashboardQuickMenu(
                        onOpenDestination:
                            widget.onOpenDestination ?? _handleOpenDestination,
                        onOpenRestaurant: _handleOpenRestaurant,
                        onOpenHotels: _handleOpenHotels,
                        onOpenMasjid: _handleOpenMasjid,
                        onOpenQibla: _handleOpenQibla,
                      ),
                      const SizedBox(height: 24),
                      _buildFeaturedSection(l10n, langCode),
                      _buildNearbySection(l10n, langCode),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection(AppLocalizations l10n, String langCode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.featuredDestinations,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _handleOpenDestination(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.landingForest,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.seeAll,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isLoadingDestinations)
          const SizedBox(
            height: 205,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.landingForest),
            ),
          )
        else if (_featuredDestinations.isEmpty)
          Container(
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lightSage),
            ),
            child: Text(
              l10n.noFeaturedDestinations,
              style: const TextStyle(color: AppColors.darkOlive, fontSize: 13),
            ),
          )
        else
          SizedBox(
            height: 215,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _featuredDestinations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, index) {
                final dest = _featuredDestinations[index];
                return FeaturedDestinationCard(
                  destination: dest,
                  title: _localizedName(dest, langCode),
                  onTap: () => _openDetail(dest),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildNearbySection(AppLocalizations l10n, String langCode) {
    return BlocBuilder<MapsBloc, MapsState>(
      builder: (_, mapsState) {
        if (mapsState is! MapsLoadSuccess) {
          return const SizedBox.shrink();
        }

        final nearbyItems = _computeNearby(mapsState.userLocation);
        if (nearbyItems.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.nearbyFromYou,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    ),
                  ),
                ),
                Text(
                  mapsState.cityName,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkOlive,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: nearbyItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final item = nearbyItems[index];
                return NearbyDestinationRow(
                  destination: item.destination,
                  title: _localizedName(item.destination, langCode),
                  distanceMeters: item.distanceMeters,
                  onTap: () => _openDetail(item.destination),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _GeoDestinationItem {
  final DestinationModel destination;
  final LatLng point;

  const _GeoDestinationItem({required this.destination, required this.point});
}

class _NearbyDestinationItem {
  final DestinationModel destination;
  final double distanceMeters;

  const _NearbyDestinationItem({
    required this.destination,
    required this.distanceMeters,
  });
}