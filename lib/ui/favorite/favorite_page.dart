import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/favorite_destination_card.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/destination/destination_detail_page.dart';
import 'package:arabic_tour/ui/hotel/detail_hotel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _FavoriteFilter { all, destination, hotel }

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
  static const Color _bgColor = Color(0xFFEBE5E3);
  static const Color _accentColor = Color(0xFF7A4341);
  static const Color _textDark = Color(0xFF111111);
  static const Color _textMuted = Color(0xFF777777);

  _FavoriteFilter _selectedFilter = _FavoriteFilter.all;

  @override
  void initState() {
    super.initState();
    _loadAllFavorites(showLoading: true);
  }

  void _loadAllFavorites({required bool showLoading}) {
    context.read<FavoriteBloc>().add(LoadFavorites(showLoading: showLoading));
    context.read<HotelBloc>().add(FetchHotels(profileId: widget.profileId));
  }

  Future<void> _onRefresh() async {
    _loadAllFavorites(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final langCode =
        context.watch<LanguageBloc>().state.locale.languageCode.toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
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
            BlocListener<HotelBloc, HotelState>(
              listenWhen: (prev, curr) => curr is HotelError,
              listener: (context, state) {
                if (state is HotelError) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(AppErrorMessage.from(state.error, l10n)),
                      ),
                    );
                }
              },
            ),
          ],
          child: BlocBuilder<FavoriteBloc, FavoriteState>(
            builder: (context, favState) {
              return BlocBuilder<HotelBloc, HotelState>(
                builder: (context, hotelState) {
                  final destinations = favState.favoriteDestinations;
                  final allHotels = hotelState is HotelsLoaded
                      ? hotelState.hotels
                      : const <HotelModel>[];
                  final favoriteHotels =
                      allHotels.where((h) => h.isFavorite).toList();

                  final showDestinations =
                      _selectedFilter == _FavoriteFilter.all ||
                          _selectedFilter == _FavoriteFilter.destination;
                  final showHotels = _selectedFilter == _FavoriteFilter.all ||
                      _selectedFilter == _FavoriteFilter.hotel;

                  final visibleDestinations =
                      showDestinations ? destinations : const [];
                  final visibleHotels =
                      showHotels ? favoriteHotels : const <HotelModel>[];

                  final totalCount =
                      visibleDestinations.length + visibleHotels.length;
                  final isInitialLoading = favState.isLoading &&
                      destinations.isEmpty &&
                      hotelState is HotelLoading &&
                      favoriteHotels.isEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            const Text(
                              'Favorit',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$totalCount item',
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
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            _buildFilterChip(
                              label:
                                  'Semua (${destinations.length + favoriteHotels.length})',
                              filter: _FavoriteFilter.all,
                            ),
                            _buildFilterChip(
                              label: 'Destinasi (${destinations.length})',
                              filter: _FavoriteFilter.destination,
                            ),
                            _buildFilterChip(
                              label: 'Hotel (${favoriteHotels.length})',
                              filter: _FavoriteFilter.hotel,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: isInitialLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: _accentColor,
                                ),
                              )
                            : totalCount == 0
                                ? _buildEmptyState()
                                : RefreshIndicator(
                                    color: _accentColor,
                                    onRefresh: _onRefresh,
                                    child: ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        4,
                                        24,
                                        110,
                                      ),
                                      children: [
                                        if (visibleDestinations.isNotEmpty) ...[
                                          const Padding(
                                            padding: EdgeInsets.only(bottom: 10),
                                            child: Text(
                                              'Destinasi Favorit',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: _textDark,
                                              ),
                                            ),
                                          ),
                                          for (int i = 0;
                                              i < visibleDestinations.length;
                                              i++) ...[
                                            FavoriteDestinationCard(
                                              destination: visibleDestinations[i],
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        DestinationDetailPage(
                                                      destination:
                                                          visibleDestinations[i],
                                                    ),
                                                  ),
                                                );
                                              },
                                              onRemoveFavorite: () {
                                                final dest =
                                                    visibleDestinations[i];
                                                final favBloc =
                                                    context.read<FavoriteBloc>();
                                                favBloc.add(
                                                  ToggleFavorite(dest),
                                                );
                                                ScaffoldMessenger.of(context)
                                                  ..hideCurrentSnackBar()
                                                  ..showSnackBar(
                                                    SnackBar(
                                                      duration: const Duration(
                                                        seconds: 2,
                                                      ),
                                                      content: const Text(
                                                        'Dihapus dari favorit',
                                                      ),
                                                      action: SnackBarAction(
                                                        label: 'Batal',
                                                        textColor: const Color(
                                                          0xFFF9A8A6,
                                                        ),
                                                        onPressed: () {
                                                          favBloc.add(
                                                            ToggleFavorite(dest),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                              },
                                            ),
                                            if (i <
                                                visibleDestinations.length - 1)
                                              const SizedBox(height: 12),
                                          ],
                                        ],
                                        if (visibleDestinations.isNotEmpty &&
                                            visibleHotels.isNotEmpty)
                                          const SizedBox(height: 20),
                                        if (visibleHotels.isNotEmpty) ...[
                                          const Padding(
                                            padding: EdgeInsets.only(bottom: 10),
                                            child: Text(
                                              'Hotel Favorit',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: _textDark,
                                              ),
                                            ),
                                          ),
                                          for (int i = 0;
                                              i < visibleHotels.length;
                                              i++) ...[
                                            _FavoriteHotelCard(
                                              hotel: visibleHotels[i],
                                              languageCode: langCode,
                                              onTap: () {
                                                if (widget.onHotelTap != null) {
                                                  widget.onHotelTap!(
                                                    visibleHotels[i],
                                                  );
                                                  return;
                                                }
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        HotelDetailScreen(
                                                      hotelId:
                                                          visibleHotels[i].id,
                                                      profileId:
                                                          widget.profileId,
                                                      initialHotel:
                                                          visibleHotels[i],
                                                    ),
                                                  ),
                                                );
                                              },
                                              onRemoveFavorite: () {
                                                final hotel = visibleHotels[i];
                                                final hotelBloc =
                                                    context.read<HotelBloc>();
                                                hotelBloc.add(
                                                  ToggleHotelFavorite(
                                                    hotelId: hotel.id,
                                                    currentlyFavorite: true,
                                                    profileId: widget.profileId,
                                                  ),
                                                );
                                                ScaffoldMessenger.of(context)
                                                  ..hideCurrentSnackBar()
                                                  ..showSnackBar(
                                                    SnackBar(
                                                      duration: const Duration(
                                                        seconds: 2,
                                                      ),
                                                      content: const Text(
                                                        'Dihapus dari favorit',
                                                      ),
                                                      action: SnackBarAction(
                                                        label: 'Batal',
                                                        textColor: const Color(
                                                          0xFFF9A8A6,
                                                        ),
                                                        onPressed: () {
                                                          hotelBloc.add(
                                                            ToggleHotelFavorite(
                                                              hotelId: hotel.id,
                                                              currentlyFavorite:
                                                                  false,
                                                              profileId:
                                                                  widget.profileId,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                              },
                                            ),
                                            if (i < visibleHotels.length - 1)
                                              const SizedBox(height: 12),
                                          ],
                                        ],
                                      ],
                                    ),
                                  ),
                      ),
                    ],
                  );
                },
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
        color: isSelected ? Colors.white : _textDark,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? _accentColor : const Color(0xFFD6CEC8),
        ),
      ),
      onSelected: (_) => setState(() => _selectedFilter = filter),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: _accentColor,
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(
            Icons.favorite_border_rounded,
            size: 54,
            color: Color(0xFF9A9A9A),
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              'Belum ada item favorit',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF444444),
              ),
            ),
          ),
          SizedBox(height: 4),
          Center(
            child: Text(
              'Ketuk ikon hati pada destinasi atau hotel untuk menyimpannya',
              style: TextStyle(
                fontSize: 12.5,
                color: _textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteHotelCard extends StatelessWidget {
  final HotelModel hotel;
  final String languageCode;
  final VoidCallback? onTap;
  final VoidCallback? onRemoveFavorite;

  const _FavoriteHotelCard({
    required this.hotel,
    required this.languageCode,
    this.onTap,
    this.onRemoveFavorite,
  });

  static const Color _accentColor = Color(0xFF7A4341);
  static const Color _textDark = Color(0xFF111111);
  static const Color _textMuted = Color(0xFF777777);

  String get _locationText {
    final city = hotel.city.trim();
    final province = hotel.province?.trim();
    if (city.isNotEmpty && province != null && province.isNotEmpty) {
      return '$city, $province';
    }
    return city.isNotEmpty ? city : (province ?? hotel.country);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = hotel.imageUrls.isNotEmpty ? hotel.imageUrls.first : null;
    final category = hotel.getCategory(languageCode)?.trim();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 78,
                  height: 78,
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: const Color(0xFF274435),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.hotel_rounded,
                              color: Colors.white70,
                            ),
                          ),
                        )
                      : Container(
                          color: const Color(0xFF274435),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.hotel_rounded,
                            color: Colors.white70,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (category != null && category.isNotEmpty) ...[
                      Text(
                        category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: _accentColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      hotel.getName(languageCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13.5,
                          color: _textMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            _locationText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: _textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (hotel.priceRange != null &&
                        hotel.priceRange!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        hotel.priceRange!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemoveFavorite,
                icon: const Icon(
                  Icons.favorite,
                  color: Color(0xFFE53935),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}