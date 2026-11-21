import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';

/// Bayangan teks supaya tulisan di atas foto tetap terbaca.
const List<Shadow> kPhotoTextShadow = [
  Shadow(color: Color(0x59000000), blurRadius: 14),
];

/// Foto layar penuh + lapisan gelap (scrim) hijau. Teks diletakkan di [child].
class PhotoBackground extends StatelessWidget {
  final String asset;
  final Alignment alignment;
  final double zoom;
  final Gradient scrim;
  final Widget? child;

  const PhotoBackground({
    super.key,
    required this.asset,
    required this.scrim,
    this.alignment = Alignment.center,
    this.zoom = 1.0,
    this.child,
  });

  /// Atas sedikit gelap (untuk header), tengah terang, bawah gelap (untuk teks).
  static const LinearGradient bottomScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x730F1F17), Color(0x000F1F17), Color(0x000F1F17), Color(0xCC0F1F17), Color(0xF20F1F17)],
    stops: [0, 0.22, 0.45, 0.72, 1],
  );

  /// Dipakai saat bagian bawah berisi banyak tombol (halaman 3).
  static const LinearGradient strongScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x730F1F17), Color(0x000F1F17), Color(0x590F1F17), Color(0xDB0F1F17), Color(0xF50F1F17)],
    stops: [0, 0.20, 0.38, 0.58, 1],
  );

  /// Gelap merata (layar pilih bahasa dan login).
  static const LinearGradient fullScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x8C0F1F17), Color(0x800F1F17), Color(0xE00F1F17)],
    stops: [0, 0.4, 1],
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: Transform.scale(
            scale: zoom,
            alignment: alignment,
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: alignment,
              // Supaya app tidak error sebelum foto ditambahkan ke assets.
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: AppColors.landingForest),
            ),
          ),
        ),
        DecoratedBox(decoration: BoxDecoration(gradient: scrim)),
        if (child != null) child!,
      ],
    );
  }
}