import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/favorite/favorite_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HotelsHomeScreen extends StatefulWidget {
  final String? profileId;
  final void Function(HotelModel hotel)? onHotelTap;
  final VoidCallback? onMapViewTap;
  final VoidCallback? onFavoritePageTap;
  final bool navigateToFavoriteOnLike;

  const HotelsHomeScreen({
    super.key,
    this.profileId,
    this.onHotelTap,
    this.onMapViewTap,
    this.onFavoritePageTap,
    this.navigateToFavoriteOnLike = false,
  });

  @override
  State<HotelsHomeScreen> createState() => _HotelsHomeScreenState();
}

class _HotelsHomeScreenState extends State<HotelsHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _halalBreakfastOnly = false;
  bool _familyRoomOnly = false;
  bool _prayerFacilitiesOnly = false;
  HotelSortOption _sortOption = HotelSortOption.featuredFirst;

  static const Color _bgColor = Color(0xFFF6F7F4);
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  bool get _hasActiveFilters =>
      _halalBreakfastOnly || _familyRoomOnly || _prayerFacilitiesOnly;

  @override
  void initState() {
    super.initState();
    context.read<HotelBloc>().add(
          FetchHotels(
            profileId: widget.profileId,
            sortOption: _sortOption,
          ),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearchAndFilter() {
    context.read<HotelBloc>().add(
          SearchAndFilterHotels(
            profileId: widget.profileId,
            searchQuery: _searchController.text.trim(),
            halalBreakfastOnly: _halalBreakfastOnly ? true : null,
            familyRoomOnly: _familyRoomOnly ? true : null,
            prayerFacilitiesOnly: _prayerFacilitiesOnly ? true : null,
            sortOption: _sortOption,
          ),
        );
  }

  void _handleFavoriteTap(HotelModel hotel) {
    context.read<HotelBloc>().add(
          ToggleHotelFavorite(
            hotelId: hotel.id,
            currentlyFavorite: hotel.isFavorite,
            profileId: widget.profileId,
          ),
        );

    if (widget.navigateToFavoriteOnLike && !hotel.isFavorite) {
      if (widget.onFavoritePageTap != null) {
        widget.onFavoritePageTap!();
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FavoritePage()),
        );
      }
    }
  }

  Future<void> _openFilterSheet(AppLocalizations l10n) async {
    bool tempHalal = _halalBreakfastOnly;
    bool tempFamily = _familyRoomOnly;
    bool tempPrayer = _prayerFacilitiesOnly;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.muslimFriendlyFilters,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            tempHalal = false;
                            tempFamily = false;
                            tempPrayer = false;
                          });
                        },
                        child: Text(
                          l10n.reset,
                          style: const TextStyle(color: _primaryGreen),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: _primaryGreen,
                    title: Text(l10n.halalBreakfast),
                    value: tempHalal,
                    onChanged: (v) => setModalState(() => tempHalal = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: _primaryGreen,
                    title: Text(l10n.prayerRoom),
                    value: tempPrayer,
                    onChanged: (v) => setModalState(() => tempPrayer = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: _primaryGreen,
                    title: Text(l10n.familyRoom),
                    value: tempFamily,
                    onChanged: (v) => setModalState(() => tempFamily = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _halalBreakfastOnly = tempHalal;
                          _familyRoomOnly = tempFamily;
                          _prayerFacilitiesOnly = tempPrayer;
                        });
                        Navigator.pop(sheetContext);
                        _applySearchAndFilter();
                      },
                      child: Text(
                        l10n.applyFilters,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _sortLabel(HotelSortOption option, AppLocalizations l10n) {
    switch (option) {
      case HotelSortOption.featuredFirst:
        return l10n.sortFeaturedFirst;
      case HotelSortOption.highestRating:
        return l10n.sortHighestRating;
      case HotelSortOption.newest:
        return l10n.sortNewestFirst;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = l10n.localeName;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: BlocConsumer<HotelBloc, HotelState>(
          listener: (context, state) {
            if (state is HotelError) {
              final msg = AppErrorMessage.from(state.error, l10n);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            }
          },
          builder: (context, state) {
            final hotels = state is HotelsLoaded ? state.hotels : <HotelModel>[];

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.hotelsTitle,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.hotelsSubtitle,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.onFavoritePageTap != null) ...[
                          Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 1,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: widget.onFavoritePageTap,
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.favorite_border,
                                  color: _textDark,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 1,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: widget.onMapViewTap,
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.map_outlined,
                                color: _textDark,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _applySearchAndFilter(),
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  _applySearchAndFilter();
                                } else {
                                  setState(() {});
                                }
                              },
                              decoration: InputDecoration(
                                hintText: l10n.searchHotelOrCity,
                                hintStyle: const TextStyle(
                                  color: _textMuted,
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: _textMuted,
                                  size: 20,
                                ),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          size: 18,
                                          color: _textMuted,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                          _applySearchAndFilter();
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _openFilterSheet(l10n),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _primaryGreen,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.tune,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            if (_hasActiveFilters)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0A82E),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _bgColor,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state is HotelLoading
                              ? '...'
                              : l10n.hotelsAvailableCount(hotels.length),
                          style: const TextStyle(
                            fontSize: 13,
                            color: _textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        PopupMenuButton<HotelSortOption>(
                          initialValue: _sortOption,
                          onSelected: (option) {
                            setState(() => _sortOption = option);
                            _applySearchAndFilter();
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: HotelSortOption.featuredFirst,
                              child: Text(l10n.sortFeaturedFirst),
                            ),
                            PopupMenuItem(
                              value: HotelSortOption.highestRating,
                              child: Text(l10n.sortHighestRating),
                            ),
                            PopupMenuItem(
                              value: HotelSortOption.newest,
                              child: Text(l10n.sortNewestFirst),
                            ),
                          ],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _sortLabel(_sortOption, l10n),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                                color: _textDark,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state is HotelLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(color: _primaryGreen),
                    ),
                  )
                else if (state is HotelError && hotels.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 42,
                            color: _textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppErrorMessage.from(state.error, l10n),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _textMuted),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _applySearchAndFilter,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (hotels.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.hotel_outlined,
                              size: 44,
                              color: _textMuted,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.noHotelsFound,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.tryAdjustingSearchOrFilter,
                              style: const TextStyle(color: _textMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: hotels.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final hotel = hotels[index];
                        return _HotelCard(
                          hotel: hotel,
                          l10n: l10n,
                          languageCode: languageCode,
                          index: index,
                          onTap: () => widget.onHotelTap?.call(hotel),
                          onFavoriteTap: () => _handleFavoriteTap(hotel),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  final HotelModel hotel;
  final AppLocalizations l10n;
  final String languageCode;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  const _HotelCard({
    required this.hotel,
    required this.l10n,
    required this.languageCode,
    required this.index,
    this.onTap,
    this.onFavoriteTap,
  });

  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  bool get _hasPrayerRoom =>
      hotel.prayerFacilities != null &&
      hotel.prayerFacilities!.trim().isNotEmpty;

  String get _locationLabel {
    final city = hotel.city.trim();
    final province = hotel.province?.trim();
    if (city.isNotEmpty && province != null && province.isNotEmpty) {
      return '$city, $province';
    }
    return city.isNotEmpty ? city : (province ?? hotel.country);
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = hotel.imageUrls.isNotEmpty;
    final primaryImage = hasImages ? hotel.imageUrls.first : null;
    final photoCount = hotel.imageUrls.length;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 175,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: primaryImage != null
                        ? Image.network(
                            primaryImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                _FallbackBuildingArt(index: index),
                          )
                        : _FallbackBuildingArt(index: index),
                  ),
                  if (hotel.isFeatured)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.featuredBadge,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onFavoriteTap,
                        child: SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            hotel.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: hotel.isFavorite
                                ? const Color(0xFFE53935)
                                : Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (photoCount > 0)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_camera_outlined,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$photoCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          hotel.getName(languageCode),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF2B01E),
                            size: 18,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            hotel.ratingAvg.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '(${hotel.reviewCount})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: _textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: _textMuted,
                          ),
                        ),
                      ),
                      if (hotel.priceRange != null &&
                          hotel.priceRange!.trim().isNotEmpty)
                        Text(
                          hotel.priceRange!.trim(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (hotel.halalBreakfast)
                        _FeatureChip(
                          icon: Icons.restaurant_menu_outlined,
                          label: l10n.halalBreakfast,
                        ),
                      if (_hasPrayerRoom)
                        _FeatureChip(
                          icon: Icons.mosque_outlined,
                          label: l10n.prayerRoom,
                        ),
                      if (hotel.familyRoomAvailable)
                        _FeatureChip(
                          icon: Icons.family_restroom_outlined,
                          label: l10n.familyRoom,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({
    required this.icon,
    required this.label,
  });

  static const Color _chipBg = Color(0xFFEAF2EC);
  static const Color _chipText = Color(0xFF284839);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _chipBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: _chipText),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _chipText,
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackBuildingArt extends StatelessWidget {
  final int index;

  const _FallbackBuildingArt({required this.index});

  @override
  Widget build(BuildContext context) {
    final isWarm = index.isOdd;
    final topColor = isWarm ? const Color(0xFFE3BE96) : const Color(0xFF264234);
    final bottomColor =
        isWarm ? const Color(0xFFD2A476) : const Color(0xFF4C6B5B);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 34,
              height: 78,
              color: const Color(0xFF182C22),
            ),
            Container(
              width: 145,
              height: 112,
              padding: const EdgeInsets.all(10),
              color: const Color(0xFF212523),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 56,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemBuilder: (_, _) => Container(
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}