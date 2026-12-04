import 'dart:convert';
import 'dart:io';

import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/custom_button.dart';
import 'package:arabic_tour/core/widget/custom_textfield.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class PickedLocationResult {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String province;
  final String country;

  const PickedLocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.province,
    required this.country,
  });
}

class LocationPickerPage extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPickerPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final Geocoding _geocoding = Geocoding();

  late LatLng _selectedPoint;
  String _address = '';
  String _city = 'Yogyakarta';
  String _province = 'Daerah Istimewa Yogyakarta';
  String _country = 'Indonesia';
  bool _isLoadingAddress = false;
  bool _isSearching = false;
  bool _isLocatingGps = false;

  @override
  void initState() {
    super.initState();
    _selectedPoint = LatLng(
      widget.initialLatitude ?? -7.7956,
      widget.initialLongitude ?? 110.3695,
    );
    _reverseGeocode(_selectedPoint);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _moveToCurrentGps() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLocatingGps = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.gpsServiceDisabled)),
          );
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final currentLatLng = LatLng(pos.latitude, pos.longitude);

      if (!mounted) return;
      setState(() => _selectedPoint = currentLatLng);
      _mapController.move(currentLatLng, 16.5);
      await _reverseGeocode(currentLatLng);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedGetGpsLocation)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLocatingGps = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() => _isLoadingAddress = true);
    try {
      try {
        final placemarks = await _geocoding.placemarkFromCoordinates(
          point.latitude,
          point.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final streetParts = [
            if ((place.street ?? '').isNotEmpty) place.street!,
            if ((place.subLocality ?? '').isNotEmpty) place.subLocality!,
            if ((place.locality ?? '').isNotEmpty) place.locality!,
          ];

          final rawCity = place.subAdministrativeArea ?? place.locality ?? '';
          final cleanCity = rawCity
              .replaceAll('Kabupaten ', '')
              .replaceAll('Kota ', '')
              .trim();

          if (!mounted) return;
          setState(() {
            _address = streetParts.join(', ');
            if (cleanCity.isNotEmpty) _city = cleanCity;
            if ((place.administrativeArea ?? '').isNotEmpty) {
              _province = place.administrativeArea!;
            }
            if ((place.country ?? '').isNotEmpty) {
              _country = place.country!;
            }
          });
          return;
        }
      } catch (_) {}

      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6);
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
          'format': 'jsonv2',
          'lat': point.latitude.toString(),
          'lon': point.longitude.toString(),
          'accept-language': 'id',
        });
        final request = await client.getUrl(uri);
        request.headers.set('User-Agent', 'ArabicTourApp/1.0');
        final response = await request.close();

        if (response.statusCode == 200) {
          final body = await response.transform(utf8.decoder).join();
          final data = jsonDecode(body) as Map<String, dynamic>;
          final addr = (data['address'] as Map<String, dynamic>?) ?? {};

          final road = addr['road'] ?? addr['pedestrian'] ?? '';
          final village = addr['village'] ?? addr['suburb'] ?? '';
          final city = (addr['city'] ?? addr['county'] ?? addr['town'] ?? '')
              .toString()
              .replaceAll('Kabupaten ', '')
              .replaceAll('Kota ', '')
              .trim();

          if (!mounted) return;
          setState(() {
            _address = [
              road,
              village,
            ].where((e) => e.toString().isNotEmpty).join(', ');
            if (city.isNotEmpty) _city = city;
            if ((addr['state'] ?? '').toString().isNotEmpty) {
              _province = addr['state'].toString();
            }
            if ((addr['country'] ?? '').toString().isNotEmpty) {
              _country = addr['country'].toString();
            }
          });
        }
      } catch (_) {} finally {
        client.close();
      }
    } finally {
      if (mounted) setState(() => _isLoadingAddress = false);
    }
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    setState(() => _isSearching = true);

    try {
      try {
        final locations = await _geocoding.locationFromAddress(query);
        if (locations.isNotEmpty) {
          final target = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
          if (!mounted) return;
          setState(() => _selectedPoint = target);
          _mapController.move(target, 16.0);
          await _reverseGeocode(target);
          return;
        }
      } catch (_) {}

      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6);
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': query,
          'format': 'jsonv2',
          'limit': '1',
          'accept-language': 'id',
        });
        final request = await client.getUrl(uri);
        request.headers.set('User-Agent', 'ArabicTourApp/1.0');
        final response = await request.close();

        if (response.statusCode == 200) {
          final body = await response.transform(utf8.decoder).join();
          final list = jsonDecode(body) as List<dynamic>;
          if (list.isNotEmpty) {
            final item = list.first as Map<String, dynamic>;
            final newPoint = LatLng(
              double.parse(item['lat'].toString()),
              double.parse(item['lon'].toString()),
            );
            if (!mounted) return;
            setState(() => _selectedPoint = newPoint);
            _mapController.move(newPoint, 16.0);
            await _reverseGeocode(newPoint);
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.locationNotFound)),
            );
          }
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.failedSearchLocation)),
          );
        }
      } finally {
        client.close();
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.pickLocationOnMap,
          style: const TextStyle(color: Colors.black87),
        ),
        backgroundColor: AppColors.pageBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPoint,
              initialZoom: 15.0,
              onTap: (tapPosition, latLng) {
                setState(() => _selectedPoint = latLng);
                _reverseGeocode(latLng);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.arabictour.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedPoint,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_pin,
                      color: AppColors.forestGreen,
                      size: 46,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: CustomTextField(
              controller: _searchController,
              hintText: l10n.searchStreetOrDestination,
              prefixIcon: Icons.search,
              suffixIcon: _isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: AppColors.forestGreen,
                      ),
                      onPressed: _searchLocation,
                    ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 205,
            child: FloatingActionButton.small(
              heroTag: 'gps_btn',
              backgroundColor: Colors.white,
              onPressed: _isLocatingGps ? null : _moveToCurrentGps,
              child: _isLocatingGps
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location, color: AppColors.forestGreen),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.pin_drop_outlined,
                          size: 16,
                          color: AppColors.forestGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_selectedPoint.latitude.toStringAsFixed(6)}, ${_selectedPoint.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.forestGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _isLoadingAddress
                        ? Text(
                            l10n.fetchingAddressDetails,
                            style: const TextStyle(color: Colors.black54),
                          )
                        : Text(
                            _address.isNotEmpty
                                ? '$_address, $_city'
                                : l10n.tapMapToPinLocation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      text: l10n.useThisLocation,
                      icon: Icons.check_circle_outline,
                      onPressed: () {
                        Navigator.pop(
                          context,
                          PickedLocationResult(
                            latitude: _selectedPoint.latitude,
                            longitude: _selectedPoint.longitude,
                            address: _address,
                            city: _city,
                            province: _province,
                            country: _country,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}