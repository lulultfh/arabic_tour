part of 'maps_bloc.dart';

abstract class MapsEvent extends Equatable {
  const MapsEvent();
  @override
  List<Object?> get props => [];
}

class LoadMapsData extends MapsEvent {
  const LoadMapsData();
}

// Cari masjid dari OpenStreetMap berdasarkan nama kota (tidak butuh GPS)
class SearchOsmMosques extends MapsEvent {
  final String city;
  final String country;

  const SearchOsmMosques({required this.city, this.country = 'Indonesia'});

  @override
  List<Object?> get props => [city, country];
}

// Cari masjid terdekat dari posisi GPS user
class SearchNearbyOsmMosques extends MapsEvent {
  const SearchNearbyOsmMosques();
}