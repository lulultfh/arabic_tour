import 'package:arabic_tour/data/models/mosque.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MosqueRepository {
  final _client = Supabase.instance.client;

  // --- READ FUNCTIONS (User & Admin) ---

  Future<List<MosqueModel>> getAllMosques({
    bool onlyActive = true,
    int page = 0,
    int pageSize = 10,
  }) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;
    late PostgrestList response;

    if (onlyActive) {
      response = await _client
          .from('mosques')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .range(from, to);
    } else {
      response = await _client
          .from('mosques')
          .select()
          .order('created_at', ascending: false)
          .range(from, to);
    }
    return response.map((v) => MosqueModel.fromJson(v)).toList();
  }

  // Pencarian masjid berdasarkan nama atau kota
  Future<List<MosqueModel>> searchMosques(String query) async {
    final response = await _client
        .from('mosques')
        .select()
        .or('name_en.ilike.%$query%,name_id.ilike.%$query%,city.ilike.%$query%')
        .eq('is_active', true)
        .order('name_en', ascending: true);

    return (response as List).map((v) => MosqueModel.fromJson(v)).toList();
  }

  Future<bool> isCurrentUserAdmin() async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) return false;
      final data = await _client
          .from('profiles')
          .select('role')
          .eq('id', uid)
          .maybeSingle();
      return data?['role'] == 'admin';
    } catch (_) {
      return false;
    }
  }

  // --- CRUD FUNCTIONS (Admin Role) ---

  Future<void> addMosque(MosqueModel mosque) async {
    await _client.from('mosques').insert(mosque.toJson());
  }

  Future<void> updateMosque(String id, MosqueModel mosque) async {
    await _client
        .from('mosques')
        .update(mosque.toJson())
        .eq('id', id);
  }

  Future<void> deleteMosque(String id) async {
    await _client
        .from('mosques')
        .delete()
        .eq('id', id);
  }

  // Bulk delete untuk fitur ceklis (seperti kelola jadwal sholat)
  Future<void> deleteMultipleMosques(List<String> ids) async {
    if (ids.isEmpty) return;
    await _client.from('mosques').delete().inFilter('id', ids);
  }
}
