import 'dart:developer' as developer;
import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/bloc/destination/destination_state.dart';
import 'package:arabic_tour/core/helper/error_helper.dart';
import 'package:arabic_tour/data/repositories/destination_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DestinationBloc extends Bloc<DestinationEvent, DestinationState>{
  final DestinationRepository  repository;

  DestinationBloc({required this.repository}) : super(DestinationInitial()) {
    on<FetchDestinations>((event, emit) async{
      emit(DestinationLoading());
      try{
        final list = await repository.getAllDestination();

        developer.log('FetchDestinations success. Total data: ${list.length}', name: 'DestinationBloc');
        emit(DestinationsLoaded(list));
      } catch(e){
        developer.log('FetchDestinations failed: $e', name: 'DestinationBloc', error: e);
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
        developer.log('FetchDestinationById failed: $e',name: 'DestinationBloc',error: e);

        emit(DestinationError(AppErrorMessage.from(e)));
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

        emit(DestinationError(AppErrorMessage.from(e)));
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

        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });
    on<FetchDestinationsByType>((event, emit) async {
      emit(DestinationLoading());

      try {
        final list = await repository.getDestinationsByType(event.destinationType);

        developer.log('FetchDestinationsByType success. Total data: ${list.length}', name: 'DestinationBloc');

        emit(DestinationsLoaded(list));
      } catch (e) {
        developer.log( 'FetchDestinationsByType failed: $e', name: 'DestinationBloc', error: e);

        emit(DestinationError(AppErrorMessage.from(e)));
      }
    });
  }
}