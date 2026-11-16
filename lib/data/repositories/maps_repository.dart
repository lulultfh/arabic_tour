import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/place_model.dart';

class MapsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<PlaceModel>> getNearbyPlaces() async {
    List<PlaceModel> allPlaces = [];

    try {
      final destData = await _supabase.from('destinations').select();
      for (var item in destData) {
        final destination = PlaceModel.fromDestination(item);
        if (destination != null) {
          allPlaces.add(destination);
        }
      }

      final restData = await _supabase.from('restaurants').select();
      for (var item in restData) {
        allPlaces.add(PlaceModel.fromSupabase(item, 'restaurant'));
      }

      final mosqueData = await _supabase.from('mosques').select();
      for (var item in mosqueData) {
        allPlaces.add(PlaceModel.fromSupabase(item, 'mosque'));
      }
    } catch (e) {
      throw Exception('Gagal mengambil data dari database: $e');
    }

    return allPlaces;
  }
}
