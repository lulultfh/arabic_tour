import 'package:arabic_tour/bloc/favorite/favorite_bloc.dart';
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/core/helper/destination_display_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DestinationCard extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback onTap;
  final Color fallbackColor;
  final Color accentColor;

  static const double _cardRadius = 12;
  static const double _photoRadius = 8;
  static const double _smallRadius = 6;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.fallbackColor = AppColors.forestGreen,
    this.accentColor = AppColors.warmOrange,
  });

  String _name(String languageCode) {
    final names = switch (languageCode) {
      'ar' => [destination.nameAr, destination.nameId, destination.nameEn],
      'en' => [destination.nameEn, destination.nameId, destination.nameAr],
      _ => [destination.nameId, destination.nameEn, destination.nameAr],
    };
    for (final n in names) {
      if (n != null && n.trim().isNotEmpty) return n;
    }
    return '-';
  }

  String get _subtitle {
    final parts = [
      destination.city,
      destination.province,
    ].where((e) => e != null && e.trim().isNotEmpty).cast<String>();
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeLabel = localizedDestinationType(
      l10n,
      destination.destinationType,
    );
    final priceLabel = localizedDestinationPrice(l10n, destination);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(_cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPhoto(l10n, typeLabel)),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                child: _buildInfo(
                  context,
                  priceLabel,
                  _name(l10n.localeName.split('_').first.toLowerCase()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto(AppLocalizations l10n, String typeLabel) {
    final url = destination.primaryImageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_photoRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null && url.isNotEmpty)
            Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : Container(color: fallbackColor.withOpacity(0.15)),
              errorBuilder: (_, __, ___) => Container(color: fallbackColor),
            )
          else
            Container(
              color: fallbackColor,
              child: const Icon(Icons.image_outlined, color: Colors.white54),
            ),

          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                if (typeLabel.isNotEmpty)
                  Flexible(
                    child: _GlassPill(
                      radius: _smallRadius,
                      child: Text(
                        typeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                _GlassPill(
                  radius: _smallRadius,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.warmOrange,
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination.ratingAvg.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (destination.isFeatured)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_smallRadius),
                ),
                child: Text(
                  l10n.featuredDestination,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.landingInk,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo(
    BuildContext context,
    String priceLabel,
    String localizedName,
  ) {
    final isFav = context.select<FavoriteBloc, bool>(
      (bloc) => bloc.state.isFavorite(destination.id),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          localizedName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.landingInk,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: AppColors.mutedText),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mistChip,
                    borderRadius: BorderRadius.circular(_smallRadius + 2),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      priceLabel,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.landingInk,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Material(
              color: isFav ? accentColor.withOpacity(0.12) : AppColors.mistChip,
              borderRadius: BorderRadius.circular(_smallRadius + 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(_smallRadius + 2),
                onTap: () {
                  context.read<FavoriteBloc>().add(ToggleFavorite(destination));
                },
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Icon(
                    isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFav ? accentColor : AppColors.mutedText,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassPill extends StatelessWidget {
  final Widget child;
  final double radius;
  const _GlassPill({required this.child, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
