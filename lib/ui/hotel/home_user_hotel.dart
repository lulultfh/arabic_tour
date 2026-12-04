import 'dart:async';

import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/core/services/app_history_service.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/helper/format_currency.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/category_chip.dart';
import 'package:arabic_tour/core/widget/search_bar.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/ui/favorite/favorite_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum HotelPriceTier {
  budget(
    id: 'budget',
    label: '< Rp 500.000',
    legacySymbol: '\$',
    minAmount: 0,
    maxAmount: 500000,
  ),
  midRange(
    id: 'mid_range',
    label: 'Rp 500.000 – Rp 1.500.000',
    legacySymbol: '\$\$',
    minAmount: 500001,
    maxAmount: 1500000,
  ),
  upscale(
    id: 'upscale',
    label: 'Rp 1.500.000 – Rp 3.000.000',
    legacySymbol: '\$\$\$',
    minAmount: 1500001,
    maxAmount: 3000000,
  ),
  luxury(
    id: 'luxury',
    label: '> Rp 3.000.000',
    legacySymbol: '\$\$\$\$',
    minAmount: 3000001,
    maxAmount: double.infinity,
  );

  final String id;
  final String label;
  final String legacySymbol;
  final double minAmount;
  final double maxAmount;

  const HotelPriceTier({
    required this.id,
    required this.label,
    required this.legacySymbol,
    required this.minAmount,
    required this.maxAmount,
  });

  bool matches(String? rawPriceRange) {
    final trimmed = rawPriceRange?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    if (trimmed == legacySymbol || trimmed == label) return true;

    final amount = CurrencyHelper.parseRupiah(trimmed);
    if (amount <= 0 && !trimmed.toLowerCase().contains('gratis')) {
      return false;
    }
    return amount >= minAmount && amount <= maxAmount;
  }
}

class HotelFilterResult {
  final double maxDistanceKm;
  final Set<HotelPriceTier> selectedPriceTiers;
  final bool halalBreakfast;
  final bool familyRoom;
  final bool prayerRoom;
  final String selectedCategory;

  const HotelFilterResult({
    this.maxDistanceKm = 10.0,
    this.selectedPriceTiers = const {},
    this.halalBreakfast = false,
    this.familyRoom = false,
    this.prayerRoom = false,
    this.selectedCategory = 'All',
  });

  bool get hasActiveFilters =>
      maxDistanceKm < 10.0 ||
      selectedPriceTiers.isNotEmpty ||
      halalBreakfast ||
      familyRoom ||
      prayerRoom ||
      selectedCategory != 'All';

  HotelFilterResult copyWith({
    double? maxDistanceKm,
    Set<HotelPriceTier>? selectedPriceTiers,
    bool? halalBreakfast,
    bool? familyRoom,
    bool? prayerRoom,
    String? selectedCategory,
  }) {
    return HotelFilterResult(
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      selectedPriceTiers: selectedPriceTiers ?? this.selectedPriceTiers,
      halalBreakfast: halalBreakfast ?? this.halalBreakfast,
      familyRoom: familyRoom ?? this.familyRoom,
      prayerRoom: prayerRoom ?? this.prayerRoom,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class HotelsHomeScreen extends StatefulWidget {
  final String? profileId;
  final void Function(HotelModel hotel)? onHotelTap;
  final VoidCallback? onMapViewTap;
  final VoidCallback? onFavoritePageTap;
  final VoidCallback? onBackTap;
  final bool navigateToFavoriteOnLike;

  const HotelsHomeScreen({
    super.key,
    this.profileId,
    this.onHotelTap,
    this.onMapViewTap,
    this.onFavoritePageTap,
    this.onBackTap,
    this.navigateToFavoriteOnLike = false,
  });

  @override
  State<HotelsHomeScreen> createState() => _HotelsHomeScreenState();
}

class _HotelsHomeScreenState extends State<HotelsHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  HotelFilterResult _currentFilter = const HotelFilterResult();
  HotelSortOption _sortOption = HotelSortOption.featuredFirst;
  List<HotelModel> _cachedHotels = [];

  static const Color _bgColor = Color(0xFFF6F7F4);
  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  bool get _hasActiveFilters => _currentFilter.hasActiveFilters;

  @override
  void initState() {
    super.initState();
    final currentState = context.read<HotelBloc>().state;
    if (currentState is HotelsLoaded) {
      _cachedHotels = currentState.hotels;
    }
    context.read<HotelBloc>().add(
      FetchHotels(profileId: widget.profileId, sortOption: _sortOption),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearchAndFilter({bool saveSearch = false}) {
    final query = _searchController.text.trim();
    if (saveSearch && query.isNotEmpty) unawaited(_recordSearch(query));
    context.read<HotelBloc>().add(
      SearchAndFilterHotels(
        profileId: widget.profileId,
        searchQuery: query,
        halalBreakfastOnly: _currentFilter.halalBreakfast ? true : null,
        familyRoomOnly: _currentFilter.familyRoom ? true : null,
        prayerFacilitiesOnly: _currentFilter.prayerRoom ? true : null,
        sortOption: _sortOption,
      ),
    );
  }

  Future<void> _recordSearch(String query) async {
    try {
      await AppHistoryService.recordSearch(query);
    } catch (error) {
      debugPrint('RECORD SEARCH HISTORY ERROR: $error');
    }
  }

  List<HotelModel> _applyClientSideFilters(
    List<HotelModel> source,
    String languageCode,
  ) {
    return source.where((hotel) {
      if (_currentFilter.selectedPriceTiers.isNotEmpty) {
        final matchedPrice = _currentFilter.selectedPriceTiers.any(
          (tier) => tier.matches(hotel.priceRange),
        );
        if (!matchedPrice) return false;
      }

      if (_currentFilter.halalBreakfast && !hotel.halalBreakfast) return false;
      if (_currentFilter.familyRoom && !hotel.familyRoomAvailable) return false;
      if (_currentFilter.prayerRoom &&
          (hotel.prayerFacilities == null ||
              hotel.prayerFacilities!.trim().isEmpty)) {
        return false;
      }

      if (_currentFilter.selectedCategory != 'All') {
        final cat = (hotel.getCategory(languageCode) ?? '').toLowerCase();
        final name = hotel.getName(languageCode).toLowerCase();
        final target = _currentFilter.selectedCategory.toLowerCase();
        if (!cat.contains(target) && !name.contains(target)) {
          return false;
        }
      }

      return true;
    }).toList();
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
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const FavoritePage()));
      }
    }
  }

  Future<void> _openFilterSheet(
    AppLocalizations l10n,
    List<HotelModel> availableHotels,
  ) async {
    final result = await _HotelFilterBottomSheet.show(
      context,
      initialFilter: _currentFilter,
      availableHotels: availableHotels,
      languageCode: l10n.localeName,
      l10n: l10n,
    );

    if (result != null && mounted) {
      setState(() => _currentFilter = result);
      _applySearchAndFilter();
    }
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
    final canPop = Navigator.canPop(context) || widget.onBackTap != null;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: BlocConsumer<HotelBloc, HotelState>(
          listener: (context, state) {
            if (state is HotelsLoaded) {
              _cachedHotels = state.hotels;
            } else if (state is HotelError) {
              final msg = AppErrorMessage.from(state.error, l10n);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(msg)));
            }
          },
          builder: (context, state) {
            if (state is HotelsLoaded) {
              _cachedHotels = state.hotels;
            }
            final displayedHotels = _applyClientSideFilters(
              _cachedHotels,
              languageCode,
            );

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (canPop) ...[
                          Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 1,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                if (widget.onBackTap != null) {
                                  widget.onBackTap!();
                                } else {
                                  Navigator.maybePop(context);
                                }
                              },
                              child: const SizedBox(
                                width: 42,
                                height: 42,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: _textDark,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.hotelsTitle,
                                style: AppTextStyles.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.hotelsSubtitle,
                                style: AppTextStyles.bodyLarge.copyWith(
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
                                width: 42,
                                height: 42,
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
                              width: 42,
                              height: 42,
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomSearchBar(
                            showLocation: false,
                            hintText: l10n.searchHotelOrCity,
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {});
                              if (value.isEmpty) {
                                _applySearchAndFilter();
                              }
                            },
                            onSubmitted: (_) =>
                                _applySearchAndFilter(saveSearch: true),
                            onSearchTap: () =>
                                _applySearchAndFilter(saveSearch: true),
                            onClearTap: () {
                              _searchController.clear();
                              setState(() {});
                              _applySearchAndFilter();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () =>
                                  _openFilterSheet(l10n, _cachedHotels),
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
                    padding: const EdgeInsets.only(top: 12),
                    child: GlassCategoryChips(
                      defaultActiveColor: _primaryGreen,
                      items: [
                        GlassChipItem(
                          label: l10n.allLabel,
                          icon: Icons.hotel_outlined,
                          isSelected: !_hasActiveFilters,
                          onTap: () {
                            if (!_hasActiveFilters) return;
                            setState(() {
                              _currentFilter = const HotelFilterResult();
                            });
                            _applySearchAndFilter();
                          },
                        ),
                        GlassChipItem(
                          label: l10n.halalBreakfast,
                          icon: Icons.restaurant_menu_outlined,
                          isSelected: _currentFilter.halalBreakfast,
                          onTap: () {
                            setState(() {
                              _currentFilter = _currentFilter.copyWith(
                                halalBreakfast: !_currentFilter.halalBreakfast,
                              );
                            });
                            _applySearchAndFilter();
                          },
                        ),
                        GlassChipItem(
                          label: l10n.prayerRoom,
                          icon: Icons.mosque_outlined,
                          isSelected: _currentFilter.prayerRoom,
                          onTap: () {
                            setState(() {
                              _currentFilter = _currentFilter.copyWith(
                                prayerRoom: !_currentFilter.prayerRoom,
                              );
                            });
                            _applySearchAndFilter();
                          },
                        ),
                        GlassChipItem(
                          label: l10n.familyRoom,
                          icon: Icons.family_restroom_outlined,
                          isSelected: _currentFilter.familyRoom,
                          onTap: () {
                            setState(() {
                              _currentFilter = _currentFilter.copyWith(
                                familyRoom: !_currentFilter.familyRoom,
                              );
                            });
                            _applySearchAndFilter();
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state is HotelLoading && _cachedHotels.isEmpty
                              ? '...'
                              : l10n.hotelsAvailableCount(
                                  displayedHotels.length,
                                ),
                          style: AppTextStyles.bodyLarge.copyWith(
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
                              child: Text(
                                l10n.sortFeaturedFirst,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: _textDark,
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: HotelSortOption.highestRating,
                              child: Text(
                                l10n.sortHighestRating,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: _textDark,
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: HotelSortOption.newest,
                              child: Text(
                                l10n.sortNewestFirst,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: _textDark,
                                ),
                              ),
                            ),
                          ],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _sortLabel(_sortOption, l10n),
                                style: AppTextStyles.bodyLarge.copyWith(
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

                if (state is HotelLoading && _cachedHotels.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(color: _primaryGreen),
                    ),
                  )
                else if (state is HotelError && _cachedHotels.isEmpty)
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
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: _textMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _applySearchAndFilter,
                            child: Text(
                              l10n.retry,
                              style: AppTextStyles.buttonText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (displayedHotels.isEmpty)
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
                              style: AppTextStyles.titleMedium.copyWith(
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.tryAdjustingSearchOrFilter,
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: _textMuted,
                              ),
                            ),
                            if (_hasActiveFilters ||
                                _searchController.text.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _currentFilter = const HotelFilterResult();
                                  });
                                  _applySearchAndFilter();
                                },
                                child: Text(
                                  l10n.reset,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: _primaryGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: displayedHotels.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final hotel = displayedHotels[index];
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

class _HotelFilterBottomSheet extends StatefulWidget {
  final HotelFilterResult initialFilter;
  final List<HotelModel> availableHotels;
  final String languageCode;
  final AppLocalizations l10n;

  const _HotelFilterBottomSheet({
    required this.initialFilter,
    required this.availableHotels,
    required this.languageCode,
    required this.l10n,
  });

  static Future<HotelFilterResult?> show(
    BuildContext context, {
    required HotelFilterResult initialFilter,
    required List<HotelModel> availableHotels,
    required String languageCode,
    required AppLocalizations l10n,
  }) {
    return showModalBottomSheet<HotelFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF4F8F3),
      barrierColor: const Color(0xFF0F1F17).withValues(alpha: 0.55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _HotelFilterBottomSheet(
        initialFilter: initialFilter,
        availableHotels: availableHotels,
        languageCode: languageCode,
        l10n: l10n,
      ),
    );
  }

  @override
  State<_HotelFilterBottomSheet> createState() =>
      _HotelFilterBottomSheetState();
}

class _HotelFilterBottomSheetState extends State<_HotelFilterBottomSheet> {
  late double _distanceKm;
  late Set<HotelPriceTier> _selectedPriceTiers;
  late bool _halalBreakfast;
  late bool _familyRoom;
  late bool _prayerRoom;
  late String _selectedCategory;

  static const Color _primaryGreen = Color(0xFF1E3A2E);
  static const Color _darkButtonGreen = Color(0xFF0F1F17);
  static const Color _creamText = Color(0xFFF4F1EA);
  static const Color _sliderTrackActive = Color(0xFF3E5A3F);
  static const Color _sliderTrackInactive = Color(0xFFD5DDD3);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF5B6B61);

  static const List<String> _categoryValues = [
    'All',
    'Syariah',
    '4-Star',
    'Resort',
  ];

  @override
  void initState() {
    super.initState();
    _distanceKm = widget.initialFilter.maxDistanceKm.clamp(1.0, 10.0);
    _selectedPriceTiers = Set<HotelPriceTier>.from(
      widget.initialFilter.selectedPriceTiers,
    );
    _halalBreakfast = widget.initialFilter.halalBreakfast;
    _familyRoom = widget.initialFilter.familyRoom;
    _prayerRoom = widget.initialFilter.prayerRoom;
    _selectedCategory = widget.initialFilter.selectedCategory;
  }

  void _resetFilters() {
    setState(() {
      _distanceKm = 10.0;
      _selectedPriceTiers.clear();
      _halalBreakfast = false;
      _familyRoom = false;
      _prayerRoom = false;
      _selectedCategory = 'All';
    });
  }

  int get _matchingHotelsCount {
    return widget.availableHotels.where((hotel) {
      if (_selectedPriceTiers.isNotEmpty) {
        final matched = _selectedPriceTiers.any(
          (tier) => tier.matches(hotel.priceRange),
        );
        if (!matched) return false;
      }

      if (_halalBreakfast && !hotel.halalBreakfast) return false;
      if (_familyRoom && !hotel.familyRoomAvailable) return false;
      if (_prayerRoom &&
          (hotel.prayerFacilities == null ||
              hotel.prayerFacilities!.trim().isEmpty)) {
        return false;
      }

      if (_selectedCategory != 'All') {
        final cat = (hotel.getCategory(widget.languageCode) ?? '')
            .toLowerCase();
        final name = hotel.getName(widget.languageCode).toLowerCase();
        final target = _selectedCategory.toLowerCase();
        if (!cat.contains(target) && !name.contains(target)) {
          return false;
        }
      }

      return true;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final matchingCount = _matchingHotelsCount;
    final roundedKm = _distanceKm.round();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9D2C7),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.filters,
                    style: AppTextStyles.titleLarge.copyWith(
                      fontSize: 22,
                      color: _textDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                  GestureDetector(
                    onTap: _resetFilters,
                    child: Text(
                      l10n.reset,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.distanceFromYou,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _textDark,
                    ),
                  ),
                  Text(
                    l10n.withinKm(roundedKm),
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _sliderTrackActive,
                  inactiveTrackColor: _sliderTrackInactive,
                  trackHeight: 6,
                  thumbColor: _primaryGreen,
                  overlayColor: _primaryGreen.withValues(alpha: 0.14),
                  thumbShape: const _CircleBorderThumbShape(
                    radius: 11,
                    borderWidth: 3,
                  ),
                ),
                child: Slider(
                  value: _distanceKm,
                  min: 1.0,
                  max: 10.0,
                  divisions: 9,
                  onChanged: (val) => setState(() => _distanceKm = val),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '1 km',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: _textMuted,
                      ),
                    ),
                    Text(
                      '5 km',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: _textMuted,
                      ),
                    ),
                    Text(
                      '10 km',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(
                l10n.priceRange,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HotelPriceTier.values.map((tier) {
                  final isSelected = _selectedPriceTiers.contains(tier);
                  return _FilterPill(
                    label: tier.label,
                    selected: isSelected,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedPriceTiers.remove(tier);
                        } else {
                          _selectedPriceTiers.add(tier);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              Text(
                l10n.facilities,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterPill(
                    icon: Icons.free_breakfast_outlined,
                    label: l10n.halalBreakfast,
                    selected: _halalBreakfast,
                    onTap: () =>
                        setState(() => _halalBreakfast = !_halalBreakfast),
                  ),
                  _FilterPill(
                    icon: Icons.people_outline,
                    label: l10n.familyRoom,
                    selected: _familyRoom,
                    onTap: () => setState(() => _familyRoom = !_familyRoom),
                  ),
                  _FilterPill(
                    icon: Icons.mosque_outlined,
                    label: l10n.prayerRoom,
                    selected: _prayerRoom,
                    onTap: () => setState(() => _prayerRoom = !_prayerRoom),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                l10n.category,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categoryValues.map((category) {
                  final isSelected = _selectedCategory == category;
                  final displayLabel = category == 'All' ? 'All' : category;
                  return _FilterPill(
                    label: displayLabel,
                    selected: isSelected,
                    onTap: () => setState(() => _selectedCategory = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkButtonGreen,
                    foregroundColor: _creamText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(
                      context,
                      HotelFilterResult(
                        maxDistanceKm: _distanceKm,
                        selectedPriceTiers: _selectedPriceTiers,
                        halalBreakfast: _halalBreakfast,
                        familyRoom: _familyRoom,
                        prayerRoom: _prayerRoom,
                        selectedCategory: _selectedCategory,
                      ),
                    );
                  },
                  child: Text(
                    l10n.showHotelsCount(matchingCount),
                    style: AppTextStyles.buttonText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const Color _primaryGreen = Color(0xFF1E3A2E);
  static const Color _creamText = Color(0xFFF4F1EA);
  static const Color _borderColor = Color(0xFFD5DDD3);

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? _creamText : _primaryGreen;

    return Material(
      color: selected ? _primaryGreen : Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: selected ? _primaryGreen : _borderColor,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: textColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleBorderThumbShape extends SliderComponentShape {
  final double radius;
  final double borderWidth;

  const _CircleBorderThumbShape({this.radius = 11, this.borderWidth = 3});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Colors.black.withValues(alpha: 0.30),
      4,
      true,
    );

    final fillPaint = Paint()
      ..color = sliderTheme.thumbColor ?? const Color(0xFF1E3A2E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawCircle(center, radius - (borderWidth / 2), borderPaint);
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
                          style: AppTextStyles.badgeLabel.copyWith(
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
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white,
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
                          style: AppTextStyles.titleMedium.copyWith(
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
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '(${hotel.reviewCount})',
                            style: AppTextStyles.bodySmall.copyWith(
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
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontSize: 13,
                            color: _textMuted,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (hotel.priceRange != null &&
                          hotel.priceRange!.trim().isNotEmpty)
                        Text(
                          hotel.priceRange!.trim(),
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                            height: 1.2,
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

  const _FeatureChip({required this.icon, required this.label});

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
            style: AppTextStyles.bodySmall.copyWith(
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
    final bottomColor = isWarm
        ? const Color(0xFFD2A476)
        : const Color(0xFF4C6B5B);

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
            Container(width: 34, height: 78, color: const Color(0xFF182C22)),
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
                itemBuilder: (_, _) =>
                    Container(color: Colors.white.withValues(alpha: 0.45)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
