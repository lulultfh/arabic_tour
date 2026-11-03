import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Sesuaikan path project kamu

class PrayerRepository {
  final _client = Supabase.instance.client;

  // --- READ FUNCTIONS (User & Admin) ---

  // Mengambil jadwal sholat berdasarkan kota dan tanggal tertentu
  Future<PrayerScheduleModel?> getPrayerScheduleByCityAndDate({
    required String city,
    required DateTime date,
  }) async {
    final formattedDate = date.toIso8601String().split('T')[0];

    final response = await _client
        .from('prayer_schedules')
        .select()
        .ilike('city', '%$city%')
        .eq('schedule_date', formattedDate)
        .maybeSingle();

    if (response == null) return null;
    return PrayerScheduleModel.fromJson(response);
  }

  // Mengambil semua daftar jadwal sholat berdasarkan kota (dengan pagination opsional)
  Future<List<PrayerScheduleModel>> getPrayerSchedulesByCity({
    required String city,
    int page = 0,
    int pageSize = 10,
  }) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;

    final response = await _client
        .from('prayer_schedules')
        .select()
        .ilike('city', '%$city%')
        .order('schedule_date', ascending: true)
        .range(from, to);

    return (response as List)
        .map((v) => PrayerScheduleModel.fromJson(v))
        .toList();
  }

  Future<List<PrayerScheduleModel>> getAllPrayerSchedules() async {
    final response = await _client
        .from('prayer_schedules')
        .select()
        .order('schedule_date', ascending: false)
        .order('city', ascending: true);

    return response
        .map((value) => PrayerScheduleModel.fromJson(value))
        .toList();
  }

  // --- CRUD FUNCTIONS (Admin Role) ---

  // Menambah jadwal sholat baru
  Future<void> addPrayerSchedule(PrayerScheduleModel schedule) async {
    await _client.from('prayer_schedules').insert(schedule.toJson());
  }

  // Memperbarui jadwal sholat berdasarkan ID (UUID)
  Future<void> updatePrayerSchedule(
    String id,
    PrayerScheduleModel schedule,
  ) async {
    await _client
        .from('prayer_schedules')
        .update(schedule.toJson())
        .eq('id', id);
  }

  // Menghapus jadwal sholat berdasarkan ID (UUID)
  Future<void> deletePrayerSchedule(String id) async {
    await _client.from('prayer_schedules').delete().eq('id', id);
  }
}
