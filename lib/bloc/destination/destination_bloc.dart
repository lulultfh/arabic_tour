import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/repositories/destination_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DestinationBloc extends Bloc<DestinationEvent, DestinationState> {
  final DestinationRepository repository;

  DestinationBloc({required this.repository}) : super(DestinationInitial()) {
    on<FetchDestinations>((event, emit) async {
      final currentState = state;
      List<DestinationModel> currentList = [];
      int targetPage = event.page;

      if (event.isRefresh || targetPage <= 1) {
        targetPage = 1;
        emit(DestinationLoading());
      } else if (currentState is DestinationsLoaded) {
        if (currentState.hasReachedMax || currentState.isLoadingMore) return;
        currentList = currentState.destinations;
        emit(currentState.copyWith(isLoadingMore: true));
      } else {
        targetPage = 1;
        emit(DestinationLoading());
      }

      try {
        final fetchedList = await repository.getDestinations(
          city: event.city,
          destinationType: event.destinationType,
          isFeatured: event.isFeatured,
          searchQuery: event.searchQuery,
          includeInactive: event.includeInactive,
          page: targetPage,
          limit: event.limit,
        );

        final hasReachedMax = fetchedList.length < event.limit;
        final existingIds = currentList.map((d) => d.id).toSet();
        final newItems = fetchedList.where((d) => !existingIds.contains(d.id));
        final updatedList = targetPage == 1
            ? fetchedList
            : [...currentList, ...newItems];

        developer.log(
          'FetchDestinations success. Page: $targetPage, Total: ${updatedList.length}',
          name: 'DestinationBloc',
        );

        emit(
          DestinationsLoaded(
            destinations: updatedList,
            hasReachedMax: hasReachedMax,
            currentPage: targetPage,
            isLoadingMore: false,
          ),
        );
      } catch (e) {
        developer.log(
          'FetchDestinations error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        if (targetPage > 1 && currentState is DestinationsLoaded) {
          emit(currentState.copyWith(isLoadingMore: false));
        } else {
          emit(DestinationError(e));
        }
      }
    });

    on<FetchDestinationById>((event, emit) async {
      emit(DestinationLoading());
      try {
        final destination = await repository.getDestinationById(event.id);
        developer.log('FetchDestinationById success', name: 'DestinationBloc');
        emit(DestinationLoaded(destination));
      } catch (e) {
        developer.log(
          'FetchDestinationById error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<FetchFeaturedDestinations>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getDestinations(
          isFeatured: true,
          page: 1,
          limit: 20,
        );
        developer.log(
          'FetchFeaturedDestinations success. Total data: ${list.length}',
          name: 'DestinationBloc',
        );
        emit(
          DestinationsLoaded(
            destinations: list,
            hasReachedMax: list.length < 20,
            currentPage: 1,
          ),
        );
      } catch (e) {
        developer.log(
          'FetchFeaturedDestinations error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<FetchDestinationsByCity>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getDestinations(
          city: event.city,
          page: 1,
          limit: 20,
        );
        developer.log(
          'FetchDestinationsByCity success. Total data: ${list.length}',
          name: 'DestinationBloc',
        );
        emit(
          DestinationsLoaded(
            destinations: list,
            hasReachedMax: list.length < 20,
            currentPage: 1,
          ),
        );
      } catch (e) {
        developer.log(
          'FetchDestinationsByCity error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<FetchDestinationsByType>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getDestinations(
          destinationType: event.destinationType,
          page: 1,
          limit: 20,
        );
        developer.log(
          'FetchDestinationsByType success. Total data: ${list.length}',
          name: 'DestinationBloc',
        );
        emit(
          DestinationsLoaded(
            destinations: list,
            hasReachedMax: list.length < 20,
            currentPage: 1,
          ),
        );
      } catch (e) {
        developer.log(
          'FetchDestinationsByType error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<CreateDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.createDestination(
          event.destination,
          photos: event.photos,
        );
        developer.log('CreateDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil menambahkan destinasi baru'));
      } catch (e) {
        developer.log(
          'CreateDestination error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<UpdateDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.updateDestination(
          event.destination,
          photos: event.photos,
          removedMedia: event.removedMedia,
        );
        developer.log('UpdateDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil memperbarui destinasi'));
      } catch (e) {
        developer.log(
          'UpdateDestination error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });

    on<DeleteDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.deleteDestination(event.id);
        developer.log('DeleteDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil menghapus destinasi'));
      } catch (e) {
        developer.log(
          'DeleteDestination error: $e',
          name: 'DestinationBloc',
          error: e,
        );
        emit(DestinationError(e));
      }
    });
  }
}