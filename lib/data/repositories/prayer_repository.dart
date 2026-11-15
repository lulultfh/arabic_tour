import 'dart:convert';

import 'package:arabic_tour/data/models/prayer_schedule.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart'; // Sesuaikan path project kamu

class PrayerRepository {
  final _client = Supabase.instance.client;

  // --- ALADHAN API (jadwal sholat dari koordinat GPS) ---

  // Metode 20 = Kemenag RI, dipakai bila lokasi di Indonesia.
  // Di negara lain `method` dihilangkan sehingga Aladhan memilih sendiri.
  Future<PrayerScheduleModel> fetchFromAladhan({
    required double latitude,
    required double longitude,
    required DateTime date,
    String city = '',
    String country = '',
  }) async {
    final day =
        '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-${date.year}';

    final uri = Uri.https('api.aladhan.com', '/v1/timings/$day', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      if (country.trim().toLowerCase() == 'indonesia') 'method': '20',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Aladhan mengembalikan status ${response.statusCode}');
    }

    final data =
        (jsonDecode(response.body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    final timings = data['timings'] as Map<String, dynamic>;
    final meta = data['meta'] as Map<String, dynamic>;

    // Aladhan kadang mengirim "04:18 (WIB)"; ambil bagian HH:mm saja
    String time(String key) => (timings[key] as String? ?? '').split(' ').first;

    return PrayerScheduleModel(
      city: city,
      country: country,
      timezone: meta['timezone'] as String? ?? '',
      scheduleDate: DateTime(date.year, date.month, date.day),
      fajr: time('Fajr'),
      sunrise: time('Sunrise'),
      dhuhr: time('Dhuhr'),
      asr: time('Asr'),
      maghrib: time('Maghrib'),
      isha: time('Isha'),
      calculationMethod: (meta['method'] as Map<String, dynamic>?)?['name'],
      source: 'Aladhan',
    );
  }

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
