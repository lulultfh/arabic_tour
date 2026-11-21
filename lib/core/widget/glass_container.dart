import 'dart:ui';

import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';

const bool kUseGlass = false;

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final double borderWidth;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 24,
    this.padding,
    this.blur = 20,
    this.opacity = 0.14,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    if (!kUseGlass) {
      final flat = opacity >= 0.2 ? AppColors.landingMoss : AppColors.landingForest;
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: flat.withOpacity(0.92),
            borderRadius: radius,
            border: Border.all(
              color: borderColor ?? AppColors.lightSage.withOpacity(0.30),
              width: borderWidth,
            ),
          ),
          child: child,
        ),
      );
    }

    final lower = (opacity - 0.04).clamp(0.0, 1.0).toDouble();
    final upper = (opacity + 0.04).clamp(0.0, 1.0).toDouble();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(upper),
                  Colors.white.withOpacity(lower),
                ],
              ),
              border: Border.all(
                color: borderColor ?? Colors.white.withOpacity(0.28),
                width: borderWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool isSelected;
  final Color? selectedColor;
  final bool lightSurface;
  final double height;
  final EdgeInsetsGeometry padding;

  const GlassPill({
    super.key, 
    required this.child, 
    this.onTap,
    this.isSelected = false,
    this.selectedColor,
    this.lightSurface = false,
    this.height = 38,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);

    if (lightSurface) {
      final activeBg = selectedColor ?? const Color(0xFF7A4341);
      return ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: height,
            decoration: BoxDecoration(
              color: isSelected
                  ? activeBg
                  : Colors.white.withOpacity(0.78),
              borderRadius: radius,
              border: Border.all(
                color: isSelected
                    ? activeBg
                    : const Color(0xFFD6CEC8).withOpacity(0.85),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isSelected ? 0.08 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: padding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [child],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return GlassContainer(
      height: height,
      borderRadius: height / 2,
      blur: 16,
      borderColor: isSelected
          ? (selectedColor ?? AppColors.lightSage)
          : null,
      child: Material(
        color: isSelected
            ? (selectedColor ?? AppColors.mediumBrown).withOpacity(0.35)
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [child],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: GlassContainer(
        width: double.infinity,
        height: height,
        borderRadius: height / 2,
        borderColor: AppColors.lightSage.withOpacity(0.5),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.lightSage, size: 22),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.lightSage,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}