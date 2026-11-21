import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/restaurant/restaurant_event.dart';
import 'package:arabic_tour/bloc/restaurant/restaurant_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/data/models/restaurant_model.dart';
import 'package:arabic_tour/data/repositories/restaurant_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository repository;

  RestaurantBloc({required this.repository}) : super(RestaurantInitial()) {
    on<FetchRestaurants>((event, emit) async {
      try {
        final currentState = state;
        List<RestaurantModel> currentList = [];
        int targetPage = event.page;

        if (event.isRefresh) {
          targetPage = 1;
          emit(RestaurantLoading());
        } else if (currentState is RestaurantsLoaded && targetPage > 1) {
          if (currentState.hasReachedMax) return;
          currentList = currentState.restaurants;
        } else {
          emit(RestaurantLoading());
        }

        final fetchedList = await repository.getRestaurants(
          city: event.city,
          halalStatus: event.halalStatus,
          isFeatured: event.isFeatured,
          searchQuery: event.searchQuery,
          sortByRating: event.sortByRating,
          includeInactive: event.includeInactive,
          page: targetPage,
          limit: event.limit,
        );

        final hasReachedMax = fetchedList.length < event.limit;
        final updatedList =
            targetPage == 1 ? fetchedList : [...currentList, ...fetchedList];

        developer.log(
          'FetchRestaurants success. Total: ${updatedList.length}',
          name: 'RestaurantBloc',
        );

        emit(
          RestaurantsLoaded(
            restaurants: updatedList,
            hasReachedMax: hasReachedMax,
            currentPage: targetPage,
          ),
        );
      } catch (e) {
        developer.log(
          'FetchRestaurants error: $e',
          name: 'RestaurantBloc',
          error: e,
        );
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<FetchRestaurantById>((event, emit) async {
      emit(RestaurantLoading());
      try {
        final restaurant = await repository.getRestaurantById(event.id);
        emit(RestaurantLoaded(restaurant));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<CreateRestaurant>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.createRestaurant(
          event.restaurant,
          photos: event.photos,
        );
        emit(RestaurantActionSuccess('Berhasil menambahkan restoran baru'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<UpdateRestaurant>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.updateRestaurant(
          event.restaurant,
          photos: event.photos,
          removedMedia: event.removedMedia,
          removedMenuIds: event.removedMenuIds,
        );
        emit(RestaurantActionSuccess('Berhasil memperbarui restoran'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<DeleteRestaurant>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.deleteRestaurant(event.id);
        emit(RestaurantActionSuccess('Berhasil menghapus restoran'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<CreateMenuItem>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.createMenuItem(
          event.menuItem,
          imageFile: event.imageFile,
        );
        emit(RestaurantActionSuccess('Berhasil menambahkan menu baru'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<UpdateMenuItem>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.updateMenuItem(
          event.menuItem,
          imageFile: event.imageFile,
        );
        emit(RestaurantActionSuccess('Berhasil memperbarui menu'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<ToggleMenuItemAvailability>((event, emit) async {
      try {
        await repository.toggleMenuAvailability(
          menuItemId: event.menuItemId,
          isAvailable: event.isAvailable,
        );
        final updated = await repository.getRestaurantById(event.restaurantId);
        emit(RestaurantLoaded(updated));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });

    on<DeleteMenuItem>((event, emit) async {
      emit(RestaurantLoading());
      try {
        await repository.deleteMenuItem(event.menuItemId);
        emit(RestaurantActionSuccess('Berhasil menghapus menu'));
      } catch (e) {
        emit(RestaurantError(AppErrorMessage.from(e)));
      }
    });
  }
}