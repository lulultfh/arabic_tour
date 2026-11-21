import 'dart:io';
import 'package:arabic_tour/data/models/restaurant_media_model.dart';
import 'package:arabic_tour/data/models/restaurant_menu_item_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/models/restaurant_photo_item.dart';
import 'package:equatable/equatable.dart';

abstract class RestaurantEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchRestaurants extends RestaurantEvent {
  final String? city;
  final String? halalStatus;
  final bool? isFeatured;
  final String? searchQuery;
  final bool sortByRating;
  final bool includeInactive;
  final bool isRefresh;
  final int page;
  final int limit;

  FetchRestaurants({
    this.city,
    this.halalStatus,
    this.isFeatured,
    this.searchQuery,
    this.sortByRating = false,
    this.includeInactive = false,
    this.isRefresh = false,
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object?> get props => [
        city,
        halalStatus,
        isFeatured,
        searchQuery,
        sortByRating,
        includeInactive,
        isRefresh,
        page,
        limit,
      ];
}

class FetchRestaurantById extends RestaurantEvent {
  final String id;
  FetchRestaurantById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateRestaurant extends RestaurantEvent {
  final RestaurantModel restaurant;
  final List<RestaurantPhotoItem> photos;
  CreateRestaurant(this.restaurant, {this.photos = const []});

  @override
  List<Object?> get props => [restaurant, photos];
}

class UpdateRestaurant extends RestaurantEvent {
  final RestaurantModel restaurant;
  final List<RestaurantPhotoItem> photos;
  final List<RestaurantMediaModel> removedMedia;
  final List<String> removedMenuIds;

  UpdateRestaurant(
    this.restaurant, {
    this.photos = const [],
    this.removedMedia = const [],
    this.removedMenuIds = const [],
  });

  @override
  List<Object?> get props => [restaurant, photos, removedMedia, removedMenuIds];
}

class DeleteRestaurant extends RestaurantEvent {
  final String id;
  DeleteRestaurant(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateMenuItem extends RestaurantEvent {
  final RestaurantMenuItemModel menuItem;
  final File? imageFile;
  CreateMenuItem(this.menuItem, {this.imageFile});

  @override
  List<Object?> get props => [menuItem, imageFile];
}

class UpdateMenuItem extends RestaurantEvent {
  final RestaurantMenuItemModel menuItem;
  final File? imageFile;
  UpdateMenuItem(this.menuItem, {this.imageFile});

  @override
  List<Object?> get props => [menuItem, imageFile];
}

class ToggleMenuItemAvailability extends RestaurantEvent {
  final String restaurantId;
  final String menuItemId;
  final bool isAvailable;

  ToggleMenuItemAvailability({
    required this.restaurantId,
    required this.menuItemId,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [restaurantId, menuItemId, isAvailable];
}

class DeleteMenuItem extends RestaurantEvent {
  final String restaurantId;
  final String menuItemId;

  DeleteMenuItem({
    required this.restaurantId,
    required this.menuItemId,
  });

  @override
  List<Object?> get props => [restaurantId, menuItemId];
}