import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:flutter/material.dart';

class GlassChipItem {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? activeColor;

  const GlassChipItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
    this.activeColor,
  });
}

class GlassCategoryChips extends StatelessWidget {
  final List<GlassChipItem> items;
  final EdgeInsetsGeometry padding;
  final bool lightSurface;
  final Color defaultActiveColor;
  final double height;

  const GlassCategoryChips({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.lightSurface = true,
    this.defaultActiveColor = AppColors.forestGreen,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final activeColor = item.activeColor ?? defaultActiveColor;
          final textColor = item.isSelected
              ? Colors.white
              : (lightSurface ? AppColors.landingInk : AppColors.white);

          return GlassPill(
            height: height,
            lightSurface: lightSurface,
            isSelected: item.isSelected,
            selectedColor: activeColor,
            onTap: item.onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.icon != null) ...[
                  Icon(item.icon, size: 15, color: textColor),
                  const SizedBox(width: 6),
                ],
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: item.isSelected
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}