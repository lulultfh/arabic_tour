import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/bottom_sheet.dart';
import 'package:arabic_tour/core/widget/category_chip.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/pagination.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/hotel/detail_hotel.dart';
import 'package:arabic_tour/ui/hotel/form_hotel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _HotelAdminAction {
  edit,
  viewDetail,
  toggleVisibility,
  toggleFeatured,
  delete,
}

enum _HotelVisibilityFilter {
  all,
  active,
  hidden,
}

class ManageHotelsScreen extends StatefulWidget {
  final void Function(HotelModel? existingHotel)? onOpenHotelForm;
  final void Function(HotelModel hotel)? onHotelTap;

  const ManageHotelsScreen({
    super.key,
    this.onOpenHotelForm,
    this.onHotelTap,
  });

  @override
  State<ManageHotelsScreen> createState() => _ManageHotelsScreenState();
}

class _ManageHotelsScreenState extends State<ManageHotelsScreen> {
  static const Color _bgColor = Color(0xFFF6F7F4);
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _textMuted = Color(0xFF6B726E);

  final TextEditingController _searchController = TextEditingController();
  _HotelVisibilityFilter _visibilityFilter = _HotelVisibilityFilter.all;
  List<HotelModel> _cachedHotels = [];

  @override
  void initState() {
    super.initState();
    final currentState = context.read<HotelBloc>().state;
    if (currentState is HotelsLoaded) {
      _cachedHotels = currentState.hotels;
    }
    context.read<HotelBloc>().add(const FetchHotels(includeInactive: true));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HotelModel> _filterHotels(
    List<HotelModel> hotels,
    String languageCode,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    return hotels.where((hotel) {
      final matchesVisibility = switch (_visibilityFilter) {
        _HotelVisibilityFilter.all => true,
        _HotelVisibilityFilter.active => hotel.isActive,
        _HotelVisibilityFilter.hidden => !hotel.isActive,
      };
      if (!matchesVisibility) return false;

      if (query.isEmpty) return true;

      final name = hotel.getName(languageCode).toLowerCase();
      final city = hotel.city.toLowerCase();
      final province = (hotel.province ?? '').toLowerCase();
      return name.contains(query) ||
          city.contains(query) ||
          province.contains(query);
    }).toList();
  }

  void _openHotelForm(HotelModel? existingHotel) {
    if (widget.onOpenHotelForm != null) {
      widget.onOpenHotelForm!(existingHotel);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelFormScreen(existingHotel: existingHotel),
      ),
    );
  }

  void _openHotelDetail(HotelModel hotel) {
    if (widget.onHotelTap != null) {
      widget.onHotelTap!(hotel);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelDetailScreen(hotelId: hotel.id),
      ),
    );
  }

  Future<void> _onMoreOptionsTap(
    BuildContext context,
    HotelModel hotel,
    String languageCode,
    int index,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final hotelName = hotel.getName(languageCode);
    final pricePart =
        (hotel.priceRange != null && hotel.priceRange!.trim().isNotEmpty)
            ? ' · ${hotel.priceRange!.trim()}'
            : '';
    final statusPart = hotel.isActive ? l10n.active : l10n.hidden;

    final selected = await AppActionBottomSheet.show<_HotelAdminAction>(
      context,
      headerLeading: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 58,
          height: 58,
          child: hotel.imageUrls.isNotEmpty
              ? Image.network(
                  hotel.imageUrls.first,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _MiniHotelThumb(index: index),
                )
              : _MiniHotelThumb(index: index),
        ),
      ),
      title: hotelName,
      subtitle: '${hotel.city}$pricePart · $statusPart',
      items: [
        AppActionSheetItem(
          value: _HotelAdminAction.edit,
          icon: Icons.edit_outlined,
          title: l10n.editHotel,
          subtitle: l10n.editHotelSubtitle,
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.viewDetail,
          icon: Icons.visibility_outlined,
          title: l10n.viewDetail,
          subtitle: l10n.viewDetailSubtitle,
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.toggleVisibility,
          icon: hotel.isActive
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          title: hotel.isActive
              ? l10n.hideFromTravelers
              : l10n.showToTravelers,
          subtitle: hotel.isActive
              ? l10n.hideFromTravelersSubtitle
              : l10n.showToTravelersSubtitle,
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.toggleFeatured,
          icon: Icons.star_border_rounded,
          title: hotel.isFeatured
              ? l10n.removeFromFeatured
              : l10n.setAsFeatured,
          subtitle: hotel.isFeatured
              ? l10n.removeFromFeaturedSubtitle
              : l10n.setAsFeaturedSubtitle,
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.delete,
          icon: Icons.delete_outline_rounded,
          title: l10n.deleteHotel,
          subtitle: l10n.deleteHotelSubtitle,
          isDestructive: true,
          showDividerBefore: true,
        ),
      ],
    );

    if (!context.mounted || selected == null) return;

    switch (selected) {
      case _HotelAdminAction.edit:
        _openHotelForm(hotel);
        break;
      case _HotelAdminAction.viewDetail:
        _openHotelDetail(hotel);
        break;
      case _HotelAdminAction.toggleVisibility:
        context.read<HotelBloc>().add(
              UpdateHotelEvent(
                hotelId: hotel.id,
                hotelData: {'is_active': !hotel.isActive},
              ),
            );
        break;
      case _HotelAdminAction.toggleFeatured:
        context.read<HotelBloc>().add(
              UpdateHotelEvent(
                hotelId: hotel.id,
                hotelData: {'is_featured': !hotel.isFeatured},
              ),
            );
        break;
      case _HotelAdminAction.delete:
        final confirmed = await CustomAlertDialog.showDeleteDialog(
          context: context,
          title: l10n.deleteHotel,
          content: l10n.confirmDeleteHotel(hotelName),
          isDelete: true,
        );
        if (confirmed == true && context.mounted) {
          context.read<HotelBloc>().add(DeleteHotelEvent(hotel.id));
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = l10n.localeName;
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: _bgColor,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: canPop ? 8 : 88),
        child: FloatingActionButton(
          onPressed: () => _openHotelForm(null),
          backgroundColor: _primaryGreen,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, size: 26),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<HotelBloc, HotelState>(
          listener: (context, state) {
            if (state is HotelsLoaded) {
              _cachedHotels = state.hotels;
            } else if (state is HotelError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
              );
            }
          },
          builder: (context, state) {
            if (state is HotelsLoaded) {
              _cachedHotels = state.hotels;
            }
            final filteredHotels = _filterHotels(_cachedHotels, languageCode);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Row(
                    children: [
                      if (canPop) ...[
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 1,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: _textDark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          l10n.manageHotels,
                          style: AppTextStyles.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),

                // --- SEARCH BAR ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CustomSearchBar(
                    showLocation: false,
                    hintText: l10n.searchHotelOrCity,
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => setState(() {}),
                    onSearchTap: () => setState(() {}),
                    onClearTap: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                ),

                const SizedBox(height: 10),

                // --- FILTER CHIPS: ALL / ACTIVE / HIDDEN ---
                GlassCategoryChips(
                  defaultActiveColor: _primaryGreen,
                  items: [
                    GlassChipItem(
                      label: l10n.allLabel,
                      icon: Icons.layers_outlined,
                      isSelected:
                          _visibilityFilter == _HotelVisibilityFilter.all,
                      onTap: () => setState(
                        () => _visibilityFilter = _HotelVisibilityFilter.all,
                      ),
                    ),
                    GlassChipItem(
                      label: l10n.active,
                      icon: Icons.visibility_outlined,
                      isSelected:
                          _visibilityFilter == _HotelVisibilityFilter.active,
                      activeColor: const Color(0xFF23533B),
                      onTap: () => setState(
                        () => _visibilityFilter = _HotelVisibilityFilter.active,
                      ),
                    ),
                    GlassChipItem(
                      label: l10n.hidden,
                      icon: Icons.visibility_off_outlined,
                      isSelected:
                          _visibilityFilter == _HotelVisibilityFilter.hidden,
                      activeColor: const Color(0xFF5A625E),
                      onTap: () => setState(
                        () => _visibilityFilter = _HotelVisibilityFilter.hidden,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // --- LIST BERTAHAP PER 10 ITEM ---
                Expanded(
                  child: state is HotelLoading && _cachedHotels.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: _primaryGreen),
                        )
                      : filteredHotels.isEmpty
                          ? Center(
                              child: Text(
                                l10n.noHotelsFound,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _textMuted,
                                ),
                              ),
                            )
                          : Pagination<HotelModel>(
                              items: filteredHotels,
                              stepSize: 10,
                              itemBuilder: (context, hotel, index) {
                                return _AdminHotelRowCard(
                                  hotel: hotel,
                                  languageCode: languageCode,
                                  index: index,
                                  onTap: () => _openHotelDetail(hotel),
                                  onMoreTap: () => _onMoreOptionsTap(
                                    context,
                                    hotel,
                                    languageCode,
                                    index,
                                  ),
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

class _AdminHotelRowCard extends StatelessWidget {
  final HotelModel hotel;
  final String languageCode;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  const _AdminHotelRowCard({
    required this.hotel,
    required this.languageCode,
    required this.index,
    this.onTap,
    this.onMoreTap,
  });

  static const Color _activeBadgeBg = Color(0xFFE3EFE7);
  static const Color _activeBadgeText = Color(0xFF23533B);
  static const Color _hiddenBadgeBg = Color(0xFFECEFED);
  static const Color _hiddenBadgeText = Color(0xFF6B726E);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  String get _metaSubtitle {
    final location = hotel.province != null && hotel.province!.trim().isNotEmpty
        ? '${hotel.city}, ${hotel.province}'
        : hotel.city;
    final price =
        hotel.priceRange != null && hotel.priceRange!.trim().isNotEmpty
            ? ' · ${hotel.priceRange!.trim()}'
            : '';
    final rating = ' · ★ ${hotel.ratingAvg.toStringAsFixed(1)}';
    return '$location$price$rating';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasImage = hotel.imageUrls.isNotEmpty;
    final statusLabel = hotel.isActive ? l10n.active : l10n.hidden;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.04),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: hasImage
                      ? Image.network(
                          hotel.imageUrls.first,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _MiniHotelThumb(index: index),
                        )
                      : _MiniHotelThumb(index: index),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            hotel.getName(languageCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                        ),
                        if (hotel.isFeatured) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFF2B01E),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: _textMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            _metaSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: hotel.isActive ? _activeBadgeBg : _hiddenBadgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: hotel.isActive
                              ? _activeBadgeText
                              : _hiddenBadgeText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: _textMuted),
                onPressed: onMoreTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniHotelThumb extends StatelessWidget {
  final int index;

  const _MiniHotelThumb({required this.index});

  @override
  Widget build(BuildContext context) {
    final palette = [
      [const Color(0xFF274435), const Color(0xFF6B8576)],
      [const Color(0xFFBCC3BE), const Color(0xFF8C948E)],
      [const Color(0xFF2A4A52), const Color(0xFF6D8B92)],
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
      child: Stack(
        children: [
          Positioned(
            top: 10,
            right: 10,
            child: CircleAvatar(
              radius: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 34,
              height: 44,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF1A241F),
                borderRadius: BorderRadius.circular(4),
              ),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 16,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 3,
                  crossAxisSpacing: 3,
                ),
                itemBuilder: (_, _) => Container(
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}