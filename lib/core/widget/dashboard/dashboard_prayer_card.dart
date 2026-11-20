import 'dart:async';
import 'dart:math' as math;
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_state.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

class DashboardPrayerCard extends StatefulWidget {
  final VoidCallback? onOpenPrayer;
  final VoidCallback? onOpenQibla;

  const DashboardPrayerCard({super.key, this.onOpenPrayer, this.onOpenQibla});

  @override
  State<DashboardPrayerCard> createState() => _DashboardPrayerCardState();
}

class _DashboardPrayerCardState extends State<DashboardPrayerCard> {
  static const Color _primaryBrown = Color(0xFF7A4341);
  static const Color _darkBrown = Color(0xFF4E2A28);

  Timer? _countdownTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _cleanTime(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    final match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(raw);
    if (match != null) {
      final parts = match.group(1)!.split(':');
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return raw.isEmpty ? '--:--' : raw;
  }

  Map<String, String>? _extractFromSchedule(PrayerScheduleModel? schedule) {
    if (schedule == null) return null;
    final json = schedule.toJson();

    final fajr = _cleanTime(json['fajr'] ?? json['subuh']);
    final dhuhr = _cleanTime(json['dhuhr'] ?? json['zuhur'] ?? json['dzuhur']);
    final asr = _cleanTime(json['asr'] ?? json['asar'] ?? json['ashar']);
    final maghrib = _cleanTime(json['maghrib']);
    final isha = _cleanTime(json['isha'] ?? json['isya']);

    if (fajr == '--:--' || dhuhr == '--:--') return null;
    return {
      'Subuh': fajr,
      'Zuhur': dhuhr,
      'Asar': asr,
      'Maghrib': maghrib,
      'Isya': isha,
    };
  }

  Map<String, String> _calculateOfflinePrayerTimes(DateTime date, LatLng loc) {
    final tzOffset = date.timeZoneOffset.inMinutes / 60.0;
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;

    final gamma = (2 * math.pi / 365.0) * (dayOfYear - 1);
    final eqTime =
        229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    final decl =
        0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = loc.latitude * math.pi / 180.0;
    final dhuhrHours =
        12.0 + tzOffset - (loc.longitude / 15.0) - (eqTime / 60.0);

    double hourAngle(double angleDeg) {
      final rad = angleDeg * math.pi / 180.0;
      final cosH =
          (-math.sin(rad) - math.sin(latRad) * math.sin(decl)) /
          (math.cos(latRad) * math.cos(decl));
      final clamped = cosH.clamp(-1.0, 1.0);
      return (math.acos(clamped) * 180.0 / math.pi) / 15.0;
    }

    final asrAngle =
        -math.atan(1.0 / (1.0 + math.tan((latRad - decl).abs()))) *
        180.0 /
        math.pi;

    String fmt(double hours) {
      final normalized = (hours + 24.0) % 24.0;
      final totalMinutes = (normalized * 60).round();
      final h = (totalMinutes ~/ 60) % 24;
      final m = totalMinutes % 60;
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    }

    return {
      'Subuh': fmt(dhuhrHours - hourAngle(20.0) + (2 / 60.0)),
      'Zuhur': fmt(dhuhrHours + (3 / 60.0)),
      'Asar': fmt(dhuhrHours + hourAngle(asrAngle) + (2 / 60.0)),
      'Maghrib': fmt(dhuhrHours + hourAngle(0.833) + (2 / 60.0)),
      'Isya': fmt(dhuhrHours + hourAngle(18.0) + (2 / 60.0)),
    };
  }

  _NextPrayerInfo _resolveNextPrayer(Map<String, String> times) {
    for (final entry in times.entries) {
      final parts = entry.value.split(':');
      if (parts.length != 2) continue;
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      final target = DateTime(_now.year, _now.month, _now.day, h, m);

      if (target.isAfter(_now)) {
        return _NextPrayerInfo(
          name: entry.key,
          timeStr: entry.value,
          remaining: target.difference(_now),
        );
      }
    }

    final fajrStr = times['Subuh'] ?? '04:15';
    final parts = fajrStr.split(':');
    final h = int.tryParse(parts[0]) ?? 4;
    final m = int.tryParse(parts[1]) ?? 15;
    final tomorrowFajr = DateTime(_now.year, _now.month, _now.day + 1, h, m);

    return _NextPrayerInfo(
      name: 'Subuh',
      timeStr: fajrStr,
      remaining: tomorrowFajr.difference(_now),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapsState = context.watch<MapsBloc>().state;
    final fallbackLoc = mapsState is MapsLoadSuccess
        ? mapsState.userLocation
        : const LatLng(-7.7956, 110.3695);

    return BlocBuilder<PrayerTodayBloc, PrayerTodayState>(
      builder: (context, prayerState) {
        final schedule = switch (prayerState) {
          PrayerTodayLoaded s => s.schedule,
          PrayerTodayLoading s => s.previous,
          PrayerTodayError s => s.cached,
          _ => null,
        };

        final times =
            _extractFromSchedule(schedule) ??
            _calculateOfflinePrayerTimes(_now, fallbackLoc);
        final nextPrayer = _resolveNextPrayer(times);

        final h = nextPrayer.remaining.inHours.toString().padLeft(2, '0');
        final m = (nextPrayer.remaining.inMinutes % 60).toString().padLeft(
          2,
          '0',
        );
        final s = (nextPrayer.remaining.inSeconds % 60).toString().padLeft(
          2,
          '0',
        );

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: widget.onOpenPrayer,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [_darkBrown, _primaryBrown],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryBrown.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sholat Berikutnya • ${nextPrayer.timeStr}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  nextPrayer.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '-$h:$m:$s',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: widget.onOpenQibla ?? widget.onOpenPrayer,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.explore_outlined,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Kiblat',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: times.entries.map((entry) {
                      final isNext = entry.key == nextPrayer.name;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isNext
                                ? Colors.white.withValues(alpha: 0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Text(
                                entry.key,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isNext
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isNext
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.value,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isNext
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NextPrayerInfo {
  final String name;
  final String timeStr;
  final Duration remaining;

  const _NextPrayerInfo({
    required this.name,
    required this.timeStr,
    required this.remaining,
  });
}