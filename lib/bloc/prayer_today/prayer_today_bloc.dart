import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'prayer_today_event.dart';
import 'prayer_today_state.dart';

// Jadwal sholat hari ini dari Aladhan. Hasil terakhir disimpan (HydratedBloc)
// supaya tetap tampil saat offline.
class PrayerTodayBloc extends HydratedBloc<PrayerTodayEvent, PrayerTodayState> {
  final PrayerRepository repository;

  PrayerTodayBloc({required this.repository}) : super(PrayerTodayInitial()) {
    on<FetchPrayerByGps>((event, emit) async {
      final previous = _lastSchedule;
      emit(PrayerTodayLoading(previous: previous));
      try {
        final schedule = await repository.fetchFromAladhan(
          latitude: event.latitude,
          longitude: event.longitude,
          date: DateTime.now(),
          city: event.city,
          country: event.country,
        );
        emit(PrayerTodayLoaded(schedule));
      } catch (_) {
        emit(
          PrayerTodayError(
            'Gagal memuat jadwal sholat. Periksa koneksi internet.',
            cached: previous,
          ),
        );
      }
    });
  }

  PrayerScheduleModel? get _lastSchedule {
    final current = state;
    if (current is PrayerTodayLoaded) return current.schedule;
    if (current is PrayerTodayLoading) return current.previous;
    if (current is PrayerTodayError) return current.cached;
    return null;
  }

  // Hanya state Loaded yang disimpan; null = tidak menimpa data tersimpan
  @override
  Map<String, dynamic>? toJson(PrayerTodayState state) {
    if (state is! PrayerTodayLoaded) return null;
    return {'schedule': state.schedule.toJson()};
  }

  @override
  PrayerTodayState? fromJson(Map<String, dynamic> json) {
    try {
      final schedule = PrayerScheduleModel.fromJson(
        Map<String, dynamic>.from(json['schedule'] as Map),
      );
      return PrayerTodayLoaded(schedule, fromCache: true);
    } catch (_) {
      return null;
    }
  }
}
