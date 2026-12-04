import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/destination/destination_bloc.dart';
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_event.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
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
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class DashboardPage extends StatefulWidget {
  final void Function({String? category, bool openSearch})? onOpenExplore;
  final VoidCallback? onOpenDestination;
  final VoidCallback? onOpenRestaurant;
  final VoidCallback? onOpenHotels;
  final VoidCallback? onOpenMasjid;
  final VoidCallback? onOpenQibla;
  final VoidCallback? onOpenPrayer;
  final void Function(HotelModel hotel)? onOpenHotelDetail;
  final VoidCallback? onRestrictedAction;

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
    this.onRestrictedAction,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;

  List<DestinationModel> _allDestinations = [];
  List<DestinationModel> _featuredDestinations = [];
  List<DestinationModel> _remoteSearchResults = [];
  List<_GeoDestinationItem> _allGeoDestinations = [];
  bool _isLoadingDestinations = true;
  bool _isSearchingRemote = false;
  String? _syncedPrayerCity;
  String _searchQuery = '';
  String _lastExecutedQuery = '';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);

    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _lastExecutedQuery = '';
        _remoteSearchResults = [];
        _isSearchingRemote = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _executeSearch(trimmed);
    });
  }

  Future<void> _executeSearch(
    String query, {
    bool saveToHistory = false,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _searchQuery = '';
        _lastExecutedQuery = '';
        _remoteSearchResults = [];
        _isSearchingRemote = false;
      });
      return;
    }

    if (saveToHistory) {
      unawaited(_recordSearchHistory(trimmed));
    }

    if (_lastExecutedQuery == trimmed && !_isSearchingRemote) return;
    _lastExecutedQuery = trimmed;

    setState(() => _isSearchingRemote = true);
    try {
      final repo = context.read<DestinationBloc>().repository;
      final fetched = await repo.getDestinations(
        searchQuery: trimmed,
        limit: 50,
      );
      if (!mounted || _searchQuery.trim() != trimmed) return;

      setState(() {
        _remoteSearchResults = fetched;
        _isSearchingRemote = false;
      });
    } catch (_) {
      if (mounted && _searchQuery.trim() == trimmed) {
        setState(() => _isSearchingRemote = false);
      }
    }
  }

  Future<void> _recordSearchHistory(String query) async {
    try {
      await AppHistoryService.recordSearch(query);
    } catch (error) {
      debugPrint('RECORD SEARCH HISTORY ERROR: $error');
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _searchQuery = '';
      _lastExecutedQuery = '';
      _remoteSearchResults = [];
      _isSearchingRemote = false;
    });
  }

  void _handleOpenDestination({String? category, bool openSearch = false}) {
    if (_requireLogin()) return;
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
    if (_requireLogin()) return;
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
    if (_requireLogin()) return;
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
    if (_requireLogin()) return;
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

    final metaRole = Supabase
        .instance
        .client
        .auth
        .currentUser
        ?.userMetadata?['role']
        ?.toString()
        .toLowerCase()
        .trim();
    if (metaRole == 'admin') return true;
    if (metaRole != null && metaRole.isNotEmpty) return false;

    return false;
  }

  Future<void> _handleOpenHotels() async {
    if (_requireLogin()) return;
    if (widget.onOpenHotels != null) {
      widget.onOpenHotels!();
      return;
    }

    bool isAdmin = _isAdminUser();

    if (!isAdmin) {
      const storage = FlutterSecureStorage();
      final storedRole = (await storage.read(
        key: 'user_role',
      ))?.toLowerCase().trim();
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
    if (_requireLogin()) return;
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

  String _destinationKey(DestinationModel d) {
    final id = d.toJson()['id']?.toString().trim() ?? '';
    if (id.isNotEmpty) return id;
    return '${d.nameId ?? ''}|${d.nameEn ?? ''}|${d.nameAr}';
  }

  List<DestinationModel> _mergeUniqueDestinations(
    Iterable<DestinationModel> primary,
    Iterable<DestinationModel> secondary,
  ) {
    final map = <String, DestinationModel>{};
    for (final item in primary) {
      map[_destinationKey(item)] = item;
    }
    for (final item in secondary) {
      map.putIfAbsent(_destinationKey(item), () => item);
    }
    return map.values.toList();
  }

  Future<void> _fetchDestinations() async {
    if (mounted) setState(() => _isLoadingDestinations = true);
    try {
      final repo = context.read<DestinationBloc>().repository;
      final results = await Future.wait([
        repo.getDestinations(isFeatured: true, limit: 10),
        repo.getDestinations(limit: 100),
      ]);
      final isAdmin = _isAdminUser();
      final featuredList = isAdmin
          ? results[0]
          : results[0].where((d) => d.isActive).toList();
      final allList = isAdmin
          ? results[1]
          : results[1].where((d) => d.isActive).toList();

      final combinedAll = _mergeUniqueDestinations(featuredList, allList);
      final resolvedFeatured = featuredList.isNotEmpty
          ? featuredList
          : combinedAll.take(5).toList();

      final geoItems = <_GeoDestinationItem>[];
      for (final item in combinedAll) {
        final point = _extractLatLngFromJson(item.toJson());
        if (point != null) {
          geoItems.add(_GeoDestinationItem(destination: item, point: point));
        }
      }

      if (!mounted) return;
      setState(() {
        _allDestinations = combinedAll;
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

  bool _matchesQuery(DestinationModel d, String lowerQuery) {
    final json = d.toJson();
    final searchableValues = <String>[
      d.nameId ?? '',
      d.nameEn ?? '',
      d.nameAr,
      json['city']?.toString() ?? '',
      json['province']?.toString() ?? '',
      json['address']?.toString() ?? '',
      json['destination_type']?.toString() ?? '',
      json['category']?.toString() ?? '',
      json['description_id']?.toString() ?? '',
      json['description_en']?.toString() ?? '',
      json['description_ar']?.toString() ?? '',
    ];
    return searchableValues.any(
      (text) => text.toLowerCase().contains(lowerQuery),
    );
  }

  List<DestinationModel> _resolveSearchResults(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final isAdmin = _isAdminUser();
    final localMatches = _allDestinations.where(
      (d) => (isAdmin || d.isActive) && _matchesQuery(d, q),
    );
    final remoteMatches = _remoteSearchResults.where(
      (d) => isAdmin || d.isActive,
    );

    return _mergeUniqueDestinations(localMatches, remoteMatches);
  }

  String? _extractDestinationImage(Map<String, dynamic> json) {
    for (final key in ['image_url', 'thumbnail_url', 'cover_image']) {
      final val = json[key]?.toString().trim();
      if (val != null && val.isNotEmpty) return val;
    }
    final list = json['image_urls'] ?? json['images'];
    if (list is List && list.isNotEmpty) {
      final first = list.first?.toString().trim();
      if (first != null && first.isNotEmpty) return first;
    }
    return null;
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
    if (_requireLogin()) return;
    _searchFocusNode.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationDetailPage(
          destination: destination,
          isAdminMode: _isAdminUser(),
        ),
      ),
    );
  }

  bool _requireLogin() {
    final onRestrictedAction = widget.onRestrictedAction;
    if (onRestrictedAction == null) return false;
    onRestrictedAction();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode = context
        .watch<LanguageBloc>()
        .state
        .locale
        .languageCode
        .toLowerCase();
    final isSearching = _searchQuery.trim().isNotEmpty;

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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const DashboardHeader(),
                      const SizedBox(height: 16),
                      DashboardSearchShortcut(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        onChanged: _onSearchChanged,
                        onSubmitted: (val) {
                          _debounce?.cancel();
                          _searchFocusNode.unfocus();
                          setState(() => _searchQuery = val);
                          _executeSearch(val, saveToHistory: true);
                        },
                        onSearchTap: () {
                          _debounce?.cancel();
                          _searchFocusNode.unfocus();
                          _executeSearch(
                            _searchController.text,
                            saveToHistory: true,
                          );
                        },
                        onClear: _clearSearch,
                        onFilterTap: () =>
                            _handleOpenDestination(openSearch: true),
                      ),
                      const SizedBox(height: 20),
                      if (isSearching)
                        _buildSearchResultsSection(l10n, langCode)
                      else ...[
                        DashboardPrayerCard(
                          onOpenPrayer: _handleOpenPrayer,
                          onOpenQibla: _handleOpenQibla,
                        ),
                        const SizedBox(height: 22),
                        DashboardQuickMenu(
                          onOpenDestination:
                              widget.onOpenDestination ??
                              _handleOpenDestination,
                          onOpenRestaurant: _handleOpenRestaurant,
                          onOpenHotels: _handleOpenHotels,
                          onOpenMasjid: _handleOpenMasjid,
                          onOpenQibla: _handleOpenQibla,
                        ),
                        const SizedBox(height: 24),
                        _buildFeaturedSection(l10n, langCode),
                        _buildNearbySection(l10n, langCode),
                      ],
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

  Widget _buildSearchResultsSection(AppLocalizations l10n, String langCode) {
    final results = _resolveSearchResults(_searchQuery);
    final showLoader =
        (_isLoadingDestinations || _isSearchingRemote) && results.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.searchResultsCount(results.length),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
            ),
            TextButton(
              onPressed: _clearSearch,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.landingForest,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.closeAction,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (showLoader)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.landingForest),
            ),
          )
        else if (results.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.softBorder),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 36,
                  color: AppColors.mutedText,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.destinationQueryNotFound(_searchQuery.trim()),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.landingInk,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _handleOpenDestination(openSearch: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.landingForest,
                        side: const BorderSide(color: AppColors.landingForest),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.explore_outlined, size: 17),
                      label: Text(l10n.searchInExplore),
                    ),
                    OutlinedButton.icon(
                      onPressed: _handleOpenHotels,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.landingForest,
                        side: const BorderSide(color: AppColors.landingForest),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.hotel_outlined, size: 17),
                      label: Text(l10n.searchHotelsAction),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final dest = results[index];
              final json = dest.toJson();
              final imageUrl = _extractDestinationImage(json);
              final city = [
                json['city']?.toString().trim() ?? '',
                json['province']?.toString().trim() ?? '',
              ].where((e) => e.isNotEmpty).join(', ');

              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openDetail(dest),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.softBorder),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 58,
                            height: 58,
                            child: imageUrl != null
                                ? Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _searchFallbackThumb(),
                                  )
                                : _searchFallbackThumb(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _localizedName(dest, langCode),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.landingInk,
                                ),
                              ),
                              if (city.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: AppColors.mutedText,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        city,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _searchFallbackThumb() {
    return Container(
      color: AppColors.mistChip,
      alignment: Alignment.center,
      child: const Icon(
        Icons.place_outlined,
        color: AppColors.landingForest,
        size: 24,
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
                  onFavoriteTap: widget.onRestrictedAction,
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
                  onFavoriteTap: widget.onRestrictedAction,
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
