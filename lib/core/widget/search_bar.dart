import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final String? locationText;
  final bool showLocation;
  final String hintText;
  final IconData locationIcon;
  final Color iconColor;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSearchTap;
  final VoidCallback? onClearTap;
  final VoidCallback? onLocationTap;

  const CustomSearchBar({
    super.key,
    this.locationText,
    this.showLocation = true,
    required this.hintText,
    this.locationIcon = Icons.location_on,
    this.iconColor = const Color(0xFFD9534F),
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onSearchTap,
    this.onClearTap,
    this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller != null && controller!.text.isNotEmpty;
    final hasLocation = showLocation &&
        locationText != null &&
        locationText!.trim().isNotEmpty;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          if (hasLocation) ...[
            GestureDetector(
              onTap: onLocationTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(locationIcon, color: iconColor, size: 20),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      locationText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 1, height: 24, color: Colors.grey.shade300),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: Colors.black87, fontSize: 14),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (hasText)
            GestureDetector(
              onTap: onClearTap,
              child: const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(Icons.close, color: Colors.grey, size: 18),
              ),
            ),
          GestureDetector(
            onTap: onSearchTap,
            child: const Icon(Icons.search, color: Colors.grey, size: 22),
          ),
        ],
      ),
    );
  }
}