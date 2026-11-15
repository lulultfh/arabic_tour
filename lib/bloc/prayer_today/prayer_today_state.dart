import 'package:arabic_tour/data/models/prayer_schedule.dart';

abstract class PrayerTodayState {}

class PrayerTodayInitial extends PrayerTodayState {}

class PrayerTodayLoading extends PrayerTodayState {
  // Jadwal terakhir (bila ada) supaya tampilan tidak kosong saat memuat ulang
  final PrayerScheduleModel? previous;
  PrayerTodayLoading({this.previous});
}

class PrayerTodayLoaded extends PrayerTodayState {
  final PrayerScheduleModel schedule;
  // True bila data hasil simpanan (belum diperbarui dari Aladhan)
  final bool fromCache;
  PrayerTodayLoaded(this.schedule, {this.fromCache = false});
}

class PrayerTodayError extends PrayerTodayState {
  final String message;
  final PrayerScheduleModel? cached;
  PrayerTodayError(this.message, {this.cached});
}
