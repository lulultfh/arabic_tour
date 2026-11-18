import 'package:arabic_tour/data/models/destination_model.dart';

abstract class FavoriteEvent{}

class LoadFavorites extends FavoriteEvent {
  final bool showLoading;

  LoadFavorites({this.showLoading = true});
}

class ToggleFavorite extends FavoriteEvent {
  final DestinationModel destination;

  ToggleFavorite(this.destination);
}

class ClearFavorites extends FavoriteEvent {}