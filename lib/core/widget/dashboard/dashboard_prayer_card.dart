import 'dart:async';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_state.dart';
import 'package:arabic_tour/core/helper/prayer_time_resolver.dart';
import 'package:arabic_tour/core/helper/prayer_display_helper.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardPrayerCard extends StatefulWidget {
  final VoidCallback? onOpenPrayer;
  final VoidCallback? onOpenQibla;

  const DashboardPrayerCard({super.key, this.onOpenPrayer, this.onOpenQibla});

  @override
  State<DashboardPrayerCard> createState() => _DashboardPrayerCardState();
}

class _DashboardPrayerCardState extends State<DashboardPrayerCard> {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mapsState = context.watch<MapsBloc>().state;
    final fallbackLoc = mapsState is MapsLoadSuccess
        ? mapsState.userLocation
        : PrayerTimeResolver.defaultLocation;

    return BlocBuilder<PrayerTodayBloc, PrayerTodayState>(
      builder: (context, prayerState) {
        final schedule = switch (prayerState) {
          PrayerTodayLoaded s => s.schedule,
          PrayerTodayLoading s => s.previous,
          PrayerTodayError s => s.cached,
          _ => null,
        };

        final times = PrayerTimeResolver.resolveTimes(
          schedule: schedule,
          date: _now,
          location: fallbackLoc,
        );
        final nextPrayer = PrayerTimeResolver.nextPrayer(times, _now);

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
                  colors: [AppColors.landingForest, AppColors.landingMoss],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.landingForest.withValues(alpha: 0.25),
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
                              '${l10n.nextPrayerLabel} • ${nextPrayer.timeStr}',
                              style: const TextStyle(
                                color: AppColors.lightSage,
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
                                  localizedPrayerName(nextPrayer.name, l10n),
                                  style: const TextStyle(
                                    color: AppColors.white,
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
                                    color: AppColors.landingInk.withValues(
                                      alpha: 0.38,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.lightSage.withValues(
                                        alpha: 0.35,
                                      ),
                                      width: 0.6,
                                    ),
                                  ),
                                  child: Text(
                                    '-$h:$m:$s',
                                    style: const TextStyle(
                                      color: AppColors.white,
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
                        color: AppColors.landingInk,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: widget.onOpenQibla ?? widget.onOpenPrayer,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.explore_outlined,
                                  color: AppColors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  l10n.qiblaLabel,
                                  style: TextStyle(
                                    color: AppColors.white,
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
                    color: AppColors.lightSage.withValues(alpha: 0.22),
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
                                ? AppColors.white.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isNext
                                ? Border.all(
                                    color: AppColors.lightSage.withValues(
                                      alpha: 0.45,
                                    ),
                                    width: 0.7,
                                  )
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                localizedPrayerName(entry.key, l10n),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isNext
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isNext
                                      ? AppColors.white
                                      : AppColors.softKhaki,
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
                                  color: isNext
                                      ? AppColors.white
                                      : AppColors.lightSage,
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
