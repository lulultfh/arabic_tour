import 'package:arabic_tour/data/models/destination_media_model.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/destination_photo_item.dart';
import 'package:equatable/equatable.dart';

abstract class DestinationEvent extends Equatable {
  const DestinationEvent();

  @override
  List<Object?> get props => const [];
}

class FetchDestinations extends DestinationEvent {
  final String? city;
  final String? destinationType;
  final bool? isFeatured;
  final String? searchQuery;
  final bool includeInactive;
  final bool isRefresh;
  final int page;
  final int limit;

  const FetchDestinations({
    this.city,
    this.destinationType,
    this.isFeatured,
    this.searchQuery,
    this.includeInactive = false,
    this.isRefresh = false,
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object?> get props => [
        city,
        destinationType,
        searchQuery,
        includeInactive,
        isFeatured,
        isRefresh,
        page,
        limit,
      ];
}

class FetchDestinationById extends DestinationEvent {
  final String id;

  const FetchDestinationById(this.id);

  @override
  List<Object?> get props => [id];
}

class FetchFeaturedDestinations extends DestinationEvent {
  const FetchFeaturedDestinations();
}

class FetchDestinationsByCity extends DestinationEvent {
  final String city;

  const FetchDestinationsByCity(this.city);

  @override
  List<Object?> get props => [city];
}

class FetchDestinationsByType extends DestinationEvent {
  final String destinationType;

  const FetchDestinationsByType(this.destinationType);

  @override
  List<Object?> get props => [destinationType];
}

class CreateDestination extends DestinationEvent {
  final DestinationModel destination;
  final List<DestinationPhotoItem> photos;

  const CreateDestination(this.destination, {this.photos = const []});

  @override
  List<Object?> get props => [destination, photos];
}

class UpdateDestination extends DestinationEvent {
  final DestinationModel destination;
  final List<DestinationPhotoItem> photos;
  final List<DestinationMediaModel> removedMedia;

  const UpdateDestination(
    this.destination, {
    this.photos = const [],
    this.removedMedia = const [],
  });

  @override
  List<Object?> get props => [destination, photos, removedMedia];
}

class DeleteDestination extends DestinationEvent {
  final String id;

  const DeleteDestination(this.id);

  @override
  List<Object?> get props => [id];
}