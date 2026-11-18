import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/favorite/favorite_event.dart';
import 'package:arabic_tour/bloc/favorite/favorite_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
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
        final destinations = await repository.getFavoriteDestinations();
        final ids = destinations.map((d) => d.id).toSet();
        developer.log(
          'LoadFavorites success. Total: ${destinations.length}',
          name: 'FavoriteBloc',
        );
        emit(
          state.copyWith(
            favoriteIds: ids,
            favoriteDestinations: destinations,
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
            errorMessage: AppErrorMessage.from(e),
          ),
        );
      }
    });

    on<ToggleFavorite>((event, emit) async {
      final destination = event.destination;
      final prevIds = Set<String>.from(state.favoriteIds);
      final prevList = List<DestinationModel>.from(state.favoriteDestinations);
      final currentlyFav = prevIds.contains(destination.id);
      final nextIds = Set<String>.from(prevIds);
      final nextList = List<DestinationModel>.from(prevList);

      if (currentlyFav) {
        nextIds.remove(destination.id);
        nextList.removeWhere((item) => item.id == destination.id);
      } else {
        nextIds.add(destination.id);
        nextList.insert(0, destination);
      }

      emit(
        state.copyWith(
          favoriteIds: nextIds,
          favoriteDestinations: nextList,
          clearError: true,
        ),
      );

      try {
        if (currentlyFav) {
          await repository.removeFavorite(destination.id);
        } else {
          await repository.addFavorite(destination.id);
        }
        developer.log(
          'ToggleFavorite success (${destination.id}: ${!currentlyFav})',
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
            favoriteDestinations: prevList,
            errorMessage: AppErrorMessage.from(e),
          ),
        );
      }
    });
    on<ClearFavorites>((event, emit) {
      emit(const FavoriteState());
    });
  }
}
