import 'package:arabic_tour/bloc/language/language_bloc.dart';
import 'package:arabic_tour/core/helper/restaurant_display_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final Color fallbackColor;
  final Color accentColor;

  static const double _cardRadius = 12;
  static const double _photoRadius = 8;
  static const double _smallRadius = 6;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.fallbackColor = AppColors.forestGreen,
    this.accentColor = AppColors.warmOrange,
  });

  @override
  Widget build(BuildContext context) {
    final langCode = context.watch<LanguageBloc>().state.locale.languageCode;
    final l10n = AppLocalizations.of(context)!;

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
              Expanded(child: _buildPhoto(l10n)),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                child: _buildInfo(langCode, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto(AppLocalizations l10n) {
    final url = restaurant.primaryImageUrl;
    final halalText = localizedHalalLabel(restaurant, l10n);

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
              child: const Icon(
                Icons.restaurant_outlined,
                color: Colors.white54,
              ),
            ),

          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                if (halalText.isNotEmpty)
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: restaurant.isCertifiedHalal
                            ? AppColors.leafGreen
                            : Colors.black.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(_smallRadius),
                      ),
                      child: Text(
                        halalText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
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
                        restaurant.ratingAvg.toStringAsFixed(1),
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

          if (restaurant.isFeatured)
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
                  style: const TextStyle(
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

  Widget _buildInfo(String langCode, AppLocalizations l10n) {
    final isOpen = restaurant.isOpenNow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          restaurant.localizedName(langCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.landingInk,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOpen
                    ? AppColors.leafGreen
                    : AppColors.mutedText,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${isOpen ? l10n.restaurantOpenShort : l10n.restaurantClosedShort} • ${restaurant.city}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isOpen
                      ? AppColors.leafGreen
                      : AppColors.mutedText,
                ),
              ),
            ),
          ],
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
                      restaurant.formattedPriceRange,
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
              color: isFavorite
                  ? accentColor.withOpacity(0.12)
                  : AppColors.mistChip,
              borderRadius: BorderRadius.circular(_smallRadius + 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(_smallRadius + 2),
                onTap: onFavoriteTap,
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFavorite ? accentColor : AppColors.mutedText,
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