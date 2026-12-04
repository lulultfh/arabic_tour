import 'dart:developer' as developer;
import 'dart:io';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/restaurant_media_model.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class RestaurantRepository {
  final SupabaseClient _supabase = SupabaseServices.client;
  String? get currentUserId => _supabase.auth.currentUser?.id;

  Future<List<RestaurantModel>> getRestaurants({
    String? city,
    String? halalStatus,
    bool? isFeatured,
    String? searchQuery,
    bool sortByRating = false,
    bool includeInactive = false,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final from = (page - 1) * limit;
      final to = from + limit - 1;

      var query = _supabase
          .from('restaurants')
          .select('*, restaurant_media(*), restaurant_menu_items(*)');

      if (!includeInactive) {
        query = query.eq('is_active', true);
      }
      if (city != null && city.isNotEmpty) {
        query = query.eq('city', city);
      }
      if (halalStatus != null && halalStatus.isNotEmpty) {
        query = query.eq('halal_status', halalStatus);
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

      final orderedQuery = sortByRating
          ? query.order('rating_avg', ascending: false)
          : query
              .order('is_featured', ascending: false)
              .order('rating_avg', ascending: false);

      final response = await orderedQuery.range(from, to);
      developer.log(
        'Berhasil mengambil semua restoran',
        name: 'RestaurantRepository',
      );
      return (response as List)
          .map<RestaurantModel>((json) => RestaurantModel.fromJson(json))
          .toList();
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil semua restoran',
        name: 'RestaurantRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal mengambil data restoran: ${_extractErrorMessage(e)}';
    }
  }

  Future<RestaurantModel> getRestaurantById(String id) async {
    try {
      final response = await _supabase
          .from('restaurants')
          .select('*, restaurant_media(*), restaurant_menu_items(*)')
          .eq('id', id)
          .single();
      developer.log(
        'Berhasil mengambil restoran dengan id: $id',
        name: 'RestaurantRepository',
      );
      return RestaurantModel.fromJson(response);
    } catch (e, stackTrace) {
      developer.log(
        'Gagal mengambil restoran dengan id: $id',
        name: 'RestaurantRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Restoran tidak ditemukan: ${_extractErrorMessage(e)}';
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

  Future<String> _uploadAndSaveMedia({
    required String restaurantId,
    required File imageFile,
    required int sortOrder,
    required bool isPrimary,
    String? altText,
  }) async {
    final rawExt = imageFile.path.split('.').last.toLowerCase();
    final ext = (rawExt.isEmpty || rawExt.length > 5) ? 'jpg' : rawExt;
    final storagePath = 'restaurants/$restaurantId/${const Uuid().v4()}.$ext';

    await _supabase.storage.from('restaurant-image').upload(
          storagePath,
          imageFile,
          fileOptions: FileOptions(
            contentType: _getMimeType(ext),
            upsert: true,
          ),
        );

    try {
      await _supabase.from('restaurant_media').insert({
        'restaurant_id': restaurantId,
        'media_type': 'photo',
        'storage_path': storagePath,
        'alt_text': altText,
        'sort_order': sortOrder,
        'is_primary': isPrimary,
      });
      return storagePath;
    } catch (e) {
      await _supabase.storage.from('restaurant-image').remove([storagePath]);
      rethrow;
    }
  }

  Future<void> _syncMedia({
    required String restaurantId,
    required List<RestaurantPhotoItem> photos,
    List<RestaurantMediaModel> removedMedia = const [],
    String? altText,
  }) async {
    final List<String> newlyUploadedPaths = [];

    try {
      if (removedMedia.isNotEmpty) {
        await _supabase.storage
            .from('restaurant-image')
            .remove(removedMedia.map((m) => m.storagePath).toList());
        await _supabase
            .from('restaurant_media')
            .delete()
            .inFilter('id', removedMedia.map((m) => m.id).toList());
      }

      await _supabase
          .from('restaurant_media')
          .update({'is_primary': false})
          .eq('restaurant_id', restaurantId);

      for (var i = 0; i < photos.length; i++) {
        final item = photos[i];
        if (item.isLocal) {
          final path = await _uploadAndSaveMedia(
            restaurantId: restaurantId,
            imageFile: item.file!,
            sortOrder: i,
            isPrimary: i == 0,
            altText: altText,
          );
          newlyUploadedPaths.add(path);
        } else {
          await _supabase
              .from('restaurant_media')
              .update({'sort_order': i, 'is_primary': i == 0})
              .eq('id', item.media!.id);
        }
      }
    } catch (e) {
      if (newlyUploadedPaths.isNotEmpty) {
        try {
          await _supabase.storage
              .from('restaurant-image')
              .remove(newlyUploadedPaths);
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> _syncMenuItems({
    required String restaurantId,
    required List<RestaurantMenuItemModel> menuItems,
    List<String> removedMenuIds = const [],
  }) async {
    if (removedMenuIds.isNotEmpty) {
      await _supabase
          .from('restaurant_menu_items')
          .delete()
          .inFilter('id', removedMenuIds);
    }

    for (final item in menuItems) {
      String? resolvedImageUrl = item.imageUrl;
      if (item.hasLocalImage && resolvedImageUrl != null) {
        final localFile = File(resolvedImageUrl);
        if (localFile.existsSync()) {
          resolvedImageUrl = await _uploadMenuImage(
            restaurantId: restaurantId,
            imageFile: localFile,
          );
        } else {
          resolvedImageUrl = null;
        }
      }

      final prepared = item.copyWith(
        restaurantId: restaurantId,
        imageUrl: resolvedImageUrl,
      );

      if (prepared.id.isEmpty) {
        final data = prepared.toJson()..['id'] = const Uuid().v4();
        await _supabase.from('restaurant_menu_items').insert(data);
      } else {
        final data = prepared.toJson()
          ..remove('id')
          ..['updated_at'] = DateTime.now().toIso8601String();
        await _supabase
            .from('restaurant_menu_items')
            .update(data)
            .eq('id', prepared.id);
      }
    }
  }

  Future<void> createRestaurant(
    RestaurantModel restaurant, {
    List<RestaurantPhotoItem> photos = const [],
  }) async {
    final newRestaurantId = const Uuid().v4();
    try {
      final data = restaurant.toJson()..['id'] = newRestaurantId;
      await _supabase.from('restaurants').insert(data);

      if (photos.isNotEmpty) {
        await _syncMedia(
          restaurantId: newRestaurantId,
          photos: photos,
          altText: restaurant.nameId ?? restaurant.nameAr,
        );
      }

      if (restaurant.menuItems.isNotEmpty) {
        await _syncMenuItems(
          restaurantId: newRestaurantId,
          menuItems: restaurant.menuItems,
        );
      }

      developer.log(
        'Berhasil menambahkan restoran baru',
        name: 'RestaurantRepository',
      );
    } catch (e, stackTrace) {
      try {
        await _supabase
            .from('restaurants')
            .delete()
            .eq('id', newRestaurantId);
      } catch (_) {}
      developer.log(
        'Gagal membuat restoran baru',
        name: 'RestaurantRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal menambahkan restoran (${_extractErrorMessage(e)})';
    }
  }

  Future<void> updateRestaurant(
    RestaurantModel restaurant, {
    List<RestaurantPhotoItem> photos = const [],
    List<RestaurantMediaModel> removedMedia = const [],
    List<String> removedMenuIds = const [],
  }) async {
    try {
      final data = restaurant.toJson()..remove('id');
      await _supabase
          .from('restaurants')
          .update(data)
          .eq('id', restaurant.id);

      await _syncMedia(
        restaurantId: restaurant.id,
        photos: photos,
        removedMedia: removedMedia,
        altText: restaurant.nameId ?? restaurant.nameAr,
      );

      await _syncMenuItems(
        restaurantId: restaurant.id,
        menuItems: restaurant.menuItems,
        removedMenuIds: removedMenuIds,
      );

      developer.log(
        'Berhasil memperbarui restoran id: ${restaurant.id}',
        name: 'RestaurantRepository',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Gagal memperbarui restoran',
        name: 'RestaurantRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal memperbarui restoran (${_extractErrorMessage(e)})';
    }
  }

  Future<void> deleteRestaurant(String id) async {
    try {
      await _supabase.from('restaurants').delete().eq('id', id);
      developer.log(
        'Berhasil menghapus restoran id: $id',
        name: 'RestaurantRepository',
      );
    } catch (e, stackTrace) {
      developer.log(
        'Gagal menghapus restoran id: $id',
        name: 'RestaurantRepository',
        error: e,
        stackTrace: stackTrace,
      );
      throw 'Gagal menghapus restoran (${_extractErrorMessage(e)})';
    }
  }

  Future<String> _uploadMenuImage({
    required String restaurantId,
    required File imageFile,
  }) async {
    final rawExt = imageFile.path.split('.').last.toLowerCase();
    final ext = (rawExt.isEmpty || rawExt.length > 5) ? 'jpg' : rawExt;
    final storagePath =
        'restaurants/$restaurantId/menu/${const Uuid().v4()}.$ext';

    await _supabase.storage.from('restaurant-image').upload(
          storagePath,
          imageFile,
          fileOptions: FileOptions(
            contentType: _getMimeType(ext),
            upsert: true,
          ),
        );

    return _supabase.storage
        .from('restaurant-image')
        .getPublicUrl(storagePath);
  }

  Future<void> createMenuItem(
    RestaurantMenuItemModel item, {
    File? imageFile,
  }) async {
    try {
      String? resolvedImageUrl = item.imageUrl;
      if (imageFile != null) {
        resolvedImageUrl = await _uploadMenuImage(
          restaurantId: item.restaurantId,
          imageFile: imageFile,
        );
      }

      final data = item.copyWith(imageUrl: resolvedImageUrl).toJson()
        ..['id'] = const Uuid().v4();

      await _supabase.from('restaurant_menu_items').insert(data);
    } catch (e) {
      throw 'Gagal menambahkan menu (${_extractErrorMessage(e)})';
    }
  }

  Future<void> updateMenuItem(
    RestaurantMenuItemModel item, {
    File? imageFile,
  }) async {
    try {
      String? resolvedImageUrl = item.imageUrl;
      if (imageFile != null) {
        resolvedImageUrl = await _uploadMenuImage(
          restaurantId: item.restaurantId,
          imageFile: imageFile,
        );
      }

      final data = item.copyWith(imageUrl: resolvedImageUrl).toJson()
        ..remove('id')
        ..['updated_at'] = DateTime.now().toIso8601String();

      await _supabase
          .from('restaurant_menu_items')
          .update(data)
          .eq('id', item.id);
    } catch (e) {
      throw 'Gagal memperbarui menu (${_extractErrorMessage(e)})';
    }
  }

  Future<void> toggleMenuAvailability({
    required String menuItemId,
    required bool isAvailable,
  }) async {
    try {
      await _supabase.from('restaurant_menu_items').update({
        'is_available': isAvailable,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', menuItemId);
    } catch (e) {
      throw 'Gagal mengubah ketersediaan menu (${_extractErrorMessage(e)})';
    }
  }

  Future<void> deleteMenuItem(String menuItemId) async {
    try {
      await _supabase
          .from('restaurant_menu_items')
          .delete()
          .eq('id', menuItemId);
    } catch (e) {
      throw 'Gagal menghapus menu (${_extractErrorMessage(e)})';
    }
  }
}