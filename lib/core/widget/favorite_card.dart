import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/core/helper/destination_display_helper.dart';
import 'package:arabic_tour/core/helper/restaurant_display_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FavoriteCard extends StatelessWidget {
  final String title;
  final String location;
  final double rating;
  final String category;
  final String price;
  final String? imageUrl;
  final IconData fallbackIcon;
  final String? statusText;
  final bool isOpen;
  final VoidCallback onTap;
  final VoidCallback onRemoveFavorite;

  const FavoriteCard({
    super.key,
    required this.title,
    required this.location,
    required this.rating,
    required this.category,
    required this.price,
    required this.onTap,
    required this.onRemoveFavorite,
    this.imageUrl,
    this.fallbackIcon = Icons.image_outlined,
    this.statusText,
    this.isOpen = true,
  });

  factory FavoriteCard.destination({
    Key? key,
    required AppLocalizations l10n,
    required DestinationModel destination,
    required VoidCallback onTap,
    required VoidCallback onRemoveFavorite,
  }) {
    final (status, open) = _destinationOpeningInfo(destination, l10n);
    return FavoriteCard(
      key: key,
      title: _destinationName(destination),
      location: _joinLocation(destination.city, destination.province),
      rating: destination.ratingAvg,
      category: localizedDestinationType(l10n, destination.destinationType),
      price: localizedDestinationPrice(l10n, destination),
      imageUrl: destination.primaryImageUrl,
      fallbackIcon: Icons.image_outlined,
      statusText: status,
      isOpen: open,
      onTap: onTap,
      onRemoveFavorite: onRemoveFavorite,
    );
  }

  factory FavoriteCard.restaurant({
    Key? key,
    required RestaurantModel restaurant,
    required AppLocalizations l10n,
    required String languageCode,
    double rating = 0.0,
    required VoidCallback onTap,
    required VoidCallback onRemoveFavorite,
  }) {
    return FavoriteCard(
      key: key,
      title: restaurant.localizedName(languageCode),
      location: _joinLocation(restaurant.city, restaurant.province),
      rating: rating,
      category: localizedHalalLabel(restaurant, l10n),
      price: _formatRestaurantPriceRange(restaurant.priceRange, l10n),
      imageUrl: restaurant.primaryImageUrl,
      fallbackIcon: Icons.restaurant_rounded,
      onTap: onTap,
      onRemoveFavorite: onRemoveFavorite,
    );
  }

  factory FavoriteCard.hotel({
    Key? key,
    required HotelModel hotel,
    required AppLocalizations l10n,
    required String languageCode,
    double rating = 0.0,
    required VoidCallback onTap,
    required VoidCallback onRemoveFavorite,
  }) {
    final rawCategory = (hotel.getCategory(languageCode) ?? '').trim();
    final formattedCategory = rawCategory.isEmpty
        ? ''
        : rawCategory[0].toUpperCase() + rawCategory.substring(1);

    return FavoriteCard(
      key: key,
      title: hotel.getName(languageCode),
      location: _joinLocation(
        hotel.city,
        hotel.province,
        fallback: hotel.country,
      ),
      rating: rating,
      category: formattedCategory,
      price: _formatHotelPriceRange(hotel.priceRange, l10n),
      imageUrl: hotel.imageUrls.isNotEmpty ? hotel.imageUrls.first : null,
      fallbackIcon: Icons.hotel_rounded,
      onTap: onTap,
      onRemoveFavorite: onRemoveFavorite,
    );
  }

  static String _destinationName(DestinationModel destination) {
    for (final n in [
      destination.nameId,
      destination.nameEn,
      destination.nameAr,
    ]) {
      if (n != null && n.trim().isNotEmpty) return n;
    }
    return '-';
  }

  static String _joinLocation(
    String? city,
    String? province, {
    String fallback = '',
  }) {
    final parts = [
      city,
      province,
    ].where((e) => e != null && e.trim().isNotEmpty).cast<String>().toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return fallback.trim();
  }

  static (String, bool) _destinationOpeningInfo(
    DestinationModel destination,
    AppLocalizations l10n,
  ) {
    final hours = destination.openingHours;
    final rawStatus = hours['status']?.toString().trim() ?? '';

    if (rawStatus.isNotEmpty) {
      final lower = rawStatus.toLowerCase();
      final isOpen = lower.contains('buka') ||
          lower.contains('open') ||
          lower.contains('24 jam') ||
          lower.contains('24 hour');
      if (isOpen) return (l10n.restaurantOpenShort, true);
      if (lower.contains('tutup') || lower.contains('closed')) {
        return (l10n.restaurantClosedShort, false);
      }
      return (rawStatus, false);
    }
    return (l10n.restaurantOpenShort, true);
  }

  static String _formatRestaurantPriceRange(
    String? raw,
    AppLocalizations l10n,
  ) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return l10n.priceVaries;

    switch (value) {
      case r'$':
        return l10n.priceTierBudget;
      case r'$$':
        return l10n.priceTierMid;
      case r'$$$':
        return l10n.priceTierUpper;
      case r'$$$$':
        return l10n.priceTierLuxury;
      default:
        return _formatRupiahText(value);
    }
  }

  static String _formatHotelPriceRange(String? raw, AppLocalizations l10n) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return l10n.priceVaries;
    return _formatRupiahText(value);
  }

  static String _formatRupiahText(String value) {
    final digitsOnly = value.replaceAll('.', '').replaceAll(',', '');
    if (RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      final number = int.tryParse(digitsOnly);
      if (number != null) {
        final formatted = number.toString().replaceAllMapped(
              RegExp(r'\B(?=(\d{3})+(?!\d))'),
              (_) => '.',
            );
        return 'Rp $formatted';
      }
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final ratingText = rating.toStringAsFixed(1).replaceAll('.', ',');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: (imageUrl != null && imageUrl!.isNotEmpty)
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fallbackThumbnail(),
                        )
                      : _fallbackThumbnail(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: onRemoveFavorite,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.only(left: 4, bottom: 4),
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 20,
                              color: AppColors.warmOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.warmOrange,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          ratingText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.landingInk,
                          ),
                        ),
                        if (category.isNotEmpty) ...[
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                        if (statusText != null && statusText!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOpen
                                  ? AppColors.leafGreen
                                  : AppColors.mutedText,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              statusText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isOpen
                                    ? AppColors.leafGreen
                                    : AppColors.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ],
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

  Widget _fallbackThumbnail() {
    return Container(
      color: AppColors.forestGreen.withValues(alpha: 0.15),
      child: Icon(
        fallbackIcon,
        color: AppColors.forestGreen,
        size: 28,
      ),
    );
  }
}