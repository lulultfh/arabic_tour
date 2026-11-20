import 'package:flutter/material.dart';

class AppActionSheetItem<T> {
  final T value;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final bool showDividerBefore;
  final VoidCallback? onTap;

  const AppActionSheetItem({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    this.showDividerBefore = false,
    this.onTap,
  });
}

class AppActionBottomSheet<T> extends StatelessWidget {
  final Widget? headerLeading;
  final String title;
  final String? subtitle;
  final List<AppActionSheetItem<T>> items;
  final bool popOnItemTap;

  const AppActionBottomSheet({
    super.key,
    this.headerLeading,
    required this.title,
    this.subtitle,
    required this.items,
    this.popOnItemTap = true,
  });

  static const Color _sheetBg = Color(0xFFF6F7F4);
  static const Color _handleColor = Color(0xFFC8D0CA);
  static const Color _iconCircleBg = Color(0xFFE7EDE8);
  static const Color _iconTint = Color(0xFF3E5245);
  static const Color _destructiveCircleBg = Color(0xFFFCE8E7);
  static const Color _destructiveTint = Color(0xFFC62828);
  static const Color _dividerColor = Color(0xFFE1E6E2);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  static Future<T?> show<T>(
    BuildContext context, {
    Widget? headerLeading,
    required String title,
    String? subtitle,
    required List<AppActionSheetItem<T>> items,
    bool popOnItemTap = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => AppActionBottomSheet<T>(
        headerLeading: headerLeading,
        title: title,
        subtitle: subtitle,
        items: items,
        popOnItemTap: popOnItemTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _handleColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Header Section
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (headerLeading != null) ...[
                    headerLeading!,
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Action Items
              for (int i = 0; i < items.length; i++) ...[
                if (items[i].showDividerBefore) ...[
                  const SizedBox(height: 4),
                  const Divider(height: 1, thickness: 1, color: _dividerColor),
                  const SizedBox(height: 8),
                ],
                _ActionTile<T>(
                  item: items[i],
                  onPressed: () {
                    if (popOnItemTap) {
                      Navigator.of(context).pop(items[i].value);
                    }
                    items[i].onTap?.call();
                  },
                ),
                if (i < items.length - 1 && !items[i + 1].showDividerBefore)
                  const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile<T> extends StatelessWidget {
  final AppActionSheetItem<T> item;
  final VoidCallback onPressed;

  const _ActionTile({
    required this.item,
    required this.onPressed,
  });

  static const Color _iconCircleBg = Color(0xFFE7EDE8);
  static const Color _iconTint = Color(0xFF3E5245);
  static const Color _destructiveCircleBg = Color(0xFFFCE8E7);
  static const Color _destructiveTint = Color(0xFFC62828);
  static const Color _textDark = Color(0xFF161B18);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  Widget build(BuildContext context) {
    final circleColor =
        item.isDestructive ? _destructiveCircleBg : _iconCircleBg;
    final iconColor = item.isDestructive ? _destructiveTint : _iconTint;
    final titleColor = item.isDestructive ? _destructiveTint : _textDark;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _textMuted,
                      ),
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
}