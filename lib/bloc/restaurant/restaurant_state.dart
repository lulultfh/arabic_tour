import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:equatable/equatable.dart';

abstract class RestaurantState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantsLoaded extends RestaurantState {
  final List<RestaurantModel> restaurants;
  final bool hasReachedMax;
  final int currentPage;

  RestaurantsLoaded({
    required this.restaurants,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  RestaurantsLoaded copyWith({
    List<RestaurantModel>? restaurants,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return RestaurantsLoaded(
      restaurants: restaurants ?? this.restaurants,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [restaurants, hasReachedMax, currentPage];
}

class RestaurantLoaded extends RestaurantState {
  final RestaurantModel restaurant;
  RestaurantLoaded(this.restaurant);

  @override
  List<Object?> get props => [restaurant];
}

class RestaurantActionSuccess extends RestaurantState {
  final String message;
  RestaurantActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class RestaurantError extends RestaurantState {
  final String message;
  RestaurantError(this.message);

  @override
  List<Object?> get props => [message];
}