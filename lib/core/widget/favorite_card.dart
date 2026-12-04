import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/core/theme/colors.dart';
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
    required DestinationModel destination,
    required VoidCallback onTap,
    required VoidCallback onRemoveFavorite,
  }) {
    final (status, open) = _destinationOpeningInfo(destination);
    return FavoriteCard(
      key: key,
      title: _destinationName(destination),
      location: _joinLocation(destination.city, destination.province),
      rating: destination.ratingAvg,
      category: _destinationCategoryLabel(destination.destinationType),
      price: _formatDestinationPrice(destination),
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
      category: restaurant.halalLabel.trim(),
      price: _formatRestaurantPriceRange(restaurant.priceRange),
      imageUrl: restaurant.primaryImageUrl,
      fallbackIcon: Icons.restaurant_rounded,
      onTap: onTap,
      onRemoveFavorite: onRemoveFavorite,
    );
  }

  factory FavoriteCard.hotel({
    Key? key,
    required HotelModel hotel,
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
      price: _formatHotelPriceRange(hotel.priceRange),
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

  static String _destinationCategoryLabel(String destinationType) {
    switch (destinationType.trim().toLowerCase()) {
      case 'cultural':
        return 'Budaya';
      case 'culinary':
        return 'Kuliner';
      case 'nature':
        return 'Alam';
      case 'religious':
        return 'Religi';
      case 'shopping':
        return 'Belanja';
      case 'attraction':
        return 'Wisata';
      case 'destination':
        return 'Destinasi';
      default:
        final raw = destinationType.replaceAll('_', ' ').trim();
        if (raw.isEmpty) return '';
        return raw[0].toUpperCase() + raw.substring(1);
    }
  }

  static String _formatDestinationPrice(DestinationModel destination) {
    if (destination.ticketPrice <= 0) return 'Gratis';
    final amount = destination.ticketPrice.round().toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => '.',
        );
    final symbol = destination.currency == 'IDR'
        ? 'Rp '
        : '${destination.currency} ';
    return '$symbol$amount';
  }

  static (String, bool) _destinationOpeningInfo(DestinationModel destination) {
    final hours = destination.openingHours;
    final rawStatus = hours['status']?.toString().trim() ?? '';

    if (rawStatus.isNotEmpty) {
      final lower = rawStatus.toLowerCase();
      final isOpen = lower.contains('buka') || lower.contains('24 jam');
      return (rawStatus, isOpen);
    }
    return ('Buka', true);
  }

  static String _formatRestaurantPriceRange(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return 'Harga bervariasi';

    switch (value) {
      case r'$':
        return 'Terjangkau (< Rp 25rb)';
      case r'$$':
        return 'Menengah (Rp 25rb - 75rb)';
      case r'$$$':
        return 'Premium (Rp 75rb - 150rb)';
      case r'$$$$':
        return 'Fine Dining (> Rp 150rb)';
      default:
        return _formatRupiahText(value);
    }
  }

  static String _formatHotelPriceRange(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return 'Harga bervariasi';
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