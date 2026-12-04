import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';

enum FavoriteItemType { destination, restaurant, hotel }

class FavoriteItem {
  final String id;
  final DateTime createdAt;
  final FavoriteItemType type;
  final double rating;
  final DestinationModel? destination;
  final RestaurantModel? restaurant;
  final HotelModel? hotel;

  const FavoriteItem._({
    required this.id,
    required this.createdAt,
    required this.type,
    this.rating = 0.0,
    this.destination,
    this.restaurant,
    this.hotel,
  });

  factory FavoriteItem.destination({
    required String id,
    required DateTime createdAt,
    required DestinationModel destination,
  }) {
    return FavoriteItem._(
      id: id,
      createdAt: createdAt,
      type: FavoriteItemType.destination,
      rating: destination.ratingAvg,
      destination: destination,
    );
  }

  factory FavoriteItem.restaurant({
    required String id,
    required DateTime createdAt,
    required RestaurantModel restaurant,
    double rating = 0.0,
  }) {
    return FavoriteItem._(
      id: id,
      createdAt: createdAt,
      type: FavoriteItemType.restaurant,
      rating: rating,
      restaurant: restaurant,
    );
  }

  factory FavoriteItem.hotel({
    required String id,
    required DateTime createdAt,
    required HotelModel hotel,
    double rating = 0.0,
  }) {
    return FavoriteItem._(
      id: id,
      createdAt: createdAt,
      type: FavoriteItemType.hotel,
      rating: rating,
      hotel: hotel,
    );
  }

  String get targetId {
    switch (type) {
      case FavoriteItemType.destination:
        return destination!.id;
      case FavoriteItemType.restaurant:
        return restaurant!.id;
      case FavoriteItemType.hotel:
        return hotel!.id;
    }
  }
}

class FavoriteState {
  final Set<String> favoriteIds;
  final List<FavoriteItem> favoriteItems;
  final bool isLoading;
  final Object? error;

  const FavoriteState({
    this.favoriteIds = const <String>{},
    this.favoriteItems = const <FavoriteItem>[],
    this.isLoading = false,
    this.error,
  });

  bool isFavorite(String id) => favoriteIds.contains(id);

  List<DestinationModel> get favoriteDestinations => favoriteItems
      .where((item) => item.destination != null)
      .map((item) => item.destination!)
      .toList();

  List<RestaurantModel> get favoriteRestaurants => favoriteItems
      .where((item) => item.restaurant != null)
      .map((item) => item.restaurant!)
      .toList();

  List<HotelModel> get favoriteHotels => favoriteItems
      .where((item) => item.hotel != null)
      .map((item) => item.hotel!)
      .toList();

  FavoriteState copyWith({
    Set<String>? favoriteIds,
    List<FavoriteItem>? favoriteItems,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) {
    return FavoriteState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoriteItems: favoriteItems ?? this.favoriteItems,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}