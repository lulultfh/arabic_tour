import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteRepository {
  final SupabaseClient _supabase = SupabaseServices.client;
  String? get currentProfileId => _supabase.auth.currentUser?.id;

  Future<List<FavoriteItem>> getFavorites() async {
    final profileId = currentProfileId;
    if (profileId == null) {
      return const <FavoriteItem>[];
    }

    try {
      final response = await _supabase
          .from('favorites')
          .select(
            'id, created_at, destination_id, restaurant_id, hotel_id, '
            'destinations(*, destination_media(*)), '
            'restaurants(*, restaurant_media(*), restaurant_menu_items(*)), '
            'hotels(*)',
          )
          .eq('profile_id', profileId)
          .order('created_at', ascending: false);

      final List<FavoriteItem> items = [];

      for (final row in (response as List)) {
        final favId = row['id']?.toString() ?? '';
        final createdAt = DateTime.tryParse(
              row['created_at']?.toString() ?? '',
            ) ??
            DateTime.fromMillisecondsSinceEpoch(0);

        final destJson = row['destinations'];
        if (destJson is Map<String, dynamic>) {
          final dest = DestinationModel.fromJson(destJson);
          if (dest.isActive) {
            items.add(
              FavoriteItem.destination(
                id: favId,
                createdAt: createdAt,
                destination: dest,
              ),
            );
            continue;
          }
        }

        final restJson = row['restaurants'];
        if (restJson is Map<String, dynamic>) {
          final rest = RestaurantModel.fromJson(restJson);
          if (rest.isActive) {
            final rating = (restJson['rating_avg'] as num?)?.toDouble() ?? 0.0;
            items.add(
              FavoriteItem.restaurant(
                id: favId,
                createdAt: createdAt,
                restaurant: rest,
                rating: rating,
              ),
            );
            continue;
          }
        }

        final hotelJson = row['hotels'];
        if (hotelJson is Map<String, dynamic>) {
          final hotel = HotelModel.fromJson({
            ...hotelJson,
            'is_favorite': true,
          });
          final rating = (hotelJson['rating_avg'] as num?)?.toDouble() ?? 0.0;
          items.add(
            FavoriteItem.hotel(
              id: favId,
              createdAt: createdAt,
              hotel: hotel,
              rating: rating,
            ),
          );
        }
      }

      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil daftar favorit',
        name: 'FavoriteRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal memuat daftar favorit';
    }
  }

  Future<List<DestinationModel>> getFavoriteDestinations() async {
    final items = await getFavorites();
    return items
        .where((item) => item.destination != null)
        .map((item) => item.destination!)
        .toList();
  }

  Future<void> toggleFavorite({
    String? destinationId,
    String? restaurantId,
    String? hotelId,
    required bool isCurrentlyFavorite,
  }) async {
    final profileId = currentProfileId;
    if (profileId == null) throw 'Silakan login terlebih dahulu';

    if (destinationId == null && restaurantId == null && hotelId == null) {
      throw 'Target favorit tidak valid';
    }

    try {
      if (isCurrentlyFavorite) {
        var query = _supabase
            .from('favorites')
            .delete()
            .eq('profile_id', profileId);

        if (destinationId != null) {
          query = query.eq('destination_id', destinationId);
        } else if (restaurantId != null) {
          query = query.eq('restaurant_id', restaurantId);
        } else if (hotelId != null) {
          query = query.eq('hotel_id', hotelId);
        }

        await query;
      } else {
        await _supabase.from('favorites').insert({
          'profile_id': profileId,
          if (destinationId != null) 'destination_id': destinationId,
          if (restaurantId != null) 'restaurant_id': restaurantId,
          if (hotelId != null) 'hotel_id': hotelId,
        });
      }
    } on PostgrestException catch (e, stackTrace) {
      developer.log(
        'PostgrestException toggleFavorite: ${e.code} - ${e.message} (${e.details})',
        name: 'FavoriteRepository',
        error: e,
        stackTrace: stackTrace,
      );
      if (e.code == '23505') return;
      throw 'Gagal memperbarui favorit (${e.message})';
    } catch (e, stackTrace) {
      developer.log(
        'Gagal memperbarui favorit',
        name: 'FavoriteRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal memperbarui favorit. Silakan coba lagi.';
    }
  }
}