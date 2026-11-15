import 'dart:math' as math;

import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/qibla/qibla_bloc.dart';
import 'package:arabic_tour/bloc/qibla/qibla_event.dart';
import 'package:arabic_tour/bloc/qibla/qibla_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/ui/prayer/prayer_form_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  GpsPlace? _place;
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    final mapsState = context.read<MapsBloc>().state;
    if (mapsState is MapsLoadSuccess) {
      _fetch(mapsState);
    } else if (mapsState is! MapsLoadInProgress) {
      context.read<MapsBloc>().add(const LoadMapsData());
    }
  }

  // Nama tempat dari reverse geocoding; arah kiblat diambil dari Aladhan
  Future<void> _fetch(MapsLoadSuccess state) async {
    setState(() => _resolving = true);
    final place = await reverseGeocodeCity(state.userLocation);
    if (!mounted) return;
    setState(() {
      _place = place;
      _resolving = false;
    });

    context.read<QiblaBloc>().add(
      FetchQibla(
        latitude: state.userLocation.latitude,
        longitude: state.userLocation.longitude,
        city: place.city,
        country: place.country,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapsBloc, MapsState>(
      listenWhen: (previous, current) => current is MapsLoadSuccess,
      listener: (context, state) => _fetch(state as MapsLoadSuccess),
      child: Scaffold(
        backgroundColor: AppColors.lightSage,
        appBar: AppBar(
          backgroundColor: AppColors.darkRed,
          foregroundColor: AppColors.white,
          title: const Text('Arah Kiblat'),
          actions: [
            IconButton(
              tooltip: 'Perbarui lokasi',
              onPressed: () =>
                  context.read<MapsBloc>().add(const LoadMapsData()),
              icon: const Icon(Icons.my_location),
            ),
          ],
        ),
        body: BlocBuilder<MapsBloc, MapsState>(
          builder: (context, mapsState) {
            return BlocBuilder<QiblaBloc, QiblaState>(
              builder: (context, qiblaState) => _buildBody(mapsState, qiblaState),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(MapsState mapsState, QiblaState qiblaState) {
    if (mapsState is MapsLoadFailure) {
      return _Message(
        icon: Icons.location_off_outlined,
        text: mapsState.errorMessage,
        actionLabel: 'Coba lagi',
        onAction: () => context.read<MapsBloc>().add(const LoadMapsData()),
      );
    }

    if (qiblaState is QiblaError) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        text: qiblaState.message,
        actionLabel: 'Coba lagi',
        onAction: () => context.read<MapsBloc>().add(const LoadMapsData()),
      );
    }

    if (qiblaState is! QiblaLoaded || _resolving) {
      return const Center(child: CircularProgressIndicator());
    }

    final qibla = qiblaState.qibla;
    final city = qibla.city.isNotEmpty ? qibla.city : _place?.city ?? '';
    final country = qibla.country.isNotEmpty
        ? qibla.country
        : _place?.country ?? '';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          elevation: 0,
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: const Icon(
              Icons.location_on_outlined,
              color: AppColors.darkOlive,
            ),
            title: Text(
              city.isEmpty ? 'Lokasi saat ini' : city,
              style: const TextStyle(
                color: AppColors.darkOlive,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              country.isEmpty
                  ? '${qibla.latitude.toStringAsFixed(4)}, '
                        '${qibla.longitude.toStringAsFixed(4)}'
                  : country,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _QiblaCompass(direction: qibla.direction),
        const SizedBox(height: 24),
        Center(
          child: Text(
            '${qibla.direction.toStringAsFixed(1)}° dari utara',
            style: AppTextStyles.headlineLarge.copyWith(
              color: AppColors.darkOlive,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Sumber: Aladhan',
            style: TextStyle(fontSize: 11, color: AppColors.mediumBrown),
          ),
        ),
      ],
    );
  }
}

// Kompas: piringan berputar mengikuti sensor perangkat, jarum menunjuk ke Ka'bah.
// Bila sensor tidak ada (mis. desktop/emulator), utara dianggap di atas layar.
class _QiblaCompass extends StatelessWidget {
  final double direction;

  const _QiblaCompass({required this.direction});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        final heading = snapshot.data?.heading;
        final hasSensor = heading != null && !snapshot.hasError;
        final deviceHeading = hasSensor ? heading : 0.0;

        final dialAngle = -deviceHeading * math.pi / 180;
        final needleAngle = (direction - deviceHeading) * math.pi / 180;

        // Dianggap menghadap kiblat bila selisih sudut < 5°
        var diff = (direction - deviceHeading) % 360;
        if (diff > 180) diff -= 360;
        final aligned = hasSensor && diff.abs() < 5;

        return Column(
          children: [
            SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: dialAngle,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.white,
                        border: Border.all(
                          color: aligned
                              ? AppColors.darkOlive
                              : AppColors.earthTan,
                          width: aligned ? 6 : 3,
                        ),
                      ),
                      child: const Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'U',
                            style: TextStyle(
                              color: AppColors.darkRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: needleAngle,
                    child: const Column(
                      children: [
                        Icon(
                          Icons.mosque,
                          size: 36,
                          color: AppColors.darkOlive,
                        ),
                        Expanded(
                          child: VerticalDivider(
                            width: 4,
                            thickness: 4,
                            color: AppColors.darkOlive,
                          ),
                        ),
                        SizedBox(height: 140),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 7,
                    backgroundColor: AppColors.darkOlive,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasSensor
                  ? (aligned
                        ? 'Anda sudah menghadap kiblat'
                        : 'Putar perangkat hingga ikon masjid ada di atas')
                  : 'Sensor kompas tidak tersedia. Arahkan bagian atas peta ke '
                        'utara, lalu ikuti arah ikon masjid.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mediumBrown),
            ),
          ],
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  const _Message({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.earthTan),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
