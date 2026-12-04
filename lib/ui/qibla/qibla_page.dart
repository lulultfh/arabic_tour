import 'dart:math' as math;
import 'package:arabic_tour/bloc/maps/maps_bloc.dart';
import 'package:arabic_tour/bloc/qibla/qibla_bloc.dart';
import 'package:arabic_tour/bloc/qibla/qibla_event.dart';
import 'package:arabic_tour/bloc/qibla/qibla_state.dart';
import 'package:arabic_tour/core/theme/colors.dart';
import 'package:arabic_tour/core/theme/text.dart';
import 'package:arabic_tour/core/widget/glass_container.dart';
import 'package:arabic_tour/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<MapsBloc, MapsState>(
      listenWhen: (_, current) => current is MapsLoadSuccess,
      listener: (context, state) => _fetch(state as MapsLoadSuccess),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.pageBackground,
          foregroundColor: AppColors.darkOlive,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          title: Text(
            l10n.qiblaDirectionTitle,
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.darkOlive),
          ),
        ),
        body: BlocBuilder<MapsBloc, MapsState>(
          builder: (context, mapsState) {
            return BlocBuilder<QiblaBloc, QiblaState>(
              builder: (context, qiblaState) =>
                  _buildBody(context, mapsState, qiblaState),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MapsState mapsState,
    QiblaState qiblaState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (mapsState is MapsLoadFailure) {
      return _Message(
        icon: Icons.location_off_outlined,
        text: mapsState.errorMessage,
        onAction: () => context.read<MapsBloc>().add(const LoadMapsData()),
      );
    }

    if (qiblaState is QiblaError) {
      return _Message(
        icon: Icons.cloud_off_outlined,
        text: qiblaState.message,
        onAction: () => context.read<MapsBloc>().add(const LoadMapsData()),
      );
    }

    if (qiblaState is! QiblaLoaded || _resolving) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkOlive),
      );
    }

    final qibla = qiblaState.qibla;
    final city = qibla.city.isNotEmpty ? qibla.city : _place?.city ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.landingForest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: AppColors.pageBackground),
                const SizedBox(width: 8),
                Text(
                  city.isEmpty ? l10n.currentLocationLabel : city,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.white),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Center(child: _QiblaCompass(direction: qibla.direction)),
        const SizedBox(height: 28),
        GlassContainer(
          width: double.infinity,
          borderRadius: 24,
          opacity: 0.2,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: Column(
            children: [
              Text(
                '${qibla.direction.toStringAsFixed(1)}°',
                style: AppTextStyles.displayLarge.copyWith(
                  fontSize: 44,
                  height: 1,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.qiblaFromNorth,
                style: AppTextStyles.bodyLarge.copyWith(color: AppColors.softKhaki),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            l10n.sourceNameLabel('Aladhan'),
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.darkOlive),
          ),
        ),
      ],
    );
  }
}

class _QiblaCompass extends StatelessWidget {
  final double direction;

  const _QiblaCompass({required this.direction});

  static const double _size = 260;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        final heading = snapshot.data?.heading;
        final hasSensor = heading != null && !snapshot.hasError;
        final deviceHeading = hasSensor ? heading : 0.0;

        final dialAngle = -deviceHeading * math.pi / 180;
        final needleAngle = (direction - deviceHeading) * math.pi / 180;

        var diff = (direction - deviceHeading) % 360;
        if (diff > 180) diff -= 360;
        final aligned = hasSensor && diff.abs() < 5;

        return Column(
          children: [
            SizedBox(
              width: _size,
              height: _size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Piringan mata angin
                  Transform.rotate(
                    angle: dialAngle,
                    child: GlassContainer(
                      width: _size,
                      height: _size,
                      borderRadius: _size / 2,
                      opacity: 0.2,
                      borderColor: aligned
                          ? AppColors.sageGreen
                          : AppColors.sageGreen.withValues(alpha: 0.85),
                      borderWidth: aligned ? 3 : 2,
                      child: Stack(
                        children: [
                          _CardinalLabel(
                            alignment: Alignment.topCenter,
                            text: l10n.compassNorthShort,
                            strong: true,
                          ),
                          _CardinalLabel(
                            alignment: Alignment.bottomCenter,
                            text: l10n.compassSouthShort,
                          ),
                          _CardinalLabel(
                            alignment: Alignment.centerLeft,
                            text: l10n.compassWestShort,
                          ),
                          _CardinalLabel(
                            alignment: Alignment.centerRight,
                            text: l10n.compassEastShort,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Jarum menuju kiblat
                  Transform.rotate(
                    angle: needleAngle,
                    child: SizedBox(
                      width: _size,
                      height: _size,
                      child: const Padding(
                        padding: EdgeInsets.only(top: 34),
                        child: Column(
                          children: [
                            Icon(
                              Icons.mosque,
                              size: 34,
                              color: AppColors.white,
                            ),
                            SizedBox(height: 6),
                            SizedBox(
                              width: 3,
                              height: 80,
                              child: ColoredBox(color: AppColors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Titik pusat
                  Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasSensor
                  ? (aligned
                        ? l10n.qiblaAlignedMessage
                        : l10n.qiblaRotateDeviceMessage)
                  : l10n.qiblaCompassUnavailable,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.darkOlive,
                fontWeight: aligned ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CardinalLabel extends StatelessWidget {
  final Alignment alignment;
  final String text;
  final bool strong;

  const _CardinalLabel({
    required this.alignment,
    required this.text,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.white,
            fontSize: strong ? 17 : 14,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onAction;

  const _Message({
    required this.icon,
    required this.text,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.darkOlive),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.darkOlive),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.landingInk,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: onAction,
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}