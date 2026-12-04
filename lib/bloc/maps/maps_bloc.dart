import 'package:arabic_tour/data/models/osm_mosque.dart';
import 'package:arabic_tour/data/models/place_model.dart';
import 'package:arabic_tour/data/repositories/maps_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

part 'maps_event.dart';
part 'maps_state.dart';

class MapsBloc extends Bloc<MapsEvent, MapsState> {
  final MapsRepository mapsRepository;
  final Geocoding _geocoding = Geocoding();

  MapsBloc({required this.mapsRepository}) : super(MapsInitial()) {
    on<LoadMapsData>(_onLoadMapsData);
    on<SearchOsmMosques>(_onSearchOsmMosques);
    on<SearchNearbyOsmMosques>(_onSearchNearbyOsmMosques);
  }

  Future<void> _onSearchOsmMosques(
    SearchOsmMosques event,
    Emitter<MapsState> emit,
  ) async {
    emit(MapsLoadInProgress());
    try {
      final result = await mapsRepository.searchMosquesByCity(
        city: event.city,
        country: event.country,
      );
      emit(MapsOsmMosquesLoaded(center: result.center, mosques: result.mosques));
    } catch (e) {
      emit(const MapsLoadFailure(
        'Gagal mencari masjid di OpenStreetMap.',
        reason: MapsFailureReason.osmSearchFailed,
      ));
    }
  }

  Future<void> _onSearchNearbyOsmMosques(
    SearchNearbyOsmMosques event,
    Emitter<MapsState> emit,
  ) async {
    emit(MapsLoadInProgress());
    try {
      final position = await _currentPosition();
      final result = await mapsRepository.searchNearbyMosques(
        center: LatLng(position.latitude, position.longitude),
      );
      emit(MapsOsmMosquesLoaded(center: result.center, mosques: result.mosques));
    } catch (e) {
      emit(const MapsLoadFailure(
        'Gagal mencari masjid terdekat.',
        reason: MapsFailureReason.nearbySearchFailed,
      ));
    }
  }

  Future<Position> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Layanan GPS perangkat tidak aktif.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi diblokir permanen di pengaturan.');
    }
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _onLoadMapsData(
    LoadMapsData event,
    Emitter<MapsState> emit,
  ) async {
    emit(MapsLoadInProgress());

    LatLng userLoc;
    String currentCity = 'Yogyakarta';

    // 1. Blok Khusus Deteksi GPS & Nama Kota
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(const MapsLoadFailure('Layanan GPS perangkat tidak aktif.'));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(const MapsLoadFailure('Izin akses lokasi ditolak.'));
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(
          const MapsLoadFailure('Izin lokasi diblokir permanen di pengaturan.'),
        );
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 8),
        );
      } catch (_) {
        // Fallback ke posisi terakhir yang tersimpan di perangkat jika sinyal GPS lambat
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        emit(const MapsLoadFailure('Sinyal GPS tidak ditemukan.'));
        return;
      }

      userLoc = LatLng(position.latitude, position.longitude);

      try {
        final placemarks = await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final rawCity =
              placemarks.first.subAdministrativeArea ??
              placemarks.first.locality ??
              '';
          final cleaned = rawCity
              .replaceAll('Kabupaten ', '')
              .replaceAll('Kota ', '')
              .trim();
          if (cleaned.isNotEmpty) {
            currentCity = cleaned;
          }
        }
      } catch (e) {
        debugPrint('Gagal reverse geocoding: $e');
      }
    } catch (e) {
      debugPrint('Error GPS MapsBloc: $e');
      emit(MapsLoadFailure('Gagal deteksi GPS: $e'));
      return;
    }

    // 2. Blok Terpisah untuk Data Tempat (Jika DB error, nama kota tetap tampil)
    List<PlaceModel> places = [];
    try {
      places = await mapsRepository.getNearbyPlaces();
    } catch (e) {
      debugPrint('Error getNearbyPlaces di MapsBloc: $e');
    }

    // 3. Susun Marker Peta
    final List<Marker> markers = [
      Marker(
        point: userLoc,
        width: 40,
        height: 40,
        child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
      ),
      ...places.map(
        (place) => Marker(
          point: LatLng(place.latitude, place.longitude),
          width: 40,
          height: 40,
          child: Icon(
            place.category == 'mosque' ? Icons.mosque : Icons.place,
            color: place.category == 'mosque' ? Colors.green : Colors.red,
            size: 35,
          ),
        ),
      ),
    ];

    emit(
      MapsLoadSuccess(
        userLocation: userLoc,
        markers: markers,
        places: places,
        cityName: currentCity,
      ),
    );
  }
}