import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arabic_tour/data/repositories/prayer_repository.dart';
import 'prayer_event.dart';
import 'prayer_state.dart';

class PrayerBloc extends Bloc<PrayerEvent, PrayerState> {
  final PrayerRepository repository;

  PrayerBloc({required this.repository}) : super(PrayerInitial()) {
    on<FetchAllPrayerSchedules>((event, emit) async {
      emit(PrayerLoading());
      try {
        final schedules = await repository.getAllPrayerSchedules();
        emit(PrayerLoaded(schedulesList: schedules, hasMore: false));
      } catch (e) {
        emit(PrayerError("Gagal memuat jadwal sholat: $e"));
      }
    });

    // 1. Fetch by City & Date
    on<FetchPrayerScheduleByCityAndDate>((event, emit) async {
      emit(PrayerLoading());
      try {
        final schedule = await repository.getPrayerScheduleByCityAndDate(
          city: event.city,
          date: event.date,
        );

        if (schedule != null) {
          emit(PrayerLoaded(schedule: schedule));
        } else {
          emit(
            PrayerError(
              "Jadwal sholat untuk kota ${event.city} pada tanggal tersebut tidak ditemukan.",
            ),
          );
        }
      } catch (e) {
        emit(PrayerError("Gagal memuat jadwal sholat: $e"));
      }
    });

    // 2. Fetch List by City
    on<FetchPrayerSchedulesByCityList>((event, emit) async {
      emit(PrayerLoading());
      try {
        final list = await repository.getPrayerSchedulesByCity(
          city: event.city,
        );
        emit(PrayerLoaded(schedulesList: list));
      } catch (e) {
        emit(PrayerError("Gagal memuat daftar jadwal sholat: $e"));
      }
    });

    // 3. Add Schedule (Admin)
    on<AddPrayerScheduleEvent>((event, emit) async {
      emit(PrayerLoading());
      try {
        await repository.addPrayerSchedule(event.schedule);
        emit(PrayerActionSuccess("Jadwal sholat berhasil ditambahkan"));
        // Refresh data list kota terkait
        add(FetchAllPrayerSchedules());
      } catch (e) {
        emit(PrayerError("Gagal menambah jadwal sholat: $e"));
      }
    });

    // 4. Update Schedule (Admin)
    on<UpdatePrayerScheduleEvent>((event, emit) async {
      emit(PrayerLoading());
      try {
        await repository.updatePrayerSchedule(event.id, event.schedule);
        emit(PrayerActionSuccess("Jadwal sholat berhasil diperbarui"));
        // Refresh data list kota terkait
        add(FetchAllPrayerSchedules());
      } catch (e) {
        emit(PrayerError("Gagal memperbarui jadwal sholat: $e"));
      }
    });

    // 5. Delete Schedule (Admin)
    on<DeletePrayerScheduleEvent>((event, emit) async {
      emit(PrayerLoading());
      try {
        await repository.deletePrayerSchedule(event.id);
        emit(PrayerActionSuccess("Jadwal sholat berhasil dihapus"));
        // Refresh data list kota terkait
        add(FetchAllPrayerSchedules());
      } catch (e) {
        emit(PrayerError("Gagal menghapus jadwal sholat: $e"));
      }
    });
  }
}
