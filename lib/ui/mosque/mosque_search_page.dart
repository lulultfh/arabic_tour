import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/mosque/mosque_bloc.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/widget/mosque_card.dart';
import 'package:arabic_tour/data/models/mosque.dart';
import 'package:arabic_tour/data/models/osm_mosque.dart';
import 'package:arabic_tour/data/repositories/maps_repository.dart';
import 'package:arabic_tour/ui/mosque/mosque_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Cari masjid dari OpenStreetMap, baik masjid terdekat (GPS) maupun dari nama kota.
/// Ketuk masjid untuk mengisi form otomatis. Tombol + untuk input manual.
class MosqueSearchPage extends StatelessWidget {
  final MosqueBloc mosqueBloc;

  const MosqueSearchPage({super.key, required this.mosqueBloc});

  @override
  Widget build(BuildContext context) {
    // MapsBloc khusus halaman ini agar tidak mengganggu state GPS di Prayer page
    return BlocProvider(
      create: (_) => MapsBloc(mapsRepository: MapsRepository()),
      child: _MosqueSearchView(mosqueBloc: mosqueBloc),
    );
  }
}

class _MosqueSearchView extends StatefulWidget {
  final MosqueBloc mosqueBloc;

  const _MosqueSearchView({required this.mosqueBloc});

  @override
  State<_MosqueSearchView> createState() => _MosqueSearchViewState();
}

class _MosqueSearchViewState extends State<_MosqueSearchView> {
  final _controller = TextEditingController();
  final _maps = MapsRepository();
  bool _preparing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchCity() {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    context.read<MapsBloc>().add(SearchOsmMosques(city: query));
  }

  void _searchNearby() {
    context.read<MapsBloc>().add(const SearchNearbyOsmMosques());
  }

  /// Buka form dengan data dari OSM. Alamat, kota, provinsi, negara yang
  /// kosong diisi dari reverse geocoding koordinat masjid.
  Future<void> _pick(OsmMosque item) async {
    if (_preparing) return;
    setState(() => _preparing = true);

    var mosque = item.mosque;
    try {
      final a = await _maps.reverseGeocode(item.point);
      mosque = mosque.copyWith(
        address: mosque.address.isEmpty ? a.address : null,
        city: mosque.city.isEmpty ? a.city : null,
        province: (mosque.province == null || mosque.province!.isEmpty)
            ? a.province
            : null,
        country: mosque.country.isEmpty ? a.country : null,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Alamat otomatis gagal diambil, lengkapi manual.'),
        ));
      }
    }

    if (!mounted) return;
    setState(() => _preparing = false);
    await _openForm(initial: mosque);
  }

  /// Form kosong (input manual) atau terisi dari hasil OSM.
  Future<void> _openForm({MosqueModel? initial}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: widget.mosqueBloc,
          child: MosqueFormPage(initialMosque: initial),
        ),
      ),
    );
    if (result == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSage,
      appBar: AppBar(
        backgroundColor: AppColors.darkRed,
        foregroundColor: AppColors.white,
        title: const Text('Cari Masjid'),
        actions: [
          IconButton(
            tooltip: 'Input manual',
            icon: const Icon(Icons.add),
            onPressed: () => _openForm(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Nama kota (contoh: Ubud)',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _searchCity(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _searchCity,
                      icon: const Icon(Icons.search),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.darkOlive,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.darkOlive,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _searchNearby,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Cari masjid terdekat dari lokasi saya'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<MapsBloc, MapsState>(
                  builder: (context, state) {
                    if (state is MapsLoadInProgress) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is MapsLoadFailure) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          state.errorMessage,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      );
                    }

                    if (state is MapsOsmMosquesLoaded) {
                      return _ResultView(
                        center: state.center,
                        results: state.mosques,
                        onPick: _pick,
                      );
                    }

                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Cari masjid terdekat dari lokasi Anda, atau ketik nama kota.\n'
                          'Data dari OpenStreetMap. Tekan + untuk input manual.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_preparing)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black26,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final LatLng center;
  final List<OsmMosque> results;
  final void Function(OsmMosque) onPick;

  const _ResultView({
    required this.center,
    required this.results,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const Center(
        child: Text('Tidak ada masjid ditemukan di area ini.'),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FlutterMap(
                // Peta dibangun ulang saat pusat pencarian berubah
                key: ValueKey(center),
                options: MapOptions(initialCenter: center, initialZoom: 14),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.arabic_tour',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final item in results)
                        Marker(
                          point: item.point,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => onPick(item),
                            child: const Icon(
                              Icons.mosque,
                              color: AppColors.darkRed,
                              size: 34,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              return MosqueCard(
                mosque: item.mosque,
                onTap: () => onPick(item),
              );
            },
          ),
        ),
      ],
    );
  }
}
