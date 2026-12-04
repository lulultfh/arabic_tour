import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NearbyDestinationRow extends StatelessWidget {
  final DestinationModel destination;
  final String title;
  final double distanceMeters;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;

  const NearbyDestinationRow({
    super.key,
    required this.destination,
    required this.title,
    required this.distanceMeters,
    required this.onTap,
    this.onFavoriteTap,
  });

  String get _formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = (distanceMeters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }

  String get _subtitle {
    final city = (destination.city ?? '').trim();
    final province = (destination.province ?? '').trim();
    return <String>[
      if (city.isNotEmpty) city,
      if (province.isNotEmpty) province,
    ].join(', ');
  }

  String get _categoryLabel {
    switch (destination.destinationType.trim().toLowerCase()) {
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
      default:
        final raw = destination.destinationType.replaceAll('_', ' ').trim();
        if (raw.isEmpty) return '';
        return raw[0].toUpperCase() + raw.substring(1);
    }
  }

  String get _price {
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

  @override
  Widget build(BuildContext context) {
    final url = destination.primaryImageUrl;
    final ratingText = destination.ratingAvg
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    final isFavorite = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(destination.id),
    );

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
                  child: (url != null && url.isNotEmpty)
                      ? Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackThumbnail(),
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
                          onTap:
                              onFavoriteTap ??
                              () {
                                context.read<FavoriteBloc>().add(
                                  ToggleFavorite(destination),
                                );
                              },
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isFavorite
                                ? AppColors.warmOrange
                                : AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                    if (_subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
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
                        if (_categoryLabel.isNotEmpty) ...[
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              _categoryLabel,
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
                            _price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.landingInk,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.forestGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.near_me_rounded,
                                size: 12,
                                color: AppColors.forestGreen,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formattedDistance,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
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
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.forestGreen,
        size: 28,
      ),
    );
  }
}
