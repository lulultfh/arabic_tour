import 'package:arabic_tour/data/models/prayer_schedule.dart';

abstract class PrayerTodayState {}

class PrayerTodayInitial extends PrayerTodayState {}

class PrayerTodayLoading extends PrayerTodayState {
  final PrayerScheduleModel? previous;
  PrayerTodayLoading({this.previous});
}

class PrayerTodayLoaded extends PrayerTodayState {
  final PrayerScheduleModel schedule;
  final bool fromCache;
  PrayerTodayLoaded(this.schedule, {this.fromCache = false});
}

class PrayerTodayError extends PrayerTodayState {
  final String message;
  final PrayerScheduleModel? cached;
  PrayerTodayError(this.message, {this.cached});
}
