
import 'package:arabic_tour/bloc/hotel/hotel_bloc.dart';
import 'package:arabic_tour/bloc/hotel/hotel_event.dart';
import 'package:arabic_tour/bloc/hotel/hotel_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/core/widget/bottom_sheet.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/core/widget/pagination.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _HotelAdminAction {
  edit,
  viewDetail,
  toggleVisibility,
  toggleFeatured,
  delete,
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
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  void initState() {
    super.initState();
    context.read<HotelBloc>().add(const FetchHotels());
  }

  Future<void> _onMoreOptionsTap(
    BuildContext context,
    HotelModel hotel,
    String languageCode,
    int index,
  ) async {
    final hotelName = hotel.getName(languageCode);
    final pricePart =
        (hotel.priceRange != null && hotel.priceRange!.trim().isNotEmpty)
            ? ' · ${hotel.priceRange!.trim()}'
            : '';
    final statusPart = hotel.isActive ? 'Active' : 'Hidden';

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
                  errorBuilder: (_, __, ___) => _MiniHotelThumb(index: index),
                )
              : _MiniHotelThumb(index: index),
        ),
      ),
      title: hotel.getName(languageCode),
      subtitle: '${hotel.city}$pricePart · $statusPart',
      items: [
        const AppActionSheetItem(
          value: _HotelAdminAction.edit,
          icon: Icons.edit_outlined,
          title: 'Edit hotel',
          subtitle: 'Photos, details, location, facilities',
        ),
        const AppActionSheetItem(
          value: _HotelAdminAction.viewDetail,
          icon: Icons.visibility_outlined,
          title: 'View detail',
          subtitle: 'See it as a traveler does',
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.toggleVisibility,
          icon: hotel.isActive
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          title: hotel.isActive ? 'Hide from travelers' : 'Show to travelers',
          subtitle: hotel.isActive
              ? 'Keep the data, remove it from the list'
              : 'Make it visible on the hotel list',
        ),
        AppActionSheetItem(
          value: _HotelAdminAction.toggleFeatured,
          icon: Icons.star_border_rounded,
          title: hotel.isFeatured ? 'Remove from featured' : 'Set as featured',
          subtitle: hotel.isFeatured
              ? 'Stop showing it first on the home list'
              : 'Highlight it first on the home list',
        ),
        const AppActionSheetItem(
          value: _HotelAdminAction.delete,
          icon: Icons.delete_outline_rounded,
          title: 'Delete hotel',
          subtitle: 'Permanent. Menu items are deleted too.',
          isDestructive: true,
          showDividerBefore: true,
        ),
      ],
    );

    if (!context.mounted || selected == null) return;

    switch (selected) {
      case _HotelAdminAction.edit:
        widget.onOpenHotelForm?.call(hotel);
        break;
      case _HotelAdminAction.viewDetail:
        widget.onHotelTap?.call(hotel);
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
          title: 'Hapus Hotel?',
          content:
              'Apakah Anda yakin ingin menghapus "$hotelName" secara permanen? Data menu hotel juga akan terhapus.',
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

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: BlocConsumer<HotelBloc, HotelState>(
          listener: (context, state) {
            if (state is HotelError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppErrorMessage.from(state.error, l10n))),
              );
            }
          },
          builder: (context, state) {
            final allHotels =
                state is HotelsLoaded ? state.hotels : <HotelModel>[];

            return Column(
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.maybePop(context),
                          child: const SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.arrow_back,
                              color: _textDark,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Manage hotels',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.hotelsAvailableCount(allHotels.length),
                              style: const TextStyle(
                                fontSize: 13,
                                color: _textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        onPressed: () => widget.onOpenHotelForm?.call(null),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // --- LIST BERTAHAP PER 10 ITEM ---
                Expanded(
                  child: state is HotelLoading && allHotels.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(color: _primaryGreen),
                        )
                      : allHotels.isEmpty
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
                              items: allHotels,
                              stepSize: 10,
                              itemBuilder: (context, hotel, index) {
                                return _AdminHotelRowCard(
                                  hotel: hotel,
                                  languageCode: languageCode,
                                  index: index,
                                  onTap: () => widget.onHotelTap?.call(hotel),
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
    final hasImage = hotel.imageUrls.isNotEmpty;
    final statusLabel = hotel.isActive ? 'Active' : 'Hidden';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.04),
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
                          errorBuilder: (_, __, ___) =>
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
              backgroundColor: Colors.white.withOpacity(0.45),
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
                itemBuilder: (_, __) => Container(
                  color: Colors.white.withOpacity(0.45),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}