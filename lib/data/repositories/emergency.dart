import 'package:arabic_tour/data/models/emergency.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EmergencyRepository {
  final SupabaseClient _client;

  EmergencyRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  static const String _table = 'emergency_contacts';

  static const String _columns = 'id, name_ar, name_en, name_id, phone, is_active, created_at, updated_at';

  Future<List<EmergencyContactModel>> getContactsForCity({
    String? city,
    String country = 'Indonesia',
  }) {
    return _guard('memuat kontak darurat', () async {
      var query = _client
          .from(_table)
          .select(_columns)
          .eq('is_active', true)
          .eq('country', country);

      final trimmed = city?.trim() ?? '';
      if (trimmed.isEmpty) {
        query = query.isFilter('city', null);
      } else {
        query = query.or('city.ilike.$trimmed,city.is.null');
      }

      final data = await query
          .order('name_ar', ascending: true);
      return _toList(data);
    });
  }

  Future<List<EmergencyContactModel>> getAllContacts() {
    return _guard('memuat kontak darurat', () async {
      final data = await _client
          .from(_table)
          .select(_columns)
          .order('name_ar', ascending: true);
      return _toList(data);
    });
  }

  Future<EmergencyContactModel?> getContactById(String id) {
    return _guard('memuat kontak darurat', () async {
      final data = await _client
          .from(_table)
          .select(_columns)
          .eq('id', id)
          .maybeSingle();
      if (data == null) return null;
      return EmergencyContactModel.fromJson(data);
    });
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

  Future<void> addContact(
    EmergencyContactModel contact, {
    double? latitude,
    double? longitude,
  }) {
    return _guard('menambah kontak darurat', () async {
      final payload = _payload(contact, latitude, longitude);
      await _client.from(_table).insert(payload);
    });
  }

  Future<void> updateContact(
    String id,
    EmergencyContactModel contact, {
    double? latitude,
    double? longitude,
  }) {
    return _guard('memperbarui kontak darurat', () async {
      final payload = _payload(contact, latitude, longitude);
      await _client.from(_table).update(payload).eq('id', id);
    });
  }

  Future<void> deleteContact(String id) {
    return _guard('menghapus kontak darurat', () async {
      await _client.from(_table).delete().eq('id', id);
    });
  }

  Map<String, dynamic> _payload(
    EmergencyContactModel contact,
    double? latitude,
    double? longitude,
  ) {
    final payload = contact.toJson()..remove('id');
    if (latitude != null && longitude != null) {
      payload['location'] = 'POINT($longitude $latitude)';
    }
    return payload;
  }

  List<EmergencyContactModel> _toList(dynamic data) {
    return (data as List)
        .map((e) => EmergencyContactModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<T> _guard<T>(String action, Future<T> Function() run) async {
    try {
      return await run();
    } on PostgrestException catch (e) {
      throw Exception('Gagal $action: ${e.message}');
    } catch (e) {
      throw Exception('Gagal $action: $e');
    }
  }
}
