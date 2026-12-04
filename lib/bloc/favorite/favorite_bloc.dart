import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/data/repositories/favorite_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteRepository repository;

  FavoriteBloc({required this.repository}) : super(const FavoriteState()) {
    on<LoadFavorites>((event, emit) async {
      if (event.showLoading) {
        emit(state.copyWith(isLoading: true, clearError: true));
      }

      try {
        final items = await repository.getFavorites();
        final ids = items.map((item) => item.targetId).toSet();

        developer.log(
          'LoadFavorites success. Total items: ${items.length}',
          name: 'FavoriteBloc',
        );

        emit(
          state.copyWith(
            favoriteIds: ids,
            favoriteItems: items,
            isLoading: false,
            clearError: true,
          ),
        );
      } catch (e) {
        developer.log(
          'LoadFavorites error: $e',
          name: 'FavoriteBloc',
          error: e,
        );
        emit(
          state.copyWith(
            isLoading: false,
            error: e,
          ),
        );
      }
    });

    on<ToggleFavorite>((event, emit) async {
      final destination = event.destination;
      final restaurant = event.restaurant;
      final hotel = event.hotel;
      final targetId = destination?.id ?? restaurant?.id ?? hotel?.id;
      if (targetId == null) return;

      final prevIds = Set<String>.from(state.favoriteIds);
      final prevItems = List<FavoriteItem>.from(state.favoriteItems);

      final currentlyFav = prevIds.contains(targetId);
      final nextIds = Set<String>.from(prevIds);
      final nextItems = List<FavoriteItem>.from(prevItems);

      if (currentlyFav) {
        nextIds.remove(targetId);
        nextItems.removeWhere((item) => item.targetId == targetId);
      } else {
        nextIds.add(targetId);
        final now = DateTime.now();
        if (destination != null) {
          nextItems.insert(
            0,
            FavoriteItem.destination(
              id: targetId,
              createdAt: now,
              destination: destination,
            ),
          );
        } else if (restaurant != null) {
          nextItems.insert(
            0,
            FavoriteItem.restaurant(
              id: targetId,
              createdAt: now,
              restaurant: restaurant,
            ),
          );
        } else if (hotel != null) {
          nextItems.insert(
            0,
            FavoriteItem.hotel(
              id: targetId,
              createdAt: now,
              hotel: hotel,
            ),
          );
        }
      }

      emit(
        state.copyWith(
          favoriteIds: nextIds,
          favoriteItems: nextItems,
          clearError: true,
        ),
      );

      try {
        await repository.toggleFavorite(
          destinationId: destination?.id,
          restaurantId: restaurant?.id,
          hotelId: hotel?.id,
          isCurrentlyFavorite: currentlyFav,
        );
        developer.log(
          'ToggleFavorite success ($targetId: ${!currentlyFav})',
          name: 'FavoriteBloc',
        );
      } catch (e) {
        developer.log(
          'ToggleFavorite error: $e',
          name: 'FavoriteBloc',
          error: e,
        );
        emit(
          state.copyWith(
            favoriteIds: prevIds,
            favoriteItems: prevItems,
            error: e,
          ),
        );
      }
    });

    on<ClearFavorites>((event, emit) {
      emit(const FavoriteState());
    });
  }
}