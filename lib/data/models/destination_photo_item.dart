import 'dart:io';
import 'package:arabic_tour/core/services/supabase_services.dart';
import 'package:arabic_tour/data/models/destination_media_model.dart';

class DestinationPhotoItem {
  final File? file;
  final DestinationMediaModel? media;

  DestinationPhotoItem.local(File this.file) : media = null;
  DestinationPhotoItem.remote(DestinationMediaModel this.media) : file = null;

  bool get isLocal => file != null;

  String? get url => media == null
      ? null
      : SupabaseServices.client.storage
          .from('destination-image')
          .getPublicUrl(media!.storagePath);
}