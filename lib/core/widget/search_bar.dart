import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final String locationText;
  final String hintText;
  final IconData locationIcon;
  final Color iconColor;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSearchTap;

  const CustomSearchBar({
    super.key,
    required this.locationText,
    required this.hintText,
    this.locationIcon = Icons.location_on,
    this.iconColor = const Color(0xFFD9534F),
    this.onChanged,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(locationIcon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Text(
            locationText,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 24, color: Colors.grey.shade300),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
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