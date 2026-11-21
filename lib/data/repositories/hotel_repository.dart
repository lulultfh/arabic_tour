import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/hotel_menu_item_models.dart';
import 'package:flutter/foundation.dart';
import '../models/hotel_model.dart';

class HotelRepository {
  final _supabase = SupabaseServices.client;

  String? _resolveProfileId(String? profileId) {
    return profileId ?? _supabase.auth.currentUser?.id;
  }

  /// Mengambil daftar hotel aktif (dengan opsi filter & pencarian) serta
  /// menggabungkan status `isFavorite` jika user login / `profileId` tersedia.
  Future<List<HotelModel>> getHotels({
    String? profileId,
    String? searchQuery,
    String? city,
    bool? halalBreakfastOnly,
    bool? familyRoomOnly,
    bool? prayerFacilitiesOnly,
    bool featuredFirst = false,
    bool includeInactive = false,
  }) async {
    try {
      var query = _supabase
          .from('hotels')
          .select();
      
      if(!includeInactive){
        query = query.eq('is_active', true);
      }

      if (city != null && city.trim().isNotEmpty) {
        query = query.ilike('city', '%${city.trim()}%');
      }

      if (halalBreakfastOnly == true) {
        query = query.eq('halal_breakfast', true);
      }

      if (familyRoomOnly == true) {
        query = query.eq('family_room_available', true);
      }

      if (prayerFacilitiesOnly == true) {
        query = query.not('prayer_facilities', 'is', null);
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim();
        query = query.or(
          'name_ar.ilike.%$q%,name_en.ilike.%$q%,name_id.ilike.%$q%,city.ilike.%$q%,province.ilike.%$q%',
        );
      }

      final response = featuredFirst
          ? await query
              .order('is_featured', ascending: false)
              .order('created_at', ascending: false)
          : await query.order('created_at', ascending: false);

      final hotels = (response as List)
          .map((json) => HotelModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      final activeProfileId = _resolveProfileId(profileId);
      if (activeProfileId == null || activeProfileId.isEmpty) {
        return hotels;
      }

      final favoriteIds = await getFavoriteHotelIds(profileId: activeProfileId);
      return hotels
          .map((hotel) => hotel.copyWith(isFavorite: favoriteIds.contains(hotel.id)))
          .toList();
    } catch (e, stackTrace) {
      debugPrint('Error getHotels: $e\n$stackTrace');
      throw Exception('Gagal mengambil data hotel: $e');
    }
  }

  /// Mengambil detail satu hotel berdasarkan ID.
  Future<HotelModel> getHotelById(String hotelId, {String? profileId}) async {
    try {
      final response = await _supabase
          .from('hotels')
          .select()
          .eq('id', hotelId)
          .maybeSingle();

      if (response == null) {
        throw Exception('Hotel tidak ditemukan');
      }

      final hotel = HotelModel.fromJson(Map<String, dynamic>.from(response));
      final activeProfileId = _resolveProfileId(profileId);

      if (activeProfileId == null || activeProfileId.isEmpty) {
        return hotel;
      }

      final favoriteIds = await getFavoriteHotelIds(profileId: activeProfileId);
      return hotel.copyWith(isFavorite: favoriteIds.contains(hotel.id));
    } catch (e, stackTrace) {
      debugPrint('Error getHotelById: $e\n$stackTrace');
      final errText = e.toString().toLowerCase();
      if (errText.contains('hotel tidak ditemukan')) {
        rethrow;
      }
      throw Exception('Gagal mengambil data hotel: $e');
    }
  }

  /// Mengambil daftar menu makanan/restoran hotel yang tersedia.
  Future<List<HotelMenuItemModel>> getHotelMenuItems(String hotelId) async {
    try {
      final response = await _supabase
          .from('hotel_menu_items')
          .select()
          .eq('hotel_id', hotelId)
          .eq('is_available', true)
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => HotelMenuItemModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e, stackTrace) {
      debugPrint('Error getHotelMenuItems: $e\n$stackTrace');
      throw Exception('Gagal mengambil menu hotel: $e');
    }
  }

  /// Mengambil set ID hotel favorit milik user.
  Future<Set<String>> getFavoriteHotelIds({String? profileId}) async {
    final activeProfileId = _resolveProfileId(profileId);
    if (activeProfileId == null || activeProfileId.isEmpty) {
      return <String>{};
    }

    try {
      final response = await _supabase
          .from('favorites')
          .select('hotel_id')
          .eq('profile_id', activeProfileId)
          .not('hotel_id', 'is', null);

      return (response as List)
          .map((row) => row['hotel_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (e, stackTrace) {
      debugPrint('Error getFavoriteHotelIds: $e\n$stackTrace');
      throw Exception('Gagal mengambil data hotel favorit: $e');
    }
  }

  /// Mengambil daftar lengkap hotel favorit milik user.
  Future<List<HotelModel>> getFavoriteHotels({String? profileId}) async {
    final activeProfileId = _resolveProfileId(profileId);
    if (activeProfileId == null || activeProfileId.isEmpty) {
      return [];
    }

    try {
      final favIds = await getFavoriteHotelIds(profileId: activeProfileId);
      if (favIds.isEmpty) return [];

      final response = await _supabase
          .from('hotels')
          .select()
          .inFilter('id', favIds.toList())
          .eq('is_active', true);

      return (response as List)
          .map(
            (json) => HotelModel.fromJson(Map<String, dynamic>.from(json))
                .copyWith(isFavorite: true),
          )
          .toList();
    } catch (e, stackTrace) {
      debugPrint('Error getFavoriteHotels: $e\n$stackTrace');
      throw Exception('Gagal mengambil data hotel favorit: $e');
    }
  }

  /// Menambahkan hotel ke tabel `favorites`.
  Future<void> addFavorite(String hotelId, {String? profileId}) async {
    final activeProfileId = _resolveProfileId(profileId);
    if (activeProfileId == null || activeProfileId.isEmpty) {
      throw Exception('User belum login.');
    }

    try {
      await _supabase.from('favorites').insert({
        'profile_id': activeProfileId,
        'hotel_id': hotelId,
      });
    } catch (e, stackTrace) {
      debugPrint('Error addFavorite: $e\n$stackTrace');
      throw Exception('Gagal mengubah favorit hotel: $e');
    }
  }

  /// Menghapus hotel dari tabel `favorites`.
  Future<void> removeFavorite(String hotelId, {String? profileId}) async {
    final activeProfileId = _resolveProfileId(profileId);
    if (activeProfileId == null || activeProfileId.isEmpty) {
      throw Exception('User belum login.');
    }

    try {
      await _supabase
          .from('favorites')
          .delete()
          .eq('profile_id', activeProfileId)
          .eq('hotel_id', hotelId);
    } catch (e, stackTrace) {
      debugPrint('Error removeFavorite: $e\n$stackTrace');
      throw Exception('Gagal mengubah favorit hotel: $e');
    }
  }

  /// Mengubah status favorit (tambah/hapus) dan mengembalikan status terbaru.
  Future<bool> toggleFavorite({
    required String hotelId,
    required bool currentlyFavorite,
    String? profileId,
  }) async {
    if (currentlyFavorite) {
      await removeFavorite(hotelId, profileId: profileId);
      return false;
    } else {
      await addFavorite(hotelId, profileId: profileId);
      return true;
    }
  }

  /// [Admin] Menambahkan hotel baru ke tabel `hotels`.
  Future<void> createHotel(Map<String, dynamic> hotelData) async {
    try {
      await _supabase.from('hotels').insert(hotelData);
    } catch (e, stackTrace) {
      debugPrint('Error createHotel: $e\n$stackTrace');
      throw Exception('Gagal menambahkan hotel baru: $e');
    }
  }

  /// [Admin] Memperbarui data hotel berdasarkan `hotelId`.
  Future<void> updateHotel(
    String hotelId,
    Map<String, dynamic> hotelData,
  ) async {
    try {
      await _supabase.from('hotels').update(hotelData).eq('id', hotelId);
    } catch (e, stackTrace) {
      debugPrint('Error updateHotel: $e\n$stackTrace');
      throw Exception('Gagal memperbarui data hotel: $e');
    }
  }

  /// [Admin] Menghapus hotel berdasarkan `hotelId`.
  Future<void> deleteHotel(String hotelId) async {
    try {
      await _supabase.from('hotels').delete().eq('id', hotelId);
    } catch (e, stackTrace) {
      debugPrint('Error deleteHotel: $e\n$stackTrace');
      throw Exception('Gagal menghapus hotel: $e');
    }
  }

  /// [Admin] Menambahkan item menu makanan/restoran hotel.
  Future<void> createHotelMenuItem(Map<String, dynamic> menuData) async {
    try {
      await _supabase.from('hotel_menu_items').insert(menuData);
    } catch (e, stackTrace) {
      debugPrint('Error createHotelMenuItem: $e\n$stackTrace');
      throw Exception('Gagal menambahkan menu hotel: $e');
    }
  }

  /// [Admin] Memperbarui item menu makanan/restoran hotel.
  Future<void> updateHotelMenuItem(
    String menuItemId,
    Map<String, dynamic> menuData,
  ) async {
    try {
      await _supabase
          .from('hotel_menu_items')
          .update(menuData)
          .eq('id', menuItemId);
    } catch (e, stackTrace) {
      debugPrint('Error updateHotelMenuItem: $e\n$stackTrace');
      throw Exception('Gagal memperbarui menu hotel: $e');
    }
  }

  /// [Admin] Menghapus item menu makanan/restoran hotel.
  Future<void> deleteHotelMenuItem(String menuItemId) async {
    try {
      await _supabase.from('hotel_menu_items').delete().eq('id', menuItemId);
    } catch (e, stackTrace) {
      debugPrint('Error deleteHotelMenuItem: $e\n$stackTrace');
      throw Exception('Gagal menghapus menu hotel: $e');
    }
  }
}