part of 'maps_bloc.dart';

abstract class MapsState extends Equatable {
  const MapsState();
  @override
  List<Object?> get props => [];
}

class MapsInitial extends MapsState {}

class MapsLoadInProgress extends MapsState {}

class MapsLoadSuccess extends MapsState {
  final LatLng userLocation;
  final List<Marker> markers;
  final List<PlaceModel> places;

  const MapsLoadSuccess({
    required this.userLocation,
    required this.markers,
    required this.places,
  });

  @override
  List<Object?> get props => [userLocation, markers, places];
}

class MapsLoadFailure extends MapsState {
  final String errorMessage;
  const MapsLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}