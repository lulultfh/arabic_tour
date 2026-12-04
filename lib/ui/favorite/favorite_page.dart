import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/favorite_card.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:arabic_tour/ui/hotel/detail_hotel.dart';
import 'package:arabic_tour/ui/restaurant/restaurant_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _FavoriteFilter { all, destination, restaurant, hotel }

class FavoritePage extends StatefulWidget {
  final String? profileId;
  final void Function(HotelModel hotel)? onHotelTap;

  const FavoritePage({
    super.key,
    this.profileId,
    this.onHotelTap,
  });

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  static const Color _accentColor = AppColors.forestGreen;
  static const Color _textDark = AppColors.landingInk;
  static const Color _textMuted = AppColors.mutedText;

  _FavoriteFilter _selectedFilter = _FavoriteFilter.all;

  String? get _effectiveProfileId =>
      widget.profileId ?? Supabase.instance.client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _loadAllFavorites(showLoading: true);
  }

  void _loadAllFavorites({required bool showLoading}) {
    context.read<FavoriteBloc>().add(LoadFavorites(showLoading: showLoading));
    final profileId = _effectiveProfileId;
    if (profileId != null) {
      context.read<HotelBloc>().add(FetchHotels(profileId: profileId));
    }
  }

  Future<void> _onRefresh() async {
    _loadAllFavorites(showLoading: false);
  }

  void _removeWithUndo(Object target) {
    final l10n = AppLocalizations.of(context)!;
    final favBloc = context.read<FavoriteBloc>();
    favBloc.add(ToggleFavorite(target));

    if (target is HotelModel && _effectiveProfileId != null) {
      context.read<HotelBloc>().add(FetchHotels(profileId: _effectiveProfileId));
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(l10n.removeFromFavorites),
          action: SnackBarAction(
            label: l10n.cancelAction,
            textColor: AppColors.warmOrange,
            onPressed: () {
              favBloc.add(ToggleFavorite(target));
              if (target is HotelModel && _effectiveProfileId != null) {
                context
                    .read<HotelBloc>()
                    .add(FetchHotels(profileId: _effectiveProfileId));
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: BlocListener<FavoriteBloc, FavoriteState>(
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
          child: BlocBuilder<FavoriteBloc, FavoriteState>(
            builder: (context, favState) {
              final hotelState = context.watch<HotelBloc>().state;
              final loadedHotelsById = <String, HotelModel>{
                if (hotelState is HotelsLoaded)
                  for (final h in hotelState.hotels) h.id: h,
              };

              final allItems = favState.favoriteItems;
              final destinationCount = allItems
                  .where((e) => e.type == FavoriteItemType.destination)
                  .length;
              final restaurantCount = allItems
                  .where((e) => e.type == FavoriteItemType.restaurant)
                  .length;
              final hotelCount = allItems
                  .where((e) => e.type == FavoriteItemType.hotel)
                  .length;

              final visibleItems = allItems.where((item) {
                switch (_selectedFilter) {
                  case _FavoriteFilter.all:
                    return true;
                  case _FavoriteFilter.destination:
                    return item.type == FavoriteItemType.destination;
                  case _FavoriteFilter.restaurant:
                    return item.type == FavoriteItemType.restaurant;
                  case _FavoriteFilter.hotel:
                    return item.type == FavoriteItemType.hotel;
                }
              }).toList();

              final isInitialLoading = favState.isLoading && allItems.isEmpty;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          l10n.favourites,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l10n.itemCountLabel(visibleItems.length),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          _buildFilterChip(
                            label: l10n.favoritesAllCount(allItems.length),
                            filter: _FavoriteFilter.all,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: l10n.favoritesDestinationsCount(
                              destinationCount,
                            ),
                            filter: _FavoriteFilter.destination,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: l10n.favoritesRestaurantsCount(
                              restaurantCount,
                            ),
                            filter: _FavoriteFilter.restaurant,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: l10n.favoritesHotelsCount(hotelCount),
                            filter: _FavoriteFilter.hotel,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: isInitialLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: _accentColor,
                            ),
                          )
                        : visibleItems.isEmpty
                            ? _buildEmptyState(l10n)
                            : RefreshIndicator(
                                color: _accentColor,
                                onRefresh: _onRefresh,
                                child: ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    4,
                                    24,
                                    110,
                                  ),
                                  itemCount: visibleItems.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final item = visibleItems[index];

                                    if (item.destination != null) {
                                      final dest = item.destination!;
                                      return FavoriteCard.destination(
                                        l10n: l10n,
                                        destination: dest,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  DestinationDetailPage(
                                                destination: dest,
                                              ),
                                            ),
                                          );
                                        },
                                        onRemoveFavorite: () =>
                                            _removeWithUndo(dest),
                                      );
                                    }

                                    if (item.restaurant != null) {
                                      final resto = item.restaurant!;
                                      return FavoriteCard.restaurant(
                                        restaurant: resto,
                                        l10n: l10n,
                                        languageCode: langCode,
                                        rating: item.rating,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  RestaurantDetailPage(
                                                restaurant: resto,
                                              ),
                                            ),
                                          );
                                        },
                                        onRemoveFavorite: () =>
                                            _removeWithUndo(resto),
                                      );
                                    }

                                    final rawHotel = item.hotel!;
                                    final cachedHotel =
                                        loadedHotelsById[rawHotel.id];
                                    final hotel = rawHotel.imageUrls.isNotEmpty
                                        ? rawHotel
                                        : (cachedHotel ?? rawHotel);

                                    return FavoriteCard.hotel(
                                      hotel: hotel,
                                      l10n: l10n,
                                      languageCode: langCode,
                                      rating: item.rating,
                                      onTap: () async {
                                        if (widget.onHotelTap != null) {
                                          widget.onHotelTap!(hotel);
                                          return;
                                        }
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => HotelDetailScreen(
                                              hotelId: hotel.id,
                                              profileId: _effectiveProfileId,
                                              initialHotel: hotel,
                                            ),
                                          ),
                                        );
                                        if (mounted) {
                                          _loadAllFavorites(showLoading: false);
                                        }
                                      },
                                      onRemoveFavorite: () =>
                                          _removeWithUndo(hotel),
                                    );
                                  },
                                ),
                              ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required _FavoriteFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: _accentColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: isSelected ? AppColors.white : _textDark,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? _accentColor : AppColors.softBorder,
        ),
      ),
      onSelected: (_) => setState(() => _selectedFilter = filter),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return RefreshIndicator(
      color: _accentColor,
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 150),
          Icon(
            Icons.favorite_border_rounded,
            size: 54,
            color: AppColors.mutedText,
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              l10n.noFavoritesTitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.landingInk,
              ),
            ),
          ),
          SizedBox(height: 4),
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.noFavoritesHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}