import 'dart:io';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/restaurant_media_model.dart';

class RestaurantPhotoItem {
  final File? file;
  final RestaurantMediaModel? media;

  RestaurantPhotoItem.local(File this.file) : media = null;
  RestaurantPhotoItem.remote(RestaurantMediaModel this.media) : file = null;

  bool get isLocal => file != null;

  String? get url {
    if (media == null) return null;
    final path = media!.storagePath;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return SupabaseServices.client.storage
        .from('restaurant-image')
        .getPublicUrl(path);
  }
}