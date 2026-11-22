import 'dart:async';
import 'package:arabic_tour/core/helper/prayer_time_resolver.dart';
import 'package:flutter/material.dart';

class NextPrayerCard extends StatefulWidget {
  final Map<String, String> times;
  final List<Color> colors;
  final VoidCallback? onOpenPrayer;

  const NextPrayerCard({
    super.key,
    required this.times,
    required this.colors,
    this.onOpenPrayer,
  });

  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<NextPrayerCard> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Sisa waktu ditampilkan per menit, jadi cukup diperbarui tiap 30 detik
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _remainingText(Duration r) {
    if (r.inMinutes == 0) return 'Kurang dari 1 menit lagi';
    final h = r.inHours;
    final m = r.inMinutes % 60;
    return h > 0 ? 'Sisa $h jam $m menit' : 'Sisa $m menit';
  }

  @override
  Widget build(BuildContext context) {
    final next = PrayerTimeResolver.nextPrayer(widget.times, _now);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onOpenPrayer,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: widget.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SHOLAT BERIKUTNYA',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      next.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    next.timeStr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _remainingText(next.remaining),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}