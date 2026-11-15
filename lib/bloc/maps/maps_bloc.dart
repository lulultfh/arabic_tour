import 'package:arabic_tour/data/models/place_model.dart';
import 'package:arabic_tour/data/repositories/maps_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

part 'maps_event.dart';
part 'maps_state.dart';

class MapsBloc extends Bloc<MapsEvent, MapsState> {
  final MapsRepository mapsRepository;

  MapsBloc({required this.mapsRepository}) : super(MapsInitial()) {
    on<LoadMapsData>(_onLoadMapsData);
  }

  Future<void> _onLoadMapsData(
    LoadMapsData event,
    Emitter<MapsState> emit,
  ) async {
    emit(MapsLoadInProgress());
    try {
      // 1. Cek & Ambil GPS
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(const MapsLoadFailure('Layanan GPS perangkat tidak aktif.'));
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(const MapsLoadFailure('Izin akses lokasi ditolak.'));
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      LatLng userLoc = LatLng(position.latitude, position.longitude);

      String currentCity = 'Lokasi Saat Ini';
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          currentCity = placemarks.first.subAdministrativeArea ?? 
                        placemarks.first.locality ?? 
                        'Lokasi Anda';
          
          currentCity = currentCity.replaceAll('Kabupaten ', '').replaceAll('Kota ', '');
        }
      } catch (e) {
        debugPrint("Gagal reverse geocoding: $e");
      }

      // 2. Ambil data tempat dari Repository (Supabase)
      List<PlaceModel> places = await mapsRepository.getNearbyPlaces();

      // 3. Buat Marker untuk Peta
      List<Marker> markers = [
        // Marker Posisi Pengguna
        Marker(
          point: userLoc,
          width: 40,
          height: 40,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
        ),
      ];

      for (var place in places) {
        markers.add(
          Marker(
            point: LatLng(place.latitude, place.longitude),
            width: 40,
            height: 40,
            child: Icon(
              place.category == 'mosque' ? Icons.mosque : Icons.place,
              color: place.category == 'mosque' ? Colors.green : Colors.red,
              size: 35,
            ),
          ),
        );
      }

      emit(MapsLoadSuccess(
        userLocation: userLoc,
        markers: markers,
        places: places,
        cityName: currentCity,
      ));
    } catch (e) {
      emit(MapsLoadFailure('Terjadi kesalahan: $e'));
    }
  }
}