import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/data/repositories/maps_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:arabic_tour/core/theme/colors.dart'; 
import 'package:arabic_tour/l10n/app_localizations.dart';

class MapsPage extends StatelessWidget {
  const MapsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => MapsBloc(
        mapsRepository: MapsRepository(),
      )..add(const LoadMapsData()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: Text(
            l10n.mapsPageTitle,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<MapsBloc, MapsState>(
          builder: (context, state) {
            if (state is MapsLoadInProgress) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.darkRed),
              );
            } else if (state is MapsLoadSuccess) {
              return FlutterMap(
                options: MapOptions(
                  initialCenter: state.userLocation,
                  initialZoom: 15.0,
                ),
                children: [
                  // Layer tile OpenStreetMap
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.arabic_tour',
                  ),
                  // Layer untuk menampilkan marker (posisi user + tempat dari Supabase)
                  MarkerLayer(
                    markers: state.markers,
                  ),
                ],
              );
            } else if (state is MapsLoadFailure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkRed,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          // Tombol coba lagi jika gagal
                          BlocProvider.of<MapsBloc>(context).add(const LoadMapsData());
                        },
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox();
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.darkRed,
          child: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () {
            // Tombol untuk memperbarui lokasi GPS dan data peta
            BlocProvider.of<MapsBloc>(context).add(const LoadMapsData());
          },
        ),
      ),
    );
  }
}