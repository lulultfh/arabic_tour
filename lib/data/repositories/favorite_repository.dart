import 'dart:developer' as developer;
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteRepository {
  final SupabaseClient _supabase = SupabaseServices.client;
  String? get currentProfileId => _supabase.auth.currentUser?.id;

  Future<List<DestinationModel>> getFavoriteDestinations() async {
    final profileId = currentProfileId;
    if (profileId == null) return [];
    try {
      final response = await _supabase
          .from('favorites')
          .select('id, created_at, destinations(*, destination_media(*))')
          .eq('profile_id', profileId)
          .order('created_at', ascending: false);
      final List<DestinationModel> results = [];
      for (final row in (response as List)) {
        final destJson = row['destinations'];
        if (destJson is Map<String, dynamic>) {
          final dest = DestinationModel.fromJson(destJson);
          if (dest.isActive) {
            results.add(dest);
          }
        }
      }

      return results;
    } catch (e, stackTrace) {
      developer.log('Gagal mengambil daftar favorit', name: 'FavoriteRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal memuat daftar favorit';
    }
  }

  Future<void> addFavorite(String destinationId) async {
    final profileId = currentProfileId;
    if (profileId == null) throw 'Silakan login terlebih dahulu';

    await _supabase.from('favorites').insert({
      'profile_id': profileId,
      'destination_id': destinationId,
    });
  }

  Future<void> removeFavorite(String destinationId) async {
    final profileId = currentProfileId;
    if (profileId == null) throw 'Silakan login terlebih dahulu';

    await _supabase
        .from('favorites')
        .delete()
        .eq('profile_id', profileId)
        .eq('destination_id', destinationId);
  }
}