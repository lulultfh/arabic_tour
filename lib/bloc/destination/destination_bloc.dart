import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:arabic_tour/data/repositories/destination_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DestinationBloc extends Bloc<DestinationEvent, DestinationState> {
  final DestinationRepository repository;

  DestinationBloc({required this.repository}) : super(DestinationInitial()) {
    on<FetchDestinations>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getAllDestination();
        developer.log('FetchDestinations success. Total data: ${list.length}', name: 'DestinationBloc');
        emit(DestinationsLoaded(list));
      } catch (e) {
        developer.log('FetchDestinations failed: $e', name: 'DestinationBloc', error: e);
        // Menyimpan error asli 'e' agar nanti bisa diterjemahkan pakai l10n di UI
        emit(DestinationError(e)); 
      try {
        final currentState = state;
        List<DestinationModel> currentList = [];
        int targetPage = event.page;

        if (event.isRefresh) {
          targetPage = 1;
          emit(DestinationLoading());
        } else if (currentState is DestinationsLoaded && targetPage > 1) {
          if (currentState.hasReachedMax) return;
          currentList = currentState.destinations;
        } else {
          emit(DestinationLoading());
        }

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
        final updatedList = targetPage == 1 ? fetchedList : [...currentList, ...fetchedList];
        developer.log('FetchDestinations success. Total: ${updatedList.length}',name: 'DestinationBloc',);

        emit(DestinationsLoaded(
          destinations: updatedList,
          hasReachedMax: hasReachedMax,
          currentPage: targetPage,
        ));
      } catch (e) {
        developer.log('FetchDestinations error: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });

    on<FetchDestinationById>((event, emit) async {
      emit(DestinationLoading());
      try {
        final destination = await repository.getDestinationById(event.id);
        developer.log('FetchDestinationById success', name: 'DestinationBloc');
        emit(DestinationLoaded(destination));
      } catch (e) {
        developer.log('FetchDestinationById failed: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(e));
      }
    });

    on<FetchFeaturedDestinations>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getFeaturedDestinations();
        developer.log('FetchFeaturedDestinations success. Total data: ${list.length}', name: 'DestinationBloc');
        emit(DestinationsLoaded(list));
      } catch (e) {
        developer.log('FetchFeaturedDestinations failed: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(e));
      }
    });

    on<FetchDestinationsByCity>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getDestinationsByCity(event.city);
        developer.log('FetchDestinationsByCity success. Total data: ${list.length}', name: 'DestinationBloc');
        emit(DestinationsLoaded(list));
      } catch (e) {
        developer.log('FetchDestinationsByCity failed: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(e));
      }
    });

    on<FetchDestinationsByType>((event, emit) async {
      emit(DestinationLoading());
      try {
        final list = await repository.getDestinationsByType(event.destinationType);
        developer.log('FetchDestinationsByType success. Total data: ${list.length}', name: 'DestinationBloc');
        emit(DestinationsLoaded(list));
      } catch (e) {
        developer.log('FetchDestinationsByType failed: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(e));
        developer.log('FetchDestinationById error: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });

    on<CreateDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.createDestination(event.destination, photos: event.photos);
        developer.log('CreateDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil menambahkan destinasi baru'));
      } catch (e) {
        developer.log('CreateDestination error: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });

    on<UpdateDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.updateDestination(event.destination, photos: event.photos, removedMedia: event.removedMedia,);
        developer.log('UpdateDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil memperbarui destinasi'));
      } catch (e) {
        developer.log('UpdateDestination error: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });

    on<DeleteDestination>((event, emit) async {
      emit(DestinationLoading());
      try {
        await repository.deleteDestination(event.id);
        developer.log('DeleteDestination success', name: 'DestinationBloc');
        emit(DestinationActionSuccess('Berhasil menghapus destinasi'));
      } catch (e) {
        developer.log('DeleteDestination error: $e', name: 'DestinationBloc', error: e);
        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });
  }
}