import 'dart:io';

import 'package:arabic_tour/data/models/destination_media_model.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/destination_photo_item.dart';
import 'package:equatable/equatable.dart';

abstract class DestinationEvent extends Equatable{
  @override
  List<Object?> get props => [];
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

  FetchDestinations({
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
  List<Object?> get props => [city, destinationType, includeInactive, isFeatured, isRefresh, page, limit];
}

class FetchDestinationById extends DestinationEvent {
  final String id;
  FetchDestinationById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateDestination extends DestinationEvent {
  final DestinationModel destination;
  final List<DestinationPhotoItem> photos;
  CreateDestination(this.destination, {this.photos = const []});

  @override
  List<Object?> get props => [destination, photos];
}

class UpdateDestination extends DestinationEvent {
  final DestinationModel destination;
  final List<DestinationPhotoItem> photos;
  final List<DestinationMediaModel> removedMedia;
  UpdateDestination(this.destination, {this.photos = const [], this.removedMedia = const []});

  @override
  List<Object?> get props => [destination, photos, removedMedia];
}

class DeleteDestination extends DestinationEvent {
  final String id;
  DeleteDestination(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleFavoriteDestination extends DestinationEvent {
  final String destinationId;
  final bool isFavorite;
  
  ToggleFavoriteDestination({required this.destinationId, required this.isFavorite});

  @override
  List<Object?> get props => [destinationId, isFavorite];
}