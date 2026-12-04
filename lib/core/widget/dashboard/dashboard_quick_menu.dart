import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';

class DashboardQuickMenu extends StatelessWidget {
  static const Color _primaryBrown = AppColors.forestGreen;

  final VoidCallback? onOpenDestination;
  final VoidCallback? onOpenRestaurant;
  final VoidCallback? onOpenHotels;
  final VoidCallback? onOpenMasjid;
  final VoidCallback? onOpenQibla;

  const DashboardQuickMenu({
    super.key,
    this.onOpenDestination,
    this.onOpenRestaurant,
    this.onOpenHotels,
    this.onOpenMasjid,
    this.onOpenQibla,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final items = <_QuickMenuItem>[
      _QuickMenuItem(
        label: l10n.quickMenuDestination,
        icon: Icons.explore_rounded,
        onTap: onOpenDestination,
      ),
      _QuickMenuItem(
        label: l10n.quickMenuRestaurant,
        icon: Icons.restaurant_rounded,
        onTap: onOpenRestaurant,
      ),
      _QuickMenuItem(
        label: l10n.quickMenuHotels,
        icon: Icons.hotel_rounded,
        onTap: onOpenHotels,
      ),
      _QuickMenuItem(
        label: l10n.quickMenuMasjid,
        icon: Icons.mosque_rounded,
        onTap: onOpenMasjid,
      ),
      _QuickMenuItem(
        label: l10n.quickMenuQibla,
        icon: Icons.compass_calibration_rounded,
        onTap: onOpenQibla,
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((item) {
        return Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: item.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.softBorder),
                    ),
                    child: Icon(item.icon, color: _primaryBrown, size: 24),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.landingInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _QuickMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}