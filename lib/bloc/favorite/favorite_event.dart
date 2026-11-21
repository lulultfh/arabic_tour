import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';

abstract class FavoriteEvent {
  const FavoriteEvent();
}

class LoadFavorites extends FavoriteEvent {
  final bool showLoading;

  const LoadFavorites({this.showLoading = true});
}

class ToggleFavorite extends FavoriteEvent {
  final Object target;
  const ToggleFavorite(this.target);

  DestinationModel? get destination =>
      target is DestinationModel ? target as DestinationModel : null;
  RestaurantModel? get restaurant =>
      target is RestaurantModel ? target as RestaurantModel : null;
  HotelModel? get hotel =>
      target is HotelModel ? target as HotelModel : null;
}

class ClearFavorites extends FavoriteEvent {
  const ClearFavorites();
}