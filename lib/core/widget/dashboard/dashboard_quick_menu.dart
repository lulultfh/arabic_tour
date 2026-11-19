import 'package:flutter/material.dart';

class DashboardQuickMenu extends StatelessWidget {
  static const Color _primaryBrown = Color(0xFF7A4341);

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
    final items = <_QuickMenuItem>[
      _QuickMenuItem(
        label: 'Destination',
        icon: Icons.explore_rounded,
        onTap: onOpenDestination,
      ),
      _QuickMenuItem(
        label: 'Restaurant',
        icon: Icons.restaurant_rounded,
        onTap: onOpenRestaurant,
      ),
      _QuickMenuItem(
        label: 'Hotels',
        icon: Icons.hotel_rounded,
        onTap: onOpenHotels,
      ),
      _QuickMenuItem(
        label: 'Masjid',
        icon: Icons.mosque_rounded,
        onTap: onOpenMasjid,
      ),
      _QuickMenuItem(
        label: 'Kiblat',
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
                      border: Border.all(color: const Color(0xFFE6DEDB)),
                    ),
                    child: Icon(item.icon, color: _primaryBrown, size: 24),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3A3230),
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