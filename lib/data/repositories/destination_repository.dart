import 'dart:developer' as developer;
import 'dart:io';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_media_model.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/destination_photo_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class DestinationRepository {
  final SupabaseClient _supabase = SupabaseServices.client;
  String? get currentUserId => _supabase.auth.currentUser?.id;

  Future<List<DestinationModel>> getDestinations({
    String? city,
    String? destinationType,
    bool? isFeatured,
    String? searchQuery,
    bool includeInactive = false,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final from = (page - 1) * limit;
      final to = from + limit - 1;
      var query = _supabase
          .from('destinations')
          .select('*, destination_media(*)');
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
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final sanitized = searchQuery.trim().replaceAll(RegExp(r'[,()]'), ' ');
        query = query.or(
          'name_id.ilike.%$sanitized%,'
          'name_en.ilike.%$sanitized%,'
          'name_ar.ilike.%$sanitized%,'
          'city.ilike.%$sanitized%,'
          'address.ilike.%$sanitized%',
        );
      }

      final response = await query
          .order('is_featured', ascending: false)
          .order('rating_avg', ascending: false)
          .range(from, to);
      developer.log(
        'Berhasil mengambil semua destinasi',
        name: 'DestinationRepository',
      );
      return (response as List)
          .map<DestinationModel>((json) => DestinationModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil semua destinasi',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal mengambil data destinasi: ${_extractErrorMessage(e)}';
    }
  }

  Future<DestinationModel> getDestinationById(String id) async {
    try {
      final response = await _supabase
          .from('destinations')
          .select('*, destination_media(*)')
          .eq('id', id)
          .single();
      developer.log(
        'Berhasil mengambil destinasi dengan id: $id',
        name: 'DestinationRepository',
      );
      return DestinationModel.fromJson(response);
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil destinasi dengan id: $id',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Destinasi tidak ditemukan: ${_extractErrorMessage(e)}';
    }
  }

  String _getMimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  String _extractErrorMessage(Object e) {
    if (e is StorageException) return 'Storage: ${e.message}';
    if (e is PostgrestException) return 'Database (${e.code}): ${e.message}';
    return e.toString();
  }

  // Future<String> _uploadAndSaveMedia({
  //   required String destinationId,
  //   required File imageFile,
  //   String? altText,
  // }) async {
  //   final rawExt = imageFile.path.split('.').last.toLowerCase();
  //   final ext = (rawExt.isEmpty || rawExt.length > 5) ? 'jpg' : rawExt;
  //   final fileName = '${const Uuid().v4()}.$ext';
  //   final storagePath = 'destinations/$destinationId/$fileName';

  //   await _supabase.storage
  //       .from('destination-image')
  //       .upload(
  //         storagePath,
  //         imageFile,
  //         fileOptions: FileOptions(
  //           contentType: _getMimeType(ext),
  //           upsert: true,
  //         ),
  //       );

  //   try {
  //     await _supabase.from('destination_media').insert({
  //       'destination_id': destinationId,
  //       'media_type': 'photo',
  //       'storage_path': storagePath,
  //       'alt_text': altText,
  //       'sort_order': 0,
  //       'is_primary': true,
  //     });
  //   } catch (e) {
  //     await _supabase.storage.from('destination-image').remove([storagePath]);
  //     rethrow;
  //   }

  //   return storagePath;
  // }
  Future<String> _uploadAndSaveMedia({
    required String destinationId,
    required File imageFile,
    required int sortOrder,
    required bool isPrimary,
    String? altText,
  }) async {
    final rawExt = imageFile.path.split('.').last.toLowerCase();
    final ext = (rawExt.isEmpty || rawExt.length > 5) ? 'jpg' : rawExt;
    final storagePath = 'destinations/$destinationId/${const Uuid().v4()}.$ext';

    await _supabase.storage.from('destination-image').upload(
          storagePath,
          imageFile,
          fileOptions: FileOptions(
            contentType: _getMimeType(ext),
            upsert: true,
          ),
        );

    try {
      await _supabase.from('destination_media').insert({
        'destination_id': destinationId,
        'media_type': 'photo',
        'storage_path': storagePath,
        'alt_text': altText,
        'sort_order': sortOrder,
        'is_primary': isPrimary,
      });
      return storagePath;
    } catch (e) {
      await _supabase.storage.from('destination-image').remove([storagePath]);
      rethrow;
    }
  }

  Future<void> _syncMedia({
    required String destinationId,
    required List<DestinationPhotoItem> photos,
    List<DestinationMediaModel> removedMedia = const [],
    String? altText,
  }) async {
    final List<String> newlyUploadedPaths = [];

    try {
      if (removedMedia.isNotEmpty) {
        await _supabase.storage
            .from('destination-image')
            .remove(removedMedia.map((m) => m.storagePath).toList());
        await _supabase
            .from('destination_media')
            .delete()
            .inFilter('id', removedMedia.map((m) => m.id).toList());
      }

      await _supabase
          .from('destination_media')
          .update({'is_primary': false})
          .eq('destination_id', destinationId);

      for (var i = 0; i < photos.length; i++) {
        final item = photos[i];
        if (item.isLocal) {
          final path = await _uploadAndSaveMedia(
            destinationId: destinationId,
            imageFile: item.file!,
            sortOrder: i,
            isPrimary: i == 0,
            altText: altText,
          );
          newlyUploadedPaths.add(path);
        } else {
          await _supabase
              .from('destination_media')
              .update({'sort_order': i, 'is_primary': i == 0})
              .eq('id', item.media!.id);
        }
      }
    } catch (e) {
      if (newlyUploadedPaths.isNotEmpty) {
        try {
          await _supabase.storage
              .from('destination-image')
              .remove(newlyUploadedPaths);
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> createDestination(
    DestinationModel destination, {
    List<DestinationPhotoItem> photos = const [],
  }) async {
    final newDestinationId = const Uuid().v4();
    try {
      final data = destination.toJson()..['id'] = newDestinationId;
      await _supabase.from('destinations').insert(data);

      if (photos.isNotEmpty) {
        await _syncMedia(
          destinationId: newDestinationId,
          photos: photos,
          altText: destination.nameId ?? destination.nameAr,
        );
      }
      developer.log(
        'Berhasil menambahkan destinasi baru',
        name: 'DestinationRepository',
      );
    } catch (e, stackTrace) {
      try {
        await _supabase
            .from('destinations')
            .delete()
            .eq('id', newDestinationId);
      } catch (_) {}
      developer.log(
        'Gagal membuat destinasi baru',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal menambahkan destinasi (${_extractErrorMessage(e)})';
    }
  }

  Future<void> updateDestination(
    DestinationModel destination, {
    List<DestinationPhotoItem> photos = const [],
    List<DestinationMediaModel> removedMedia = const [],
  }) async {
    try {
      final data = destination.toJson()..remove('id');
      await _supabase
          .from('destinations')
          .update(data)
          .eq('id', destination.id);

      await _syncMedia(
        destinationId: destination.id,
        photos: photos,
        removedMedia: removedMedia,
        altText: destination.nameId ?? destination.nameAr,
      );
      developer.log(
        'Berhasil memperbarui destinasi id: ${destination.id}',
        name: 'DestinationRepository',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Gagal memperbarui destinasi',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal memperbarui destinasi (${_extractErrorMessage(e)})';
    }
  }

  Future<void> deleteDestination(String id) async {
    try {
      await _supabase.from('destinations').delete().eq('id', id);
      developer.log(
        'Berhasil menghapus destinasi id: $id',
        name: 'DestinationRepository',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Gagal menghapus destinasi id: $id',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal menghapus destinasi (${_extractErrorMessage(e)})';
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
      developer.log(
        'Toggle favorite berhasil ($destinationId: $isFavorite)',
        name: 'DestinationRepository',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Gagal toggle favorite',
        name: 'DestinationRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal memperbarui favorit (${_extractErrorMessage(e)})';
    }
  }
}
