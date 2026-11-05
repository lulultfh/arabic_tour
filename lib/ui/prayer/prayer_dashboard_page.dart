import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/bloc/location/location_bloc.dart';
import 'package:arabic_tour/bloc/location/location_event.dart';
import 'package:arabic_tour/bloc/location/location_state.dart';
import 'package:arabic_tour/bloc/prayer_schedule/prayer_bloc.dart';
import 'package:arabic_tour/bloc/prayer_schedule/prayer_event.dart';
import 'package:arabic_tour/bloc/prayer_schedule/prayer_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/custom_alert_dialog.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/ui/prayer/prayer_form_page.dart';

class PrayerDashboardPage extends StatefulWidget {
  const PrayerDashboardPage({super.key});

  @override
  State<PrayerDashboardPage> createState() => _PrayerDashboardPageState();
}

class _PrayerDashboardPageState extends State<PrayerDashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<PrayerBloc>().add(FetchAllPrayerSchedules());
    context.read<LocationBloc>().add(FetchCurrentLocation());
  }

  // Jadwal hari ini yang cocok dengan kota dari GPS
  PrayerScheduleModel? _todayFor(
    LocationState locationState,
    List<PrayerScheduleModel> schedules,
  ) {
    if (locationState is! LocationLoaded) return null;

    final city = _normalizeCity(locationState.location.city);
    if (city.isEmpty) return null;

    final now = DateTime.now();
    for (final schedule in schedules) {
      final scheduleCity = _normalizeCity(schedule.city);
      final isToday =
          schedule.scheduleDate.year == now.year &&
          schedule.scheduleDate.month == now.month &&
          schedule.scheduleDate.day == now.day;
      final sameCity =
          scheduleCity.isNotEmpty &&
          (city.contains(scheduleCity) || scheduleCity.contains(city));
      if (isToday && sameCity) return schedule;
    }
    return null;
  }

  // "Kota Bandung" / "Kabupaten Bogor" -> "bandung" / "bogor"
  String _normalizeCity(String city) {
    return city
        .toLowerCase()
        .replaceFirst(RegExp(r'^(kota|kabupaten|kab\.?)\s+'), '')
        .trim();
  }

  Future<void> _openForm({PrayerScheduleModel? schedule}) async {
    final result = await Navigator.push<PrayerScheduleModel>(
      context,
      MaterialPageRoute(builder: (_) => PrayerFormPage(schedule: schedule)),
    );

    if (!mounted || result == null) return;

    if (result.id == null) {
      context.read<PrayerBloc>().add(AddPrayerScheduleEvent(result));
    } else {
      context.read<PrayerBloc>().add(
        UpdatePrayerScheduleEvent(id: result.id!, schedule: result),
      );
    }
  }

  Future<void> _deleteSchedule(PrayerScheduleModel schedule) async {
    final confirmed = await CustomAlertDialog.showDeleteDialog(
      context: context,
      title: 'Hapus jadwal?',
      content: 'Jadwal ${schedule.city} akan dihapus dari database.',
    );

    if (confirmed == true && mounted && schedule.id != null) {
      context.read<PrayerBloc>().add(
        DeletePrayerScheduleEvent(id: schedule.id!, currentCity: schedule.city),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrayerBloc, PrayerState>(
      listener: (context, state) {
        if (state is PrayerActionSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
        if (state is PrayerError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final schedules = state is PrayerLoaded
            ? state.schedulesList
            : <PrayerScheduleModel>[];

        return BlocBuilder<LocationBloc, LocationState>(
          builder: (context, locationState) {
            final today = _todayFor(locationState, schedules);

            return Scaffold(
              backgroundColor: AppColors.lightSage,
              appBar: AppBar(
                backgroundColor: AppColors.darkRed,
                foregroundColor: AppColors.white,
                title: const Text('Prayer Schedule'),
                actions: [
                  IconButton(
                    tooltip: 'Muat ulang',
                    onPressed: () {
                      context.read<PrayerBloc>().add(FetchAllPrayerSchedules());
                      context.read<LocationBloc>().add(FetchCurrentLocation());
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              floatingActionButton: FloatingActionButton.extended(
                backgroundColor: AppColors.mediumBrown,
                foregroundColor: AppColors.white,
                onPressed: state is PrayerLoading ? null : () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
              body: state is PrayerLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _ScheduleContent(
                      schedules: schedules,
                      today: today,
                      locationState: locationState,
                      onRefreshLocation: () => context.read<LocationBloc>().add(
                        FetchCurrentLocation(),
                      ),
                      onOpenSettings: (appSettings) => context
                          .read<LocationBloc>()
                          .add(OpenLocationSettings(appSettings: appSettings)),
                      onEdit: _openForm,
                      onDelete: _deleteSchedule,
                    ),
            );
          },
        );
      },
    );
  }
}

class _ScheduleContent extends StatelessWidget {
  final List<PrayerScheduleModel> schedules;
  final PrayerScheduleModel? today;
  final LocationState locationState;
  final VoidCallback onRefreshLocation;
  final void Function(bool appSettings) onOpenSettings;
  final Future<void> Function({PrayerScheduleModel? schedule}) onEdit;
  final Future<void> Function(PrayerScheduleModel schedule) onDelete;

  const _ScheduleContent({
    required this.schedules,
    required this.today,
    required this.locationState,
    required this.onRefreshLocation,
    required this.onOpenSettings,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final today = this.today;
    final location = locationState is LocationLoaded
        ? (locationState as LocationLoaded).location
        : null;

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
        _LocationCard(
          state: locationState,
          onRefresh: onRefreshLocation,
          onOpenSettings: onOpenSettings,
        ),
        const SizedBox(height: 16),
        if (today != null) ...[
          Text(
            '${today.city} • ${_formatDate(today.scheduleDate)}',
            style: const TextStyle(color: AppColors.mediumBrown),
          ),
          const SizedBox(height: 8),
          _TodayScheduleCard(schedule: today),
        ] else if (location != null)
          Text(
            location.city.isEmpty
                ? 'Nama kota tidak terdeteksi dari GPS'
                : 'Belum ada jadwal hari ini untuk ${location.city}',
            style: const TextStyle(color: AppColors.mediumBrown),
          ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Semua jadwal',
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.darkOlive,
              ),
            ),
            Text(
              '${schedules.length} jadwal',
              style: const TextStyle(color: AppColors.mediumBrown),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (schedules.isEmpty)
          const _EmptySchedule()
        else
          ...schedules.map(
            (schedule) => _ScheduleTile(
              schedule: schedule,
              onEdit: () => onEdit(schedule: schedule),
              onDelete: () => onDelete(schedule),
            ),
          ),
        const SizedBox(height: 80),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _LocationCard extends StatelessWidget {
  final LocationState state;
  final VoidCallback onRefresh;
  final void Function(bool appSettings) onOpenSettings;

  const _LocationCard({
    required this.state,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final current = state;
    final isLoading = current is LocationInitial || current is LocationLoading;

    IconData icon = Icons.location_on_outlined;
    String title;
    String? subtitle;
    String? actionLabel;
    VoidCallback? onAction;

    if (isLoading) {
      title = 'Mencari lokasi...';
    } else if (current is LocationLoaded) {
      final location = current.location;
      title = location.city.isEmpty ? 'Lokasi ditemukan' : location.city;
      subtitle = location.country.isEmpty
          ? '${location.latitude.toStringAsFixed(4)}, '
                '${location.longitude.toStringAsFixed(4)}'
          : location.country;
    } else if (current is LocationServiceDisabled) {
      icon = Icons.location_disabled_outlined;
      title = 'GPS tidak aktif';
      subtitle = 'Aktifkan GPS untuk melihat jadwal sesuai lokasi';
      actionLabel = 'Aktifkan';
      onAction = () => onOpenSettings(false);
    } else if (current is LocationPermissionDenied) {
      icon = Icons.location_off_outlined;
      title = 'Izin lokasi ditolak';
      subtitle = current.permanent
          ? 'Izinkan akses lokasi lewat pengaturan aplikasi'
          : 'Izin lokasi dibutuhkan untuk jadwal sesuai lokasi';
      actionLabel = current.permanent ? 'Pengaturan' : 'Izinkan';
      onAction = current.permanent ? () => onOpenSettings(true) : onRefresh;
    } else {
      icon = Icons.error_outline;
      title = 'Gagal mendapatkan lokasi';
      subtitle = current is LocationError ? current.message : null;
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
            if (actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel))
            else if (current is LocationLoaded)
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

class _ScheduleTile extends StatelessWidget {
  final PrayerScheduleModel schedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScheduleTile({
    required this.schedule,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.lightSage,
          child: const Icon(Icons.mosque_outlined, color: AppColors.darkOlive),
        ),
        title: Text(
          schedule.city,
          style: const TextStyle(
            color: AppColors.darkOlive,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${schedule.scheduleDate.day}/${schedule.scheduleDate.month}/${schedule.scheduleDate.year}'
          ' • ${schedule.fajr} - ${schedule.isha}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.event_busy, size: 44, color: AppColors.earthTan),
            const SizedBox(height: 12),
            Text(
              'Belum ada jadwal',
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.darkOlive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
