import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../application/tracking_controller.dart';

/// Mapa dark com o traçado da corrida e a posição atual.
class TrackingMap extends ConsumerStatefulWidget {
  const TrackingMap({super.key});

  @override
  ConsumerState<TrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends ConsumerState<TrackingMap> {
  final _mapController = MapController();
  static const LatLng _fallbackCenter = LatLng(-23.5874, -46.6576);

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Reposiciona a câmera sempre que a posição muda.
    ref.listen(trackingControllerProvider.select((s) => s.position),
        (previous, next) {
      if (next != null) {
        _mapController.move(next, _mapController.camera.zoom);
      }
    });

    final route = ref.watch(trackingControllerProvider.select((s) => s.route));
    final position =
        ref.watch(trackingControllerProvider.select((s) => s.position));
    final locationName =
        ref.watch(trackingControllerProvider.select((s) => s.locationName));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: position ?? _fallbackCenter,
              initialZoom: 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'br.com.bemol.run_pace',
                retinaMode: RetinaMode.isHighDensity(context),
              ),
              if (route.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: route,
                      strokeWidth: 5,
                      color: AppColors.lime,
                    ),
                  ],
                ),
              if (position != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: position,
                      width: 22,
                      height: 22,
                      child: const _CurrentLocationDot(),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 12,
            bottom: 12,
            child: _LocationLabel(name: locationName),
          ),
        ],
      ),
    );
  }
}

class _CurrentLocationDot extends StatelessWidget {
  const _CurrentLocationDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lime,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withValues(alpha: 0.6),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

class _LocationLabel extends StatelessWidget {
  const _LocationLabel({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: AppColors.lime, size: 16),
          const SizedBox(width: 4),
          Text(
            name.toUpperCase(),
            style: GoogleFonts.manrope(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
