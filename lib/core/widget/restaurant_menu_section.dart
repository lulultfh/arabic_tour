import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class RestaurantMenuSection extends StatelessWidget {
  final List<RestaurantMenuItemModel> menuItems;
  final String langCode;
  final bool isAdminMode;
  final void Function(RestaurantMenuItemModel item, bool newValue)?
      onToggleAvailability;

  const RestaurantMenuSection({
    super.key,
    required this.menuItems,
    required this.langCode,
    this.isAdminMode = false,
    this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.menuLabel,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              l10n.menuCount(menuItems.length),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (menuItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l10n.noMenuForRestaurant,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: menuItems.length,
            separatorBuilder: (_, __) => Divider(
              color: Colors.white.withOpacity(0.14),
              height: 22,
            ),
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return _MenuRowItem(
                item: item,
                langCode: langCode,
                isAdminMode: isAdminMode,
                onToggleAvailability: onToggleAvailability,
              );
            },
          ),
      ],
    );
  }
}

class _MenuRowItem extends StatelessWidget {
  final RestaurantMenuItemModel item;
  final String langCode;
  final bool isAdminMode;
  final void Function(RestaurantMenuItemModel item, bool newValue)?
      onToggleAvailability;

  const _MenuRowItem({
    required this.item,
    required this.langCode,
    required this.isAdminMode,
    this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final available = item.isAvailable;
    final imgUrl = item.resolvedImageUrl;
    final desc = item.localizedDescription(langCode);

    return Opacity(
      opacity: available ? 1.0 : 0.45,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.localizedName(langCode),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!available) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          l10n.menuSoldOut,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      item.price > 0 ? item.formattedPrice : l10n.freePrice,
                      style: const TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isAdminMode && onToggleAvailability != null) ...[
                      const Spacer(),
                      SizedBox(
                        height: 26,
                        child: Switch(
                          value: available,
                          activeColor: const Color(0xFF22C55E),
                          onChanged: (val) => onToggleAvailability!(item, val),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: imgUrl != null && imgUrl.isNotEmpty
                ? Image.network(
                    imgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.restaurant_menu_rounded,
                      color: Colors.white54,
                    ),
                  )
                : const Icon(
                    Icons.restaurant_menu_rounded,
                    color: Colors.white54,
                    size: 28,
                  ),
          ),
        ],
      ),
    );
  }
}