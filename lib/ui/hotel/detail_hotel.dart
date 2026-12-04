import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/services/osm_routing_service.dart';
import 'package:arabic_tour/core/services/rating_service.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/rating_section.dart';
import 'package:arabic_tour/data/models/hotel_menu_item_models.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HotelDetailScreen extends StatefulWidget {
  final String hotelId;
  final String? profileId;
  final HotelModel? initialHotel;
  final Widget Function({
    required LatLng destination,
    required String destinationTitle,
    String? destinationSubtitle,
  })?
  mapsBuilder;

  const HotelDetailScreen({
    super.key,
    required this.hotelId,
    this.profileId,
    this.initialHotel,
    this.mapsBuilder,
  });

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  static const Color _bgColor = Color(0xFFF6F7F4);
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _darkButton = Color(0xFF112119);
  static const Color _softIconBg = Color(0xFFE7EFE9);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  late final PageController _pageController;
  int _currentPhotoIndex = 0;
  bool _isAboutExpanded = false;
  bool _historyRecorded = false;
  List<HotelMenuItemModel> _cachedMenuItems = const [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<HotelBloc>().add(
      FetchHotelDetail(widget.hotelId, profileId: widget.profileId),
    );
    final initialHotel = widget.initialHotel;
    if (initialHotel != null) _recordHistory(initialHotel);
  }

  void _recordHistory(HotelModel hotel) {
    if (_historyRecorded) return;
    _historyRecorded = true;
    unawaited(_saveHistory(hotel));
  }

  Future<void> _saveHistory(HotelModel hotel) async {
    try {
      final lang = context.read<LanguageBloc>().state.locale.languageCode;
      await AppHistoryService.recordVisit(
        targetType: 'hotel',
        targetId: hotel.id,
        title: hotel.getName(lang),
      );
    } catch (error) {
      debugPrint('RECORD HOTEL HISTORY ERROR: $error');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  LatLng? _resolveCoordinates(HotelModel hotel) {
    if (hotel.latitude != null && hotel.longitude != null) {
      return LatLng(hotel.latitude!, hotel.longitude!);
    }

    final navUrl = hotel.navigationUrl;
    if (navUrl == null || navUrl.trim().isEmpty) return null;

    final osmMatch = RegExp(
      r'mlat=(-?\d+(?:\.\d+)?)&mlon=(-?\d+(?:\.\d+)?)',
    ).firstMatch(navUrl);
    if (osmMatch != null) {
      final lat = double.tryParse(osmMatch.group(1)!);
      final lng = double.tryParse(osmMatch.group(2)!);
      if (lat != null && lng != null) return LatLng(lat, lng);
    }

    final atMatch = RegExp(
      r'@(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)',
    ).firstMatch(navUrl);
    if (atMatch != null) {
      final lat = double.tryParse(atMatch.group(1)!);
      final lng = double.tryParse(atMatch.group(2)!);
      if (lat != null && lng != null) return LatLng(lat, lng);
    }

    final queryMatch = RegExp(
      r'[?&](?:q|destination|ll)=(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)',
    ).firstMatch(navUrl);
    if (queryMatch != null) {
      final lat = double.tryParse(queryMatch.group(1)!);
      final lng = double.tryParse(queryMatch.group(2)!);
      if (lat != null && lng != null) return LatLng(lat, lng);
    }

    return null;
  }

  void _openDirections(
    BuildContext context,
    HotelModel hotel,
    String lang,
    AppLocalizations l10n,
  ) {
    final hotelName = hotel.getName(lang);
    final destination = _resolveCoordinates(hotel);

    if (destination == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.hotelCoordinatesUnavailable)),
        );
      return;
    }

    final subtitle = [
      if (hotel.address != null && hotel.address!.trim().isNotEmpty)
        hotel.address!.trim(),
      if (hotel.city.trim().isNotEmpty) hotel.city.trim(),
    ].join(', ');

    if (widget.mapsBuilder != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => widget.mapsBuilder!(
            destination: destination,
            destinationTitle: hotelName,
            destinationSubtitle: subtitle,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _HotelOsmDirectionsPage(
          destination: destination,
          destinationTitle: hotelName,
          destinationSubtitle: subtitle,
        ),
      ),
    );
  }

  void _shareHotel(
    BuildContext context,
    HotelModel hotel,
    String lang,
    AppLocalizations l10n,
  ) {
    final name = hotel.getName(lang);
    final location = [
      hotel.city,
      hotel.country,
    ].where((e) => e.isNotEmpty).join(', ');
    final shareText = location.isNotEmpty ? '$name - $location' : name;
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.hotelShareCopied(name))));
  }

  void _showAllMenuSheet(
    BuildContext context,
    HotelModel hotel,
    List<HotelMenuItemModel> menuItems,
    String lang,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6DDD8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${l10n.restaurantMenuTitle} · ${hotel.getName(lang)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: menuItems.isEmpty
                        ? Center(
                            child: Text(
                              l10n.hotelMenuEmpty,
                              style: const TextStyle(color: _textMuted),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: menuItems.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 16),
                            itemBuilder: (_, index) {
                              final item = menuItems[index];
                              final desc = item.getDescription(lang);
                              final hasPrice = item.price > 0;
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child:
                                          item.imageUrl != null &&
                                              item.imageUrl!.trim().isNotEmpty
                                          ? Image.network(
                                              item.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  _PlaceholderMediaBox(
                                                    index: index,
                                                  ),
                                            )
                                          : _PlaceholderMediaBox(index: index),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.getName(lang),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _textDark,
                                          ),
                                        ),
                                        if (desc != null &&
                                            desc.trim().isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            desc,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: _textMuted,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Text(
                                          hasPrice
                                              ? CurrencyHelper.formatRupiah(
                                                  item.price,
                                                )
                                              : l10n.halalBreakfastMenuLabel,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: _primaryGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = context
        .watch<LanguageBloc>()
        .state
        .locale
        .languageCode
        .toLowerCase();

    return Scaffold(
      backgroundColor: _bgColor,
      body: BlocConsumer<HotelBloc, HotelState>(
        listener: (context, state) {
          if (state is HotelDetailLoaded) {
            _cachedMenuItems = state.menuItems;
            _recordHistory(state.hotel);
          }
        },
        builder: (context, state) {
          if (state is HotelLoading && widget.initialHotel == null) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryGreen),
            );
          }

          if (state is HotelError && widget.initialHotel == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 44,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppErrorMessage.from(state.error, l10n),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _textDark),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        context.read<HotelBloc>().add(
                          FetchHotelDetail(
                            widget.hotelId,
                            profileId: widget.profileId,
                          ),
                        );
                      },
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final HotelModel? hotel = state is HotelDetailLoaded
              ? state.hotel
              : widget.initialHotel;

          if (hotel == null) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryGreen),
            );
          }

          final List<HotelMenuItemModel> menuItems = state is HotelDetailLoaded
              ? state.menuItems
              : _cachedMenuItems;

          final images = hotel.imageUrls;
          final totalPhotos = images.isNotEmpty ? images.length : 1;
          final hotelName = hotel.getName(lang);
          final categoryText = hotel.getCategory(lang);
          final descriptionText = hotel.getDescription(lang);
          final halalDesc =
              hotel.getHalalBreakfastDesc(lang) ??
              (hotel.halalBreakfast
                  ? l10n.certifiedHalalBuffetAvailable
                  : l10n.halalBreakfastInfoUnavailable);
          final familyDesc =
              hotel.getFamilyRoomDesc(lang) ??
              (hotel.familyRoomAvailable
                  ? l10n.connectingRoomsForFamilies
                  : l10n.familyRoomInfoUnavailable);
          final prayerText =
              hotel.prayerFacilities != null &&
                  hotel.prayerFacilities!.trim().isNotEmpty
              ? hotel.prayerFacilities!.trim()
              : l10n.prayerRoomAvailable;
          final qiblaText = hotel.qiblaDirectionDeg != null
              ? l10n.qiblaWithDegree(hotel.qiblaDirectionDeg!.round())
              : l10n.qiblaDirectionTitle;
          final addressText = [
            if (hotel.address != null && hotel.address!.trim().isNotEmpty)
              hotel.address!.trim(),
            if (hotel.city.trim().isNotEmpty) hotel.city.trim(),
            if (hotel.province != null && hotel.province!.trim().isNotEmpty)
              hotel.province!.trim(),
          ].join(', ');

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 310,
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: totalPhotos,
                              onPageChanged: (index) {
                                setState(() => _currentPhotoIndex = index);
                              },
                              itemBuilder: (_, index) {
                                if (images.isNotEmpty) {
                                  return Image.network(
                                    images[index],
                                    width: double.infinity,
                                    height: 310,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const _HeroFallbackBanner(),
                                  );
                                }
                                return const _HeroFallbackBanner();
                              },
                            ),

                            Positioned(
                              top: MediaQuery.of(context).padding.top + 10,
                              left: 16,
                              right: 16,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _CircleOverlayButton(
                                    icon: Icons.arrow_back,
                                    onTap: () =>
                                        Navigator.of(context).maybePop(),
                                  ),
                                  Row(
                                    children: [
                                      _CircleOverlayButton(
                                        icon: Icons.share_outlined,
                                        onTap: () => _shareHotel(
                                          context,
                                          hotel,
                                          lang,
                                          l10n,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      _CircleOverlayButton(
                                        icon: hotel.isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        iconColor: hotel.isFavorite
                                            ? const Color(0xFFE03E3E)
                                            : Colors.white,
                                        onTap: () {
                                          context.read<HotelBloc>().add(
                                            ToggleHotelFavorite(
                                              hotelId: hotel.id,
                                              currentlyFavorite:
                                                  hotel.isFavorite,
                                              profileId: widget.profileId,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            Positioned(
                              left: 20,
                              bottom: 26,
                              child: Row(
                                children: List.generate(totalPhotos, (idx) {
                                  final isActive = idx == _currentPhotoIndex;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.only(right: 6),
                                    width: isActive ? 18 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  );
                                }),
                              ),
                            ),

                            Positioned(
                              right: 16,
                              bottom: 24,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${_currentPhotoIndex + 1}/$totalPhotos',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Transform.translate(
                        offset: const Offset(0, -16),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: _bgColor,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      hotelName,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: _textDark,
                                        letterSpacing: -0.5,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  if (hotel.priceRange != null &&
                                      hotel.priceRange!.trim().isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _primaryGreen,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        hotel.priceRange!.trim(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),

                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: _textMuted,
                                  ),
                                  Text(
                                    '${hotel.city}, ${hotel.country}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: _textMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: Color(0xFFF2B01E),
                                  ),
                                  Text(
                                    '${hotel.ratingAvg.toStringAsFixed(1)} (${hotel.reviewCount})',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _textDark,
                                    ),
                                  ),
                                  if (categoryText != null &&
                                      categoryText.trim().isNotEmpty) ...[
                                    const Text(
                                      '·',
                                      style: TextStyle(color: _textMuted),
                                    ),
                                    Text(
                                      categoryText.trim(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 22),

                              Text(
                                l10n.muslimFriendlySectionTitle,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Expanded(
                                    child: _FacilityCard(
                                      icon: Icons.coffee_outlined,
                                      title: l10n.halalBreakfast,
                                      subtitle: halalDesc,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _FacilityCard(
                                      icon: Icons.family_restroom_outlined,
                                      title: l10n.familyRoomsTitle,
                                      subtitle: familyDesc,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _FacilityCard(
                                      icon: Icons.mosque_outlined,
                                      title: l10n.prayerFacilitiesTitle,
                                      subtitle: prayerText,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _FacilityCard(
                                      icon: Icons.explore_outlined,
                                      title: qiblaText,
                                      subtitle: l10n.qiblaArrowInEveryRoom,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),

                              Text(
                                l10n.aboutSectionTitle,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                descriptionText != null &&
                                        descriptionText.trim().isNotEmpty
                                    ? descriptionText.trim()
                                    : l10n.hotelDefaultDescription,
                                maxLines: _isAboutExpanded ? null : 3,
                                overflow: _isAboutExpanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _textMuted,
                                  height: 1.45,
                                ),
                              ),
                              if (descriptionText != null &&
                                  descriptionText.trim().length > 110) ...[
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    setState(
                                      () =>
                                          _isAboutExpanded = !_isAboutExpanded,
                                    );
                                  },
                                  child: Text(
                                    _isAboutExpanded
                                        ? l10n.showLess
                                        : l10n.readMore,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _textDark,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              RatingSectionCard(
                                target: RatingTarget.hotel,
                                targetId: hotel.id,
                                itemName: hotelName,
                                initialRatingAvg: hotel.ratingAvg,
                                initialReviewCount: hotel.reviewCount,
                                onRatingUpdated: (_) {
                                  context.read<HotelBloc>().add(
                                    FetchHotelDetail(
                                      widget.hotelId,
                                      profileId: widget.profileId,
                                    ),
                                  );
                                },
                              ),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.restaurantMenuTitle,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: _textDark,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  if (menuItems.isNotEmpty)
                                    GestureDetector(
                                      onTap: () => _showAllMenuSheet(
                                        context,
                                        hotel,
                                        menuItems,
                                        lang,
                                        l10n,
                                      ),
                                      child: Text(
                                        l10n.seeAll,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: _textMuted,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              if (state is HotelLoading && menuItems.isEmpty)
                                const SizedBox(
                                  height: 120,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: _primaryGreen,
                                    ),
                                  ),
                                )
                              else if (menuItems.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    l10n.hotelMenuEmpty,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: _textMuted,
                                    ),
                                  ),
                                )
                              else
                                SizedBox(
                                  height: 162,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: menuItems.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (_, index) {
                                      final item = menuItems[index];
                                      return _MenuPreviewCard(
                                        item: item,
                                        lang: lang,
                                        index: index,
                                        l10n: l10n,
                                        onTap: () => _showAllMenuSheet(
                                          context,
                                          hotel,
                                          menuItems,
                                          lang,
                                          l10n,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              const SizedBox(height: 18),

                              Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => _openDirections(
                                    context,
                                    hotel,
                                    lang,
                                    l10n,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: const BoxDecoration(
                                            color: _softIconBg,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.location_on_outlined,
                                            size: 20,
                                            color: _primaryGreen,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                addressText.isNotEmpty
                                                    ? addressText
                                                    : hotel.city,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: _textMuted,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                l10n.viewRouteOnMap,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: _textDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: _textMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                padding: EdgeInsets.fromLTRB(
                  18,
                  10,
                  18,
                  MediaQuery.of(context).padding.bottom + 14,
                ),
                color: _bgColor,
                child: PrimaryButton(
                  text: l10n.getDirections,
                  icon: Icons.directions_outlined,
                  backgroundColor: _darkButton,
                  textColor: Colors.white,
                  borderRadius: 999,
                  onPressed: () => _openDirections(context, hotel, lang, l10n),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HotelOsmDirectionsPage extends StatefulWidget {
  final LatLng destination;
  final String destinationTitle;
  final String destinationSubtitle;

  const _HotelOsmDirectionsPage({
    required this.destination,
    required this.destinationTitle,
    required this.destinationSubtitle,
  });

  @override
  State<_HotelOsmDirectionsPage> createState() =>
      _HotelOsmDirectionsPageState();
}

class _HotelOsmDirectionsPageState extends State<_HotelOsmDirectionsPage> {
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _softIconBg = Color(0xFFE7EFE9);
  static const Color _altRouteColor = Color(0xFF90A4AE);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSubscription;

  LatLng? _origin;
  List<OsmRouteOption> _routes = const [];
  int _selectedRouteIndex = 0;
  bool _isLoadingRoute = true;
  bool _isLiveTracking = false;
  String? _routeError;

  @override
  void initState() {
    super.initState();
    _initOriginAndFetchRoutes();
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

  Future<bool> _ensureLocationPermission() async {
    final l10n = AppLocalizations.of(context)!;
    if (!await Geolocator.isLocationServiceEnabled()) {
      _snack(l10n.gpsServiceDisabled);
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack(l10n.locationPermissionNotGranted);
      return false;
    }
    return true;
  }

  Future<void> _initOriginAndFetchRoutes() async {
    setState(() {
      _isLoadingRoute = true;
      _routeError = null;
    });

    final mapsBloc = context.read<MapsBloc>();
    final currentState = mapsBloc.state;

    if (currentState is MapsLoadSuccess) {
      await _fetchOsmRoutes(currentState.userLocation);
      return;
    }

    mapsBloc.add(const LoadMapsData());
    try {
      final resolvedState = await mapsBloc.stream
          .firstWhere((s) => s is MapsLoadSuccess || s is MapsLoadFailure)
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;
      if (resolvedState is MapsLoadSuccess) {
        await _fetchOsmRoutes(resolvedState.userLocation);
      } else if (resolvedState is MapsLoadFailure) {
        setState(() {
          _isLoadingRoute = false;
          _routeError = resolvedState.errorMessage;
        });
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _isLoadingRoute = false;
        _routeError = l10n.currentLocationError;
      });
    }
  }

  Future<void> _fetchOsmRoutes(LatLng origin) async {
    try {
      final routes = await OsmRoutingService.getRoutes(
        origin: origin,
        destination: widget.destination,
      );

      if (!mounted) return;
      setState(() {
        _origin = origin;
        _routes = routes;
        _selectedRouteIndex = 0;
        _isLoadingRoute = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fitCameraToRoute();
      });
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _origin = origin;
        _isLoadingRoute = false;
        _routeError = l10n.osmRouteLoadError(e.toString());
      });
    }
  }

  Future<void> _startTracking() async {
    if (_isLoadingRoute || _routes.isEmpty) return;
    if (!await _ensureLocationPermission() || !mounted) return;

    setState(() => _isLiveTracking = true);
    if (_origin != null) {
      _mapController.move(_origin!, 17.0);
    }

    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen(
      (Position pos) async {
        if (!mounted || !_isLiveTracking) return;
        final current = LatLng(pos.latitude, pos.longitude);

        setState(() => _origin = current);
        _mapController.move(current, 17.0);

        final routes = await OsmRoutingService.getRoutes(
          origin: current,
          destination: widget.destination,
        );
        if (!mounted || !_isLiveTracking) return;
        if (routes.isNotEmpty) {
          setState(() {
            _routes = routes;
            if (_selectedRouteIndex >= routes.length) {
              _selectedRouteIndex = 0;
            }
          });
        }
      },
      onError: (_) {
        if (mounted) _stopTracking();
      },
    );
  }

  void _stopTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    if (!mounted) return;
    setState(() => _isLiveTracking = false);
    _fitCameraToRoute();
  }

  void _fitCameraToRoute() {
    final points = <LatLng>[
      if (_origin != null) _origin!,
      widget.destination,
      if (_routes.isNotEmpty) ..._routes[_selectedRouteIndex].points,
    ];
    if (points.length < 2) return;

    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(48, 110, 48, 270),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeRoute = _routes.isNotEmpty
        ? _routes[_selectedRouteIndex]
        : null;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.destination,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.arabic_tour',
              ),
              if (_routes.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    for (int i = 0; i < _routes.length; i++)
                      if (i != _selectedRouteIndex)
                        Polyline(
                          points: _routes[i].points,
                          strokeWidth: 4.5,
                          color: _altRouteColor,
                        ),
                    Polyline(
                      points: _routes[_selectedRouteIndex].points,
                      strokeWidth: 6.0,
                      color: _primaryGreen,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (_origin != null)
                    Marker(
                      point: _origin!,
                      width: 38,
                      height: 38,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _isLiveTracking
                              ? _primaryGreen
                              : Colors.blue.shade600,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isLiveTracking
                              ? Icons.navigation_rounded
                              : Icons.my_location,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  Marker(
                    point: widget.destination,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.hotel_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Top Back + Destination Title Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 42,
                      height: 42,
                      child: Icon(Icons.arrow_back, color: _textDark, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.destinationTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                        if (widget.destinationSubtitle.isNotEmpty)
                          Text(
                            widget.destinationSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Route Summary Card + Start Tracking CTA
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _isLoadingRoute
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: _primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          l10n.findingBestRoute,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _textDark,
                          ),
                        ),
                      ],
                    )
                  : _routeError != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _routeError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _initOriginAndFetchRoutes,
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (activeRoute != null)
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _isLiveTracking
                                      ? _primaryGreen
                                      : _softIconBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _isLiveTracking
                                      ? Icons.navigation_rounded
                                      : Icons.directions_car_filled_rounded,
                                  color: _isLiveTracking
                                      ? Colors.white
                                      : _primaryGreen,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          activeRoute.formattedDuration,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: _textDark,
                                          ),
                                        ),
                                        if (_isLiveTracking) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _softIconBg,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              AppLocalizations.of(context)!.liveTracking,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _primaryGreen,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      l10n.distanceLabel(
                                        activeRoute.formattedDistance,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.centerRouteTooltip,
                                onPressed: _fitCameraToRoute,
                                icon: const Icon(
                                  Icons.center_focus_strong_rounded,
                                  color: _primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        if (_routes.length > 1) ...[
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(_routes.length, (i) {
                                final route = _routes[i];
                                final selected = i == _selectedRouteIndex;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    selected: selected,
                                    showCheckmark: false,
                                    selectedColor: _primaryGreen,
                                    backgroundColor: const Color(0xFFF2F4F2),
                                    label: Text(
                                      l10n.routeOptionLabel(
                                        i + 1,
                                        route.formattedDuration,
                                        route.formattedDistance,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : _textDark,
                                      ),
                                    ),
                                    onSelected: (_) {
                                      setState(() => _selectedRouteIndex = i);
                                      if (!_isLiveTracking) {
                                        _fitCameraToRoute();
                                      }
                                    },
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                        if (activeRoute != null) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isLiveTracking
                                  ? _stopTracking
                                  : _startTracking,
                              style: FilledButton.styleFrom(
                                backgroundColor: _isLiveTracking
                                    ? AppColors.error
                                    : _primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: Icon(
                                _isLiveTracking
                                    ? Icons.stop_circle_outlined
                                    : Icons.navigation_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _isLiveTracking
                                    ? AppLocalizations.of(context)!.stopTracking
                                    : AppLocalizations.of(context)!.startTracking,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _CircleOverlayButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.28),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}

class _HeroFallbackBanner extends StatelessWidget {
  const _HeroFallbackBanner();

  static const Color _darkOliveHeader = Color(0xFF3E5243);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 310,
      color: _darkOliveHeader,
      alignment: Alignment.center,
      child: const Icon(
        Icons.apartment_rounded,
        size: 64,
        color: Colors.white54,
      ),
    );
  }
}

class _PlaceholderMediaBox extends StatelessWidget {
  final int index;

  const _PlaceholderMediaBox({this.index = 0});

  @override
  Widget build(BuildContext context) {
    final palette = [
      [const Color(0xFFCCA57D), const Color(0xFFE7D0B5)],
      [const Color(0xFF3E5243), const Color(0xFF8EA192)],
      [const Color(0xFF3A5A6B), const Color(0xFF8AA5B2)],
    ];
    final colors = palette[index % palette.length];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu_rounded,
        color: Colors.white70,
        size: 26,
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FacilityCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _softIconBg = Color(0xFFE7EFE9);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: _softIconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: _primaryGreen),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: _textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuPreviewCard extends StatelessWidget {
  final HotelMenuItemModel item;
  final String lang;
  final int index;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  const _MenuPreviewCard({
    required this.item,
    required this.lang,
    required this.index,
    required this.l10n,
    this.onTap,
  });

  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  Widget build(BuildContext context) {
    final desc = item.getDescription(lang);
    final subtitleText = item.price > 0
        ? CurrencyHelper.formatRupiah(item.price)
        : (desc != null && desc.trim().isNotEmpty
              ? desc.trim()
              : l10n.halalBreakfast);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 142,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 92,
                  child:
                      item.imageUrl != null && item.imageUrl!.trim().isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _PlaceholderMediaBox(index: index),
                        )
                      : _PlaceholderMediaBox(index: index),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.getName(lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
