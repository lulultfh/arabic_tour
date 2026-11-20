import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:flutter/material.dart';

class FavoriteDestinationCard extends StatelessWidget {
  final DestinationModel destination;
  final VoidCallback onTap;
  final VoidCallback onRemoveFavorite;

  const FavoriteDestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    required this.onRemoveFavorite,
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

  String get _categoryLabel {
    switch (destination.destinationType.trim().toLowerCase()) {
      case 'cultural':
        return 'Budaya';
      case 'culinary':
        return 'Kuliner';
      case 'nature':
        return 'Alam';
      case 'religious':
        return 'Religi';
      case 'shopping':
        return 'Belanja';
      case 'attraction':
        return 'Wisata';
      case 'destination':
        return 'Destinasi';
      default:
        final raw = destination.destinationType.replaceAll('_', ' ').trim();
        if (raw.isEmpty) return '';
        return raw[0].toUpperCase() + raw.substring(1);
    }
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

  (String, bool) get _openingInfo {
    final hours = destination.openingHours;
    final rawStatus = hours['status']?.toString().trim() ?? '';

    if (rawStatus.isNotEmpty) {
      final lower = rawStatus.toLowerCase();
      final isOpen = lower.contains('buka') || lower.contains('24 jam');
      return (rawStatus, isOpen);
    }
    return ('Buka', true);
  }

  @override
  Widget build(BuildContext context) {
    final url = destination.primaryImageUrl;
    final ratingText = destination.ratingAvg
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    final (statusText, isOpen) = _openingInfo;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: (url != null && url.isNotEmpty)
                      ? Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fallbackThumbnail(),
                        )
                      : _fallbackThumbnail(),
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            _name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111111),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: onRemoveFavorite,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.only(left: 4, bottom: 4),
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 20,
                              color: Color(0xFF7A4341),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF888888),
                        ),
                      ),
                    ],

                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          ratingText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF444444),
                          ),
                        ),
                        if (_categoryLabel.isNotEmpty) ...[
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9A9A9A),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              _categoryLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF666666),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _price,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111111),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isOpen
                                ? const Color(0xFF22C55E)
                                : const Color(0xFF9A9A9A),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            statusText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isOpen
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF777777),
                            ),
                          ),
                        ),
                      ],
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

  Widget _fallbackThumbnail() {
    return Container(
      color: const Color(0xFF7A4341).withOpacity(0.15),
      child: const Icon(
        Icons.image_outlined,
        color: Color(0xFF7A4341),
        size: 28,
      ),
    );
  }
}