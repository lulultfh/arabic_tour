import 'dart:developer' as developer;
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DestinationRepository {
  final SupabaseClient _supabase = SupabaseServices.client;

  Future<List<DestinationModel>> getAllDestination() async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('is_active', true)
          .order('is_featured', ascending: false)
          .order('rating_avg', ascending: false);

      developer.log('Berhasil mengambil semua destinasi',name: 'DestinationRepository');
      return response
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil semua destinasi',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal mengambil data destinasi';
    }
  }

  Future<DestinationModel> getDestinationById(String id) async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('id', id)
          .eq('is_active', true)
          .single();
      developer.log('Berhasil mengambil destinasi dengan id: $id', name: 'DestinationRepository');
      return DestinationModel.fromJson(response);
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil destinasi dengan id: $id',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );

      throw 'Destinasi tidak ditemukan';
    }
  }

  Future<List<DestinationModel>> getFeaturedDestinations() async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('is_active', true)
          .eq('is_featured', true)
          .order('rating_avg', ascending: false);
      developer.log('Berhasil mengambil destinasi unggulan', name: 'DestinationRepository');

      return response
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil destinasi unggulan',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal mengambil destinasi unggulan';
    }
  }

  Future<List<DestinationModel>> getDestinationsByCity(String city) async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('is_active', true)
          .eq('city', city)
          .order('rating_avg', ascending: false);

      developer.log('Berhasil mengambil destinasi di kota: $city', name: 'DestinationRepository');

      return response
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil destinasi di kota: $city',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );

      throw 'Gagal mengambil destinasi berdasarkan kota';
    }
  }

  Future<List<DestinationModel>> getDestinationsByType(String destinationType) async {
    try {
      final response = await _supabase
          .from('destinations')
          .select()
          .eq('is_active', true)
          .eq('destination_type', destinationType)
          .order('rating_avg', ascending: false);

      developer.log('Berhasil mengambil destinasi dengan tipe: $destinationType', name: 'DestinationRepository');

      return response
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil destinasi dengan tipe: $destinationType',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );

      throw 'Gagal mengambil destinasi berdasarkan tipe';
    }
  }
}
