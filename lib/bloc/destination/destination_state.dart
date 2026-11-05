import 'package:arabic_tour/data/models/destination_model.dart';
import 'package:equatable/equatable.dart';

abstract class DestinationState extends Equatable{
  @override
  List<Object?> get props => [];
}

class DestinationInitial extends DestinationState {}

class DestinationLoading extends DestinationState {}

class DestinationsLoaded extends DestinationState {
  final List<DestinationModel> destinations;
  DestinationsLoaded(this.destinations);

  @override
  List<Object?> get props => [destinations];
}

class DestinationLoaded extends DestinationState {
  final DestinationModel destination;
  DestinationLoaded(this.destination);

  @override
  List<Object?> get props => [destination];
}

class DestinationError extends DestinationState {
  final String message;
  DestinationError(this.message);

  @override
  List<Object?> get props => [message];
}