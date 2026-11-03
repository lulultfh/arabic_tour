import 'package:arabic_tour/data/models/prayer_schedule.dart';

abstract class PrayerEvent {}

class FetchAllPrayerSchedules extends PrayerEvent {}

// User / Admin: Ambil jadwal berdasarkan kota & tanggal
class FetchPrayerScheduleByCityAndDate extends PrayerEvent {
  final String city;
  final DateTime date;

  FetchPrayerScheduleByCityAndDate({required this.city, required this.date});
}

// User / Admin: Ambil list jadwal berdasarkan kota
class FetchPrayerSchedulesByCityList extends PrayerEvent {
  final String city;
  FetchPrayerSchedulesByCityList(this.city);
}

// Admin: Tambah data jadwal sholat
class AddPrayerScheduleEvent extends PrayerEvent {
  final PrayerScheduleModel schedule;
  AddPrayerScheduleEvent(this.schedule);
}

// Admin: Update data jadwal sholat berdasarkan ID
class UpdatePrayerScheduleEvent extends PrayerEvent {
  final String id;
  final PrayerScheduleModel schedule;

  UpdatePrayerScheduleEvent({required this.id, required this.schedule});
}

// Admin: Hapus data jadwal sholat berdasarkan ID
class DeletePrayerScheduleEvent extends PrayerEvent {
  final String id;
  final String currentCity; // Untuk refresh list setelah hapus
  DeletePrayerScheduleEvent({required this.id, required this.currentCity});
}
