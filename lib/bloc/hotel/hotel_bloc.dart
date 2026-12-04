import 'dart:developer' as developer;
import 'package:arabic_tour/data/models/hotel_menu_item_models.dart';
import 'package:arabic_tour/data/models/hotel_model.dart';
import 'package:arabic_tour/data/repositories/hotel_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'hotel_event.dart';
import 'hotel_state.dart';

class HotelBloc extends Bloc<HotelEvent, HotelState> {
  final HotelRepository repository;

  HotelBloc({required this.repository}) : super(const HotelInitial()) {
    on<FetchHotels>(_onFetchHotels);
    on<SearchAndFilterHotels>(_onSearchAndFilterHotels);
    on<FetchHotelDetail>(_onFetchHotelDetail);
    on<ToggleHotelFavorite>(_onToggleHotelFavorite);
    on<FetchFavoriteHotels>(_onFetchFavoriteHotels);
    on<CreateHotelEvent>(_onCreateHotel);
    on<UpdateHotelEvent>(_onUpdateHotel);
    on<DeleteHotelEvent>(_onDeleteHotel);
    on<CreateHotelMenuItemEvent>(_onCreateHotelMenuItem);
    on<UpdateHotelMenuItemEvent>(_onUpdateHotelMenuItem);
    on<DeleteHotelMenuItemEvent>(_onDeleteHotelMenuItem);
  }

  List<HotelModel> _sortHotels(
    List<HotelModel> hotels,
    HotelSortOption sortOption,
  ) {
    final sorted = List<HotelModel>.from(hotels);
    switch (sortOption) {
      case HotelSortOption.featuredFirst:
        sorted.sort((a, b) {
          if (a.isFeatured == b.isFeatured) {
            return b.ratingAvg.compareTo(a.ratingAvg);
          }
          return a.isFeatured ? -1 : 1;
        });
        return sorted;
      case HotelSortOption.highestRating:
        sorted.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
        return sorted;
      case HotelSortOption.newest:
        return sorted;
    }
  }

  Future<void> _onFetchHotels(
    FetchHotels event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      final hotels = await repository.getHotels(
        profileId: event.profileId,
        featuredFirst: event.sortOption == HotelSortOption.featuredFirst,
        includeInactive: event.includeInactive,
      );
      final sortedHotels = _sortHotels(hotels, event.sortOption);
      developer.log(
        'FetchHotels success. Total data: ${sortedHotels.length}',
        name: 'HotelBloc',
      );
      emit(HotelsLoaded(sortedHotels));
    } catch (e) {
      developer.log('FetchHotels failed: $e', name: 'HotelBloc', error: e);
      emit(HotelError(e));
    }
  }

  Future<void> _onSearchAndFilterHotels(
    SearchAndFilterHotels event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      final hotels = await repository.getHotels(
        profileId: event.profileId,
        searchQuery: event.searchQuery,
        city: event.city,
        halalBreakfastOnly: event.halalBreakfastOnly,
        familyRoomOnly: event.familyRoomOnly,
        prayerFacilitiesOnly: event.prayerFacilitiesOnly,
        featuredFirst: event.sortOption == HotelSortOption.featuredFirst,
      );
      final sortedHotels = _sortHotels(hotels, event.sortOption);
      developer.log(
        'SearchAndFilterHotels success. Total data: ${sortedHotels.length}',
        name: 'HotelBloc',
      );
      emit(HotelsLoaded(sortedHotels));
    } catch (e) {
      developer.log(
        'SearchAndFilterHotels failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onFetchHotelDetail(
    FetchHotelDetail event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      final hotelFuture = repository.getHotelById(
        event.hotelId,
        profileId: event.profileId,
      );
      final menuFuture = repository.getHotelMenuItems(event.hotelId);

      final results = await Future.wait([hotelFuture, menuFuture]);

      final hotel = results[0] as HotelModel;
      final menuItems = results[1] as List<HotelMenuItemModel>;

      developer.log(
        'FetchHotelDetail success for ID: ${event.hotelId}',
        name: 'HotelBloc',
      );
      emit(HotelDetailLoaded(hotel: hotel, menuItems: menuItems));
    } catch (e) {
      developer.log(
        'FetchHotelDetail failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onToggleHotelFavorite(
    ToggleHotelFavorite event,
    Emitter<HotelState> emit,
  ) async {
    try {
      final updatedFavorite = await repository.toggleFavorite(
        hotelId: event.hotelId,
        currentlyFavorite: event.currentlyFavorite,
        profileId: event.profileId,
      );

      final currentState = state;
      if (currentState is HotelsLoaded) {
        final updatedList = currentState.hotels.map((hotel) {
          if (hotel.id == event.hotelId) {
            return hotel.copyWith(isFavorite: updatedFavorite);
          }
          return hotel;
        }).toList();
        emit(HotelsLoaded(updatedList));
      } else if (currentState is HotelDetailLoaded &&
          currentState.hotel.id == event.hotelId) {
        emit(
          HotelDetailLoaded(
            hotel: currentState.hotel.copyWith(isFavorite: updatedFavorite),
            menuItems: currentState.menuItems,
          ),
        );
      } else if (currentState is FavoriteHotelsLoaded && !updatedFavorite) {
        final filtered = currentState.hotels
            .where((hotel) => hotel.id != event.hotelId)
            .toList();
        emit(FavoriteHotelsLoaded(filtered));
      }

      developer.log(
        'ToggleHotelFavorite success for ID: ${event.hotelId} -> $updatedFavorite',
        name: 'HotelBloc',
      );
    } catch (e) {
      developer.log(
        'ToggleHotelFavorite failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onFetchFavoriteHotels(
    FetchFavoriteHotels event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      final favHotels = await repository.getFavoriteHotels(
        profileId: event.profileId,
      );
      developer.log(
        'FetchFavoriteHotels success. Total: ${favHotels.length}',
        name: 'HotelBloc',
      );
      emit(FavoriteHotelsLoaded(favHotels));
    } catch (e) {
      developer.log(
        'FetchFavoriteHotels failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onCreateHotel(
    CreateHotelEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.createHotel(event.hotelData);
      developer.log('CreateHotelEvent success', name: 'HotelBloc');
      emit(const HotelActionSuccess('hotel_created'));
      add(const FetchHotels(includeInactive: true));
    } catch (e) {
      developer.log('CreateHotelEvent failed: $e', name: 'HotelBloc', error: e);
      emit(HotelError(e));
    }
  }

  Future<void> _onUpdateHotel(
    UpdateHotelEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.updateHotel(event.hotelId, event.hotelData);
      developer.log(
        'UpdateHotelEvent success for ID: ${event.hotelId}',
        name: 'HotelBloc',
      );
      emit(const HotelActionSuccess('hotel_updated'));
      add(const FetchHotels(includeInactive: true));
    } catch (e) {
      developer.log('UpdateHotelEvent failed: $e', name: 'HotelBloc', error: e);
      emit(HotelError(e));
    }
  }

  Future<void> _onDeleteHotel(
    DeleteHotelEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.deleteHotel(event.hotelId);
      developer.log(
        'DeleteHotelEvent success for ID: ${event.hotelId}',
        name: 'HotelBloc',
      );
      emit(const HotelActionSuccess('hotel_deleted'));
      add(const FetchHotels(includeInactive: true));
    } catch (e) {
      developer.log('DeleteHotelEvent failed: $e', name: 'HotelBloc', error: e);
      emit(HotelError(e));
    }
  }

  Future<void> _onCreateHotelMenuItem(
    CreateHotelMenuItemEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.createHotelMenuItem(event.menuData);
      final hotelId = event.menuData['hotel_id']?.toString();
      developer.log('CreateHotelMenuItemEvent success', name: 'HotelBloc');
      emit(const HotelActionSuccess('menu_created'));
      if (hotelId != null && hotelId.isNotEmpty) {
        add(FetchHotelDetail(hotelId));
      }
    } catch (e) {
      developer.log(
        'CreateHotelMenuItemEvent failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onUpdateHotelMenuItem(
    UpdateHotelMenuItemEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.updateHotelMenuItem(event.menuItemId, event.menuData);
      developer.log(
        'UpdateHotelMenuItemEvent success for ID: ${event.menuItemId}',
        name: 'HotelBloc',
      );
      emit(const HotelActionSuccess('menu_updated'));
      add(FetchHotelDetail(event.hotelId));
    } catch (e) {
      developer.log(
        'UpdateHotelMenuItemEvent failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }

  Future<void> _onDeleteHotelMenuItem(
    DeleteHotelMenuItemEvent event,
    Emitter<HotelState> emit,
  ) async {
    emit(const HotelLoading());
    try {
      await repository.deleteHotelMenuItem(event.menuItemId);
      developer.log(
        'DeleteHotelMenuItemEvent success for ID: ${event.menuItemId}',
        name: 'HotelBloc',
      );
      emit(const HotelActionSuccess('menu_deleted'));
      add(FetchHotelDetail(event.hotelId));
    } catch (e) {
      developer.log(
        'DeleteHotelMenuItemEvent failed: $e',
        name: 'HotelBloc',
        error: e,
      );
      emit(HotelError(e));
    }
  }
}