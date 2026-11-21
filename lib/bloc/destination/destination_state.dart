import 'package:arabic_tour/bloc/destination/destination_event.dart';
import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:equatable/equatable.dart';

abstract class DestinationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DestinationInitial extends DestinationState {}

class DestinationLoading extends DestinationState {}

class DestinationsLoaded extends DestinationState {
  final List<DestinationModel> destinations;
  final bool hasReachedMax;
  final int currentPage;

  DestinationsLoaded({
    required this.destinations,
    this.hasReachedMax = false,
    this.currentPage = 1
  });

  DestinationsLoaded copyWith({
    List<DestinationModel>? destinations,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return DestinationsLoaded(
      destinations: destinations ?? this.destinations,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [destinations, hasReachedMax, currentPage];
}

class DestinationLoaded extends DestinationState {
  final DestinationModel destination;
  DestinationLoaded(this.destination);

  @override
  List<Object?> get props => [destination];
}

class DestinationActionSuccess extends DestinationState {
  final String message;
  DestinationActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class DestinationError extends DestinationState {
  final Object error;
  DestinationError(this.error);

  @override
  List<Object?> get props => [error];
}

class FetchFeaturedDestinations extends DestinationEvent {
  const FetchFeaturedDestinations();
}

class FetchDestinationsByCity extends DestinationEvent {
  final String city;

  const FetchDestinationsByCity(this.city);
}

class FetchDestinationsByType extends DestinationEvent {
  final String destinationType;

  const FetchDestinationsByType(this.destinationType);
}