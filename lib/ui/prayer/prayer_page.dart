import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_event.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_state.dart';
import 'package:arabic_tour/core/helper/prayer_time_resolver.dart';
import 'package:arabic_tour/core/helper/prayer_display_helper.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:arabic_tour/core/widget/next_prayer_card.dart';
import 'package:arabic_tour/data/repositories/mosque_repository.dart';
import 'package:arabic_tour/ui/prayer/prayer_form_page.dart';
import 'package:arabic_tour/ui/mosque/mosque_manage_page.dart';
import 'package:arabic_tour/ui/prayer/prayer_manage_page.dart';
import 'package:arabic_tour/ui/qibla/qibla_page.dart';

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});

  @override
  State<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  GpsPlace? _place;
  bool _resolving = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();

    MosqueRepository().isCurrentUserAdmin().then((admin) {
      if (mounted) setState(() => _isAdmin = admin);
    });

  final mapsState = context.read<MapsBloc>().state;
  if (mapsState is MapsLoadSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resolvePlace(mapsState);
      });
    } else if (mapsState is! MapsLoadSuccess) {
    context.read<MapsBloc>().add(const LoadMapsData());
  }
  }

  Future<void> _resolvePlace(MapsLoadSuccess state) async {
    setState(() => _resolving = true);
    final place = await reverseGeocodeCity(state.userLocation);
    if (!mounted) return;
    setState(() {
      _place = place;
      _resolving = false;
    });

    context.read<PrayerTodayBloc>().add(
      FetchPrayerByGps(
        latitude: state.userLocation.latitude,
        longitude: state.userLocation.longitude,
        city: place.city,
        country: place.country,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<MapsBloc, MapsState>(
      listenWhen: (previous, current) => current is MapsLoadSuccess,
      listener: (context, state) => _resolvePlace(state as MapsLoadSuccess),
      child: BlocBuilder<MapsBloc, MapsState>(
        builder: (context, mapsState) {
          return BlocBuilder<PrayerTodayBloc, PrayerTodayState>(
            builder: (context, todayState) {
              return Scaffold(
                backgroundColor: AppColors.pageBackground,
                appBar: AppBar(
                  backgroundColor: AppColors.pageBackground,
                  foregroundColor: AppColors.darkOlive,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  actions: [
                    IconButton(
                      tooltip: l10n.addPrayerSchedule,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ManagePrayerPage(),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      tooltip: l10n.refreshLocation,
                      onPressed: () =>
                          context.read<MapsBloc>().add(const LoadMapsData()),
                      icon: const Icon(Icons.refresh),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: _ScheduleContent(
                  todayState: todayState,
                  mapsState: mapsState,
                  place: _place,
                  resolving: _resolving,
                  isAdmin: _isAdmin,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ScheduleContent extends StatelessWidget {
  final PrayerTodayState todayState;
  final MapsState mapsState;
  final GpsPlace? place;
  final bool resolving;
  final bool isAdmin;

  const _ScheduleContent({
    required this.todayState,
    required this.mapsState,
    required this.place,
    required this.resolving,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schedule = switch (todayState) {
      PrayerTodayLoaded s => s.schedule,
      PrayerTodayLoading s => s.previous,
      PrayerTodayError s => s.cached,
      _ => null,  
    };
    final mapsSuccess = mapsState;
    final location = mapsSuccess is MapsLoadSuccess
        ? mapsSuccess.userLocation
        : PrayerTimeResolver.defaultLocation;
    final times = PrayerTimeResolver.resolveTimes(
      schedule: schedule,
      date: DateTime.now(),
      location: location,
    );

    final loading = todayState is PrayerTodayLoading;
    final notice = switch (todayState) {
      PrayerTodayLoaded s when s.fromCache => l10n.cachedPrayerScheduleUpdating,
      PrayerTodayError s => s.message,
      _ => null,
    };
    final sunrise = PrayerTimeResolver.sunriseFrom(schedule);
    final displayTimes = PrayerTimeResolver.withSunrise(times, sunrise);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
      children: [
        Text(
          l10n.prayerScheduleTitle,
          style: AppTextStyles.displayLarge.copyWith(fontSize: 32, height: 1.2, color: AppColors.darkOlive,),
        ),
        const SizedBox(height: 8),
        _LocationLine(mapsState: mapsState, place: place, resolving: resolving),
        const SizedBox(height: 20),
        NextPrayerCard(
          times: times,
          colors: const [AppColors.landingForest, AppColors.landingMoss],
        ),
        const SizedBox(height: 14),
        _PrayerList(times: times, display: displayTimes),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _DarkButton(
                icon: Icons.explore_outlined,
                label: l10n.qiblaLabel,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QiblaPage()),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DarkButton(
                icon: Icons.mosque_outlined,
                label: isAdmin ? l10n.manageMosques : l10n.searchMosques,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MosqueManagePage(isAdmin: isAdmin),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (loading)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppColors.oliveGreen,
            backgroundColor: AppColors.landingMoss,
          ),
        if (notice != null)
          Text(
            notice,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.oliveGreen),
          ),
        const SizedBox(height: 6),
        Text(
          schedule == null
              ? l10n.offlinePrayerEstimate
              : '${l10n.sourceNameLabel(schedule.source ?? 'Aladhan')}'
                    '${schedule.calculationMethod == null ? '' : ' • ${schedule.calculationMethod}'}',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.oliveGreen),
        ),
      ],
    );
  }
}

class _LocationLine extends StatelessWidget {
  final MapsState mapsState;
  final GpsPlace? place;
  final bool resolving;

  const _LocationLine({
    required this.mapsState,
    required this.place,
    required this.resolving,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String label;
    if (resolving ||
        mapsState is MapsInitial ||
        mapsState is MapsLoadInProgress) {
      label = l10n.searchingLocation;
    } else if (mapsState is MapsLoadSuccess) {
      label =
          '${place?.city ?? l10n.locationFound} • ${_formatDate(DateTime.now())}';
    } else {
      label = l10n.locationUnavailable;
    }

    return Row(
      children: [
        const Icon(Icons.location_on_outlined, size: 16, color: AppColors.oliveGreen),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.oliveGreen),
          ),
        ),
      ],
    );
  }
}

class _PrayerList extends StatefulWidget {
  final Map<String, String> times;
  final Map<String, String> display; 

  const _PrayerList({required this.times, required this.display});

  @override
  State<_PrayerList> createState() => _PrayerListState();
}

class _PrayerListState extends State<_PrayerList> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nextName =
        PrayerTimeResolver.nextPrayer(widget.times, DateTime.now()).name;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.landingForest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          for (final entry in widget.display.entries)
            _PrayerRow(
              name: entry.key,
              time: entry.value,
              active: entry.key == nextName,
            ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final String name;
  final String time;
  final bool active;

  const _PrayerRow({
    required this.name,
    required this.time,
    required this.active,
  });

  IconData get _icon => switch (name) {
        'Subuh' => Icons.nightlight_outlined,
        'Syuruq' => Icons.light_mode_outlined,
        'Zuhur' => Icons.wb_sunny_outlined,
        'Asar' => Icons.wb_twilight,
        'Maghrib' => Icons.wb_twilight_outlined,
        _ => Icons.dark_mode_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = active ? AppColors.white : AppColors.softKhaki;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: active ? AppColors.landingMoss : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(_icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              localizedPrayerName(name, l10n),
              style: AppTextStyles.buttonText.copyWith(
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (active) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.lightSage, width: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.nextLabel,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.white),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            time,
            style: AppTextStyles.titleMedium.copyWith(
              color: active ? AppColors.white : AppColors.lightSage,
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _DarkButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.landingInk,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}