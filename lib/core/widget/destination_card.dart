import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';

class DestinationCard extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback onTap;
  final Color fallbackColor;
  final Color accentColor;

  // Atur tingkat lengkung di sini
  static const double _cardRadius = 12;
  static const double _photoRadius = 8;
  static const double _smallRadius = 6;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.fallbackColor = const Color(0xFF7A4341),
    this.accentColor = const Color(0xFF111111),
  });

  String get _name {
    for (final n in [
      destination.nameId,
      destination.nameEn,
      destination.nameAr,
    ]) {
      if (n != null && n.trim().isNotEmpty) return n;
    }
    return '-';
  }

  String get _subtitle {
    final parts = [
      destination.city,
      destination.province,
    ].where((e) => e != null && e.trim().isNotEmpty).cast<String>();
    return parts.join(', ');
  }

  String get _typeLabel {
    final t = destination.destinationType.replaceAll('_', ' ').trim();
    if (t.isEmpty) return '';
    return t[0].toUpperCase() + t.substring(1);
  }

  String get _price {
    if (destination.ticketPrice <= 0) return 'Gratis';
    final amount = destination.ticketPrice.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    final symbol = destination.currency == 'IDR'
        ? 'Rp '
        : '${destination.currency} ';
    return '$symbol$amount';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(_cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(_cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPhoto()),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                child: _buildInfo(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final url = destination.primaryImageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_photoRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null && url.isNotEmpty)
            Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : Container(color: fallbackColor.withOpacity(0.15)),
              errorBuilder: (_, __, ___) => Container(color: fallbackColor),
            )
          else
            Container(
              color: fallbackColor,
              child: const Icon(Icons.image_outlined, color: Colors.white54),
            ),

          // kategori (kiri) + rating (kanan) dalam satu baris
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                if (_typeLabel.isNotEmpty)
                  Flexible(
                    child: _GlassPill(
                      radius: _smallRadius,
                      child: Text(
                        _typeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                _GlassPill(
                  radius: _smallRadius,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC83D),
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        destination.ratingAvg.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (destination.isFeatured)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(_smallRadius),
                ),
                child: const Text(
                  'Unggulan',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF111111),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111111),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: Color(0xFF9A9A9A)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // Harga: otomatis mengecil kalau kepanjangan, tidak lagi dipotong "..."
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(_smallRadius + 2),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _price,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111111),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(_smallRadius + 2),
              ),
              child: const Icon(
                Icons.north_east_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassPill extends StatelessWidget {
  final Widget child;
  final double radius;
  const _GlassPill({required this.child, required this.radius});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}