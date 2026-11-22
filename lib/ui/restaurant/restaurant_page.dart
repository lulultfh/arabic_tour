import 'package:arabic_tour/bloc/auth/auth_bloc.dart';
import 'package:arabic_tour/bloc/auth/auth_state.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_bloc.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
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
import 'package:latlong2/latlong.dart';

class RestaurantPage extends StatefulWidget {
  final bool openSearch;
  const RestaurantPage({super.key, this.openSearch = false});

  @override
  State<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends State<RestaurantPage> {
  static const Color _primaryBrown = Color(0xFF7A4341);
  static const Color _bgPage = Color(0xFFF5F1EF);

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _onlyHalal = false;
  bool _onlyOpenNow = false;
  bool _sortNearest = false;
  bool _sortHighestRating = false;

  @override
  void initState() {
    super.initState();
    _fetchData(isRefresh: true);
    _scrollController.addListener(_onScroll);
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
                page: state.currentPage + 1,
              ),
            );
      }
    }
  }

  Future<void> _fetchData({bool isRefresh = true}) async {
    context.read<RestaurantBloc>().add(
          FetchRestaurants(
            halalStatus: _onlyHalal ? 'certified' : null,
            searchQuery: _searchController.text,
            sortByRating: _sortHighestRating,
            isRefresh: isRefresh,
          ),
        );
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
    final created = await Navigator.push<bool>(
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
    final cityName =
        mapsState is MapsLoadSuccess ? mapsState.cityName : l10n.location;
    final userLocation =
        mapsState is MapsLoadSuccess ? mapsState.userLocation : null;
    final canPop = Navigator.canPop(context);
    final authState = context.watch<AuthBloc>().state;
    final isAdmin = authState is Authenticated &&
    authState.user.role.trim().toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      floatingActionButton: isAdmin ? Padding(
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
      :null,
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
                            color: Color(0xFF1A1A1A),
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
                        color: Color(0xFF1A1A1A),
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
                onSubmitted: (_) => _fetchData(isRefresh: true),
                onSearchTap: () => _fetchData(isRefresh: true),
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
                  activeColor: const Color(0xFF1E8E3E),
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
                      child: CircularProgressIndicator(color: _primaryBrown),
                    );
                  }
                  if (state is RestaurantError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black54),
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
                        color: _primaryBrown,
                        onRefresh: () => _fetchData(isRefresh: true),
                        child: ListView(
                          children: [
                            const SizedBox(height: 140),
                            Center(
                              child: Text(
                                l10n.noMatchingRestaurants,
                                style: const TextStyle(
                                  color: Color(0xFF777777),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: _primaryBrown,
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
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RestaurantDetailPage(
                                    restaurant: restaurant,
                                  ),
                                ),
                              );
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
    );
  }
}