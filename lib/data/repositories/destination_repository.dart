import 'dart:developer' as developer;
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DestinationRepository {
  final SupabaseClient _supabase = SupabaseServices.client;
  String? get currentUserId => _supabase.auth.currentUser?.id;

  Future<List<DestinationModel>> getDestinations({
    String? city,
    String? destinationType,
    bool? isFeatured,
    bool includeInactive = false,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final from = (page - 1) * limit;
      final to = from + limit - 1;
      var query = _supabase.from('destinations').select();
      if (!includeInactive) {
        query = query.eq('is_active', true);
      }
      if (city != null && city.isNotEmpty) {
        query = query.eq('city', city);
      }
      if (destinationType != null && destinationType.isNotEmpty) {
        query = query.eq('destination_type', destinationType);
      }
      if (isFeatured != null) {
        query = query.eq('is_featured', isFeatured);
      }

      final response = await query
          .order('is_featured', ascending: false)
          .order('rating_avg', ascending: false)
          .range(from, to);
      developer.log('Berhasil mengambil semua destinasi',name: 'DestinationRepository');
      return (response as List)
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log('Gagal mengambil semua destinasi', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal mengambil data destinasi';
    }
  }

  Future<DestinationModel> getDestinationById(String id) async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('id', id)
          .single();
      developer.log('Berhasil mengambil destinasi dengan id: $id', name: 'DestinationRepository');
      return DestinationModel.fromJson(response);
    } catch (e, stackTrace) {
      developer.log( 'Gagal mengambil destinasi dengan id: $id', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Destinasi tidak ditemukan';
    }
  }
  
  Future<void> createDestination(DestinationModel destination) async {
    try {
      final data = destination.toJson()..remove('id');
      await _supabase.from('destinations').insert(data);
      developer.log('Berhasil menambahkan destinasi baru', name: 'DestinationRepository');
    } catch (e, stackTrace) {
      developer.log('Gagal membuat destinasi baru', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal menambahkan destinasi';
    }
  }
  Future<void> updateDestination(DestinationModel destination) async {
    try {
      await _supabase
          .from('destinations')
          .update(destination.toJson())
          .eq('id', destination.id);
      developer.log('Berhasil memperbarui destinasi id: ${destination.id}', name: 'DestinationRepository');
    } catch (e, stackTrace) {
      developer.log('Gagal memperbarui destinasi', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal memperbarui destinasi';
    }
  }

  Future<void> deleteDestination(String id) async {
    try {
      await _supabase.from('destinations').delete().eq('id', id);
      developer.log('Berhasil menghapus destinasi id: $id', name: 'DestinationRepository');
    } catch (e, stackTrace) {
      developer.log('Gagal menghapus destinasi id: $id', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal menghapus destinasi';
    }
  }

  Future<void> toggleFavorite({
    required String userId,
    required String destinationId,
    required bool isFavorite,
  }) async {
    try {
      if (isFavorite) {
        await _supabase.from('favorites').insert({
          'user_id': userId,
          'destination_id': destinationId,
        });
      } else {
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', userId)
            .eq('destination_id', destinationId);
      }
      developer.log('Toggle favorite berhasil ($destinationId: $isFavorite)', name: 'DestinationRepository');
    } catch (e, stackTrace) {
      developer.log('Gagal toggle favorite', name: 'DestinationRepository', error: e, stackTrace: stackTrace);
      throw 'Gagal memperbarui favorit';
    }
  }
}
