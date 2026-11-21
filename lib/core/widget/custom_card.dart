import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final String? imageUrl;
  final Color fallbackColor;
  final VoidCallback onTap;
  final double borderRadius;

  const CustomCard({
    super.key,
    this.imageUrl,
    required this.fallbackColor,
    required this.onTap,
    this.borderRadius = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: fallbackColor,
          borderRadius: BorderRadius.circular(borderRadius),
          image: imageUrl != null && imageUrl!.isNotEmpty
              ? DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover)
              : null,
        ),
      ),
    );
  }
}