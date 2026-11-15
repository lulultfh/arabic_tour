import 'package:equatable/equatable.dart';

abstract class DestinationEvent extends Equatable{
  @override
  List<Object?> get props => [];
}

class FetchDestinations extends DestinationEvent {}

class FetchDestinationById extends DestinationEvent {
  final String id;
  FetchDestinationById(this.id);

  @override
  List<Object?> get props => [id];
}

class FetchFeaturedDestinations extends DestinationEvent {}

class FetchDestinationsByCity extends DestinationEvent {
  final String city;
  FetchDestinationsByCity(this.city);

  @override
  List<Object?> get props => [city];
}

class FetchDestinationsByType extends DestinationEvent {
  final String destinationType;
  FetchDestinationsByType(this.destinationType);

  @override
  List<Object?> get props => [destinationType];
}