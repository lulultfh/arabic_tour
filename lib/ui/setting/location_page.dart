import 'package:arabic_tour/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; 
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool _isLoading = true;
  String _locationStatus = 'Memeriksa izin lokasi...';
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _checkAndGetLocation();
  }

  // Fungsi untuk mengecek dan meminta permission lokasi
  Future<void> _checkAndGetLocation() async {
    setState(() {
      _isLoading = true;
    });

    bool serviceEnabled;
    LocationPermission permission;

    // 1. Cek apakah layanan GPS / Location Service aktif di perangkat
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationStatus = 'Layanan GPS tidak aktif. Harap nyalakan GPS Anda.';
        _isLoading = false;
      });
      return;
    }

    // 2. Cek status permission saat ini
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Jika ditolak, minta izin ke pengguna
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationStatus = 'Izin akses lokasi ditolak oleh pengguna.';
          _isLoading = false;
        });
        return;
      }
    }

    // 3. Jika izin ditolak secara permanen
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationStatus = 'Izin lokasi ditolak secara permanen. Ubah di pengaturan HP.';
        _isLoading = false;
      });
      return;
    }

    // 4. Jika izin diberikan, ambil koordinat posisi saat ini
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _locationStatus = 'Lat: ${position.latitude}, Lng: ${position.longitude}';
      });
    } catch (e) {
      setState(() {
        _locationStatus = 'Gagal mendapatkan koordinat: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Location',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            onPressed: () {
              // Bisa diarahkan ke pengaturan aplikasi jika ditolak permanen
              Geolocator.openAppSettings();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkRed),
            )
          : RefreshIndicator(
              color: AppColors.darkRed,
              onRefresh: _checkAndGetLocation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Lokasi Perangkat:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        _locationStatus,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_currentPosition != null)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkRed,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _checkAndGetLocation,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Perbarui Lokasi'),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}