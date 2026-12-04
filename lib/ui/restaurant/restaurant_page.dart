import 'dart:async';

import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/category_chip.dart';
import 'package:arabic_tour/core/widget/restaurant_card.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_detail_page.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class RestaurantPage extends StatefulWidget {
  final bool openSearch;
  final bool? isAdminMode;
  final Future<bool?> Function()? onOpenRestaurantForm;
  final Future<void> Function(RestaurantModel restaurant)? onRestaurantTap;

  const RestaurantPage({
    super.key,
    this.openSearch = false,
    this.isAdminMode,
    this.onOpenRestaurantForm,
    this.onRestaurantTap,
  });

  @override
  State<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends State<RestaurantPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late bool _isAdmin;
  bool _onlyHalal = false;
  bool _onlyOpenNow = false;
  bool _sortNearest = false;
  bool _sortHighestRating = false;

  @override
  void initState() {
    super.initState();
    _isAdmin = widget.isAdminMode ?? _checkSyncAdmin();
    if (widget.isAdminMode == null) {
      _resolveAdminFromStorage();
    }
    _fetchData(isRefresh: true);
    _scrollController.addListener(_onScroll);

    final favBloc = context.read<FavoriteBloc>();
    if (favBloc.state.favoriteIds.isEmpty && !favBloc.state.isLoading) {
      favBloc.add(LoadFavorites(showLoading: false));
    }
  }

  bool _checkSyncAdmin() {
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
    return metaRole == 'admin';
  }

  Future<void> _resolveAdminFromStorage() async {
    if (_isAdmin) return;
    const storage = FlutterSecureStorage();
    final storedRole = (await storage.read(
      key: 'user_role',
    ))?.toLowerCase().trim();
    if (storedRole == 'admin' && mounted) {
      setState(() => _isAdmin = true);
      _fetchData(isRefresh: true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<RestaurantBloc>().state;
      if (state is RestaurantsLoaded && !state.hasReachedMax) {
        context.read<RestaurantBloc>().add(
          FetchRestaurants(
            halalStatus: _onlyHalal ? 'certified' : null,
            searchQuery: _searchController.text,
            sortByRating: _sortHighestRating,
            includeInactive: _isAdmin,
            page: state.currentPage + 1,
          ),
        );
      }
    }
  }

  Future<void> _fetchData({
    bool isRefresh = true,
    bool saveSearch = false,
  }) async {
    final query = _searchController.text.trim();
    if (saveSearch && query.isNotEmpty) {
      unawaited(_recordSearchHistory(query));
    }

    context.read<RestaurantBloc>().add(
      FetchRestaurants(
        halalStatus: _onlyHalal ? 'certified' : null,
        searchQuery: query,
        sortByRating: _sortHighestRating,
        includeInactive: _isAdmin,
        isRefresh: isRefresh,
      ),
    );
  }

  Future<void> _recordSearchHistory(String query) async {
    try {
      await AppHistoryService.recordSearch(query);
    } catch (error) {
      debugPrint('RECORD SEARCH HISTORY ERROR: $error');
    }
  }

  List<RestaurantModel> _applyClientFilters(
    List<RestaurantModel> items,
    LatLng? userLocation,
  ) {
    var result = List<RestaurantModel>.from(items);

    if (_onlyOpenNow) {
      result = result.where((r) => r.isOpenNow).toList();
    }

    if (_sortNearest && userLocation != null) {
      const distance = Distance();
      result.sort((a, b) {
        final distA = (a.latitude != null && a.longitude != null)
            ? distance.as(
                LengthUnit.Meter,
                userLocation,
                LatLng(a.latitude!, a.longitude!),
              )
            : double.infinity;
        final distB = (b.latitude != null && b.longitude != null)
            ? distance.as(
                LengthUnit.Meter,
                userLocation,
                LatLng(b.latitude!, b.longitude!),
              )
            : double.infinity;
        return distA.compareTo(distB);
      });
    } else if (_sortHighestRating) {
      result.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
    }

    return result;
  }

  Future<void> _openAddRestaurant() async {
    if (!_isAdmin) return;
    final created = widget.onOpenRestaurantForm != null
        ? await widget.onOpenRestaurantForm!()
        : await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const RestaurantFormPage()),
          );
    if (created == true && mounted) {
      _fetchData(isRefresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mapsState = context.watch<MapsBloc>().state;
    final cityName = mapsState is MapsLoadSuccess
        ? mapsState.cityName
        : l10n.location;
    final userLocation = mapsState is MapsLoadSuccess
        ? mapsState.userLocation
        : null;
    final favoriteIds = context.select<FavoriteBloc, Set<String>>(
      (bloc) => bloc.state.favoriteIds,
    );
    final canPop = Navigator.canPop(context);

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
                _fetchData(isRefresh: true);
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
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        floatingActionButton: _isAdmin
            ? Padding(
                padding: EdgeInsets.only(bottom: canPop ? 8 : 88),
                child: FloatingActionButton(
                  onPressed: _openAddRestaurant,
                  backgroundColor: AppColors.landingInk,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.add, size: 26),
                ),
              )
            : null,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    if (canPop) ...[
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        l10n.facilityRestaurant,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.landingInk,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CustomSearchBar(
                  locationText: cityName,
                  hintText: l10n.searchHalalRestaurant,
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) =>
                      _fetchData(isRefresh: true, saveSearch: true),
                  onSearchTap: () =>
                      _fetchData(isRefresh: true, saveSearch: true),
                  onClearTap: () {
                    _searchController.clear();
                    setState(() {});
                    _fetchData(isRefresh: true);
                  },
                ),
              ),

              const SizedBox(height: 12),

              GlassCategoryChips(
                items: [
                  GlassChipItem(
                    label: l10n.halalChip,
                    icon: Icons.verified_rounded,
                    isSelected: _onlyHalal,
                    activeColor: AppColors.leafGreen,
                    onTap: () {
                      setState(() => _onlyHalal = !_onlyHalal);
                      _fetchData(isRefresh: true);
                    },
                  ),
                  GlassChipItem(
                    label: l10n.openNowChip,
                    icon: Icons.access_time_rounded,
                    isSelected: _onlyOpenNow,
                    onTap: () => setState(() => _onlyOpenNow = !_onlyOpenNow),
                  ),
                  GlassChipItem(
                    label: l10n.nearestChip,
                    icon: Icons.near_me_rounded,
                    isSelected: _sortNearest,
                    onTap: () {
                      setState(() {
                        _sortNearest = !_sortNearest;
                        if (_sortNearest) _sortHighestRating = false;
                      });
                    },
                  ),
                  GlassChipItem(
                    label: l10n.sortHighestRating,
                    icon: Icons.star_rounded,
                    isSelected: _sortHighestRating,
                    onTap: () {
                      setState(() {
                        _sortHighestRating = !_sortHighestRating;
                        if (_sortHighestRating) _sortNearest = false;
                      });
                      _fetchData(isRefresh: true);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Expanded(
                child: BlocBuilder<RestaurantBloc, RestaurantState>(
                  builder: (context, state) {
                    if (state is RestaurantLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      );
                    }
                    if (state is RestaurantError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.mutedText),
                          ),
                        ),
                      );
                    }
                    if (state is RestaurantsLoaded) {
                      final restaurants = _applyClientFilters(
                        state.restaurants,
                        userLocation,
                      );

                      if (restaurants.isEmpty) {
                        return RefreshIndicator(
                          color: AppColors.forestGreen,
                          onRefresh: () => _fetchData(isRefresh: true),
                          child: ListView(
                            children: [
                              const SizedBox(height: 140),
                              Center(
                                child: Text(
                                  l10n.noMatchingRestaurants,
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        color: AppColors.forestGreen,
                        onRefresh: () => _fetchData(isRefresh: true),
                        child: GridView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                          itemCount: restaurants.length,
                          itemBuilder: (context, index) {
                            final restaurant = restaurants[index];
                            return RestaurantCard(
                              restaurant: restaurant,
                              isFavorite: favoriteIds.contains(restaurant.id),
                              onFavoriteTap: () {
                                context.read<FavoriteBloc>().add(
                                  ToggleFavorite(restaurant),
                                );
                              },
                              onTap: () async {
                                if (widget.onRestaurantTap != null) {
                                  await widget.onRestaurantTap!(restaurant);
                                } else {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RestaurantDetailPage(
                                        restaurant: restaurant,
                                        isAdminMode: _isAdmin,
                                      ),
                                    ),
                                  );
                                }
                                if (mounted) _fetchData(isRefresh: true);
                              },
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
