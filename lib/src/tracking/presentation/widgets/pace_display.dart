import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/utils/formatters.dart';
import '../../application/tracking_controller.dart';

/// Card de destaque do ritmo atual, com borda/brilho lime.
class PaceDisplay extends ConsumerWidget {
  const PaceDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pausado mostra o ritmo médio; em andamento mostra o ritmo atual.
    final (isPaused, value) = ref.watch(
      trackingControllerProvider.select(
        (s) => (s.isPaused, s.isPaused ? s.averagePace : s.pace),
      ),
    );
    final label = isPaused ? 'Pace Médio' : 'Pace Atual';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lime.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withValues(alpha: 0.15),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: Formatters.pace(value),
                  style: GoogleFonts.manrope(
                    color: AppColors.textPrimary,
                    fontSize: 58,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                TextSpan(
                  text: ' /km',
                  style: GoogleFonts.manrope(
                    color: AppColors.cyan,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
