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
  final String cityName;

  const MapsLoadSuccess({
    required this.userLocation,
    required this.markers,
    required this.places,
    required this.cityName,
  });

  @override
  List<Object?> get props => [userLocation, markers, places, cityName];
}

class MapsLoadFailure extends MapsState {
  final String errorMessage;
  const MapsLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

class MapsOsmMosquesLoaded extends MapsState {
  final LatLng center;
  final List<OsmMosque> mosques;

  const MapsOsmMosquesLoaded({required this.center, required this.mosques});

  @override
  List<Object?> get props => [center, mosques];
}