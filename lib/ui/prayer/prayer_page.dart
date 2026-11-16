import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'package:arabic_tour/core/widget/prayer_schedule_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_bloc.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_event.dart';
import 'package:arabic_tour/bloc/prayer_today/prayer_today_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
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
  // Kota hasil reverse geocoding dari koordinat MapsBloc
  GpsPlace? _place;
  bool _resolving = false;

  @override
  void initState() {
    // super.initState();

    // // MapsBloc sudah dimuat saat app start; muat lagi hanya bila belum ada hasil
    // final mapsState = context.read<MapsBloc>().state;
    // if (mapsState is MapsLoadSuccess) {
    //   _resolvePlace(mapsState);
    // } else if (mapsState is! MapsLoadInProgress) {
    //   context.read<MapsBloc>().add(const LoadMapsData());
    // }
    super.initState();

  final mapsState = context.read<MapsBloc>().state;
  // Jika belum ada data dan tidak sedang loading, minta load GPS
  if (mapsState is! MapsLoadSuccess && mapsState is! MapsLoadInProgress) {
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

    // Jadwal diambil dari Aladhan berdasarkan koordinat; nama kota hanya label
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
    return BlocListener<MapsBloc, MapsState>(
      listenWhen: (previous, current) => current is MapsLoadSuccess,
      listener: (context, state) => _resolvePlace(state as MapsLoadSuccess),
      child: BlocBuilder<MapsBloc, MapsState>(
        builder: (context, mapsState) {
          return BlocBuilder<PrayerTodayBloc, PrayerTodayState>(
            builder: (context, todayState) {
              return Scaffold(
                backgroundColor: AppColors.lightSage,
                appBar: AppBar(
                  backgroundColor: AppColors.darkRed,
                  foregroundColor: AppColors.white,
                  title: const Text('Prayer Schedule'),
                  actions: [
                    IconButton(
                      tooltip: 'Tambah Jadwal',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManagePrayerPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                    ),
                    IconButton(
                      tooltip: 'Muat ulang',
                      onPressed: () =>
                          context.read<MapsBloc>().add(const LoadMapsData()),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                body: _ScheduleContent(
                  todayState: todayState,
                  mapsState: mapsState,
                  place: _place,
                  resolving: _resolving,
                  onRefreshLocation: () =>
                      context.read<MapsBloc>().add(const LoadMapsData()),
                  onOpenSettings: Geolocator.openAppSettings,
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
  final VoidCallback onRefreshLocation;
  final VoidCallback onOpenSettings;

  const _ScheduleContent({
    required this.todayState,
    required this.mapsState,
    required this.place,
    required this.resolving,
    required this.onRefreshLocation,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Jadwal sholat',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.darkOlive,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.darkOlive,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QiblaPage()),
                ),
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Qiblat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.darkOlive,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MosqueManagePage()),
                ),
                icon: const Icon(Icons.mosque_outlined),
                label: const Text('Kelola Masjid'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _LocationCard(
          state: mapsState,
          place: place,
          resolving: resolving,
          onRefresh: onRefreshLocation,
          onOpenSettings: onOpenSettings,
        ),
        const SizedBox(height: 16),
        ..._todaySection(),
        const SizedBox(height: 80),
      ],
    );
  }

  // Jadwal hari ini dari Aladhan (atau simpanan terakhir saat offline)
  List<Widget> _todaySection() {
    final state = todayState;

    PrayerScheduleModel? schedule;
    String? notice;
    var loading = false;
    var isError = false;

    if (state is PrayerTodayLoaded) {
      schedule = state.schedule;
      if (state.fromCache) notice = 'Jadwal tersimpan, sedang diperbarui...';
    } else if (state is PrayerTodayLoading) {
      schedule = state.previous;
      loading = true;
    } else if (state is PrayerTodayError) {
      schedule = state.cached;
      notice = state.message;
      isError = true;
    }

    if (schedule == null) {
      if (loading) {
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      }
      if (isError) {
        return [
          Text(notice ?? '', style: const TextStyle(color: AppColors.error)),
        ];
      }
      return const [];
    }

    final city = schedule.city.isNotEmpty ? schedule.city : place?.city ?? '';
    final title = city.isEmpty
        ? _formatDate(schedule.scheduleDate)
        : '$city • ${_formatDate(schedule.scheduleDate)}';

    return [
      if (loading) ...[
        const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: 8),
      ],
      Text(title, style: const TextStyle(color: AppColors.mediumBrown)),
      const SizedBox(height: 8),
      _TodayScheduleCard(schedule: schedule),
      if (notice != null) ...[
        const SizedBox(height: 6),
        Text(
          isError ? '$notice Menampilkan jadwal terakhir.' : notice,
          style: TextStyle(
            fontSize: 12,
            color: isError ? AppColors.error : AppColors.mediumBrown,
          ),
        ),
      ],
      const SizedBox(height: 4),
      Text(
        'Sumber: ${schedule.source ?? 'Aladhan'}'
        '${schedule.calculationMethod == null ? '' : ' • ${schedule.calculationMethod}'}',
        style: const TextStyle(fontSize: 11, color: AppColors.mediumBrown),
      ),
    ];
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _LocationCard extends StatelessWidget {
  final MapsState state;
  final GpsPlace? place;
  final bool resolving;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  const _LocationCard({
    required this.state,
    required this.place,
    required this.resolving,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final current = state;
    final isLoading =
        current is MapsInitial || current is MapsLoadInProgress || resolving;

    IconData icon = Icons.location_on_outlined;
    String title;
    String? subtitle;
    String? actionLabel;
    VoidCallback? onAction;

    if (isLoading) {
      title = 'Mencari lokasi...';
    } else if (current is MapsLoadSuccess) {
      final city = place?.city ?? '';
      final country = place?.country ?? '';
      title = city.isEmpty ? 'Lokasi ditemukan' : city;
      subtitle = country.isEmpty
          ? '${current.userLocation.latitude.toStringAsFixed(4)}, '
                '${current.userLocation.longitude.toStringAsFixed(4)}'
          : country;
    } else {
      icon = Icons.location_off_outlined;
      title = 'Gagal mendapatkan lokasi';
      subtitle = current is MapsLoadFailure ? current.errorMessage : null;
      actionLabel = 'Coba lagi';
      onAction = onRefresh;
    }

    return Card(
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: AppColors.darkOlive),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.darkOlive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.mediumBrown,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (actionLabel != null) ...[
              TextButton(onPressed: onAction, child: Text(actionLabel)),
              IconButton(
                tooltip: 'Pengaturan lokasi',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined, size: 20),
              ),
            ] else if (current is MapsLoadSuccess && !resolving)
              IconButton(
                tooltip: 'Perbarui lokasi',
                onPressed: onRefresh,
                icon: const Icon(Icons.my_location, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayScheduleCard extends StatelessWidget {
  final PrayerScheduleModel schedule;

  const _TodayScheduleCard({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.darkOlive,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            _PrayerTime(label: 'Subuh', time: schedule.fajr),
            _PrayerTime(label: 'Zuhur', time: schedule.dhuhr),
            _PrayerTime(label: 'Asar', time: schedule.asr),
            _PrayerTime(label: 'Maghrib', time: schedule.maghrib),
            _PrayerTime(label: 'Isya', time: schedule.isha),
          ],
        ),
      ),
    );
  }
}

class _PrayerTime extends StatelessWidget {
  final String label;
  final String time;

  const _PrayerTime({required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.softKhaki)),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
