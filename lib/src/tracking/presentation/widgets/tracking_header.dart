import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../application/tracking_controller.dart';

/// Cabeçalho com a marca RUNPACE e o indicador de status do GPS.
class TrackingHeader extends ConsumerWidget {
  const TrackingHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gpsActive =
        ref.watch(trackingControllerProvider.select((s) => s.gpsActive));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.speed_rounded, color: AppColors.lime, size: 26),
              const SizedBox(width: 8),
              Text(
                'RUNPACE',
                style: GoogleFonts.monaSans(
                  color: AppColors.lime,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          _GpsPill(active: gpsActive),
        ],
      ),
    );
  }
}

class _GpsPill extends StatelessWidget {
  const _GpsPill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.lime : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            active ? 'GPS LIVE' : 'GPS OFF',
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
