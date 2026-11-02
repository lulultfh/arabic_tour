

import 'package:arabic_tour/data/models/prayer_schedule.dart';

abstract class PrayerState {}

class PrayerInitial extends PrayerState {}

class PrayerLoading extends PrayerState {}

// State ketika data berhasil dimuat (bisa satuan atau list)
class PrayerLoaded extends PrayerState {
  final PrayerScheduleModel? schedule;
  final List<PrayerScheduleModel> schedulesList;
  final bool hasMore;
  final int currentPage;

  PrayerLoaded({
    this.schedule,
    this.schedulesList = const [],
    this.hasMore = true,
    this.currentPage = 0,
  });
}

// State khusus penanda aksi sukses dari Admin (Tambah/Edit/Hapus)
class PrayerActionSuccess extends PrayerState {
  final String message;
  PrayerActionSuccess(this.message);
}

class PrayerError extends PrayerState {
  final String message;
  PrayerError(this.message);
}