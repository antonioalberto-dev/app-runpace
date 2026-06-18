import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../application/tracking_controller.dart';

/// Overlay de tela bloqueada: cobre os controles para evitar toques
/// acidentais durante a corrida. Desbloqueia com pressão longa.
class LockOverlay extends ConsumerWidget {
  const LockOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned.fill(
      child: GestureDetector(
        onLongPress: () =>
            ref.read(screenLockedProvider.notifier).state = false,
        child: Container(
          color: AppColors.background.withValues(alpha: 0.92),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, color: AppColors.lime, size: 56),
              const SizedBox(height: 20),
              Text(
                'Tela bloqueada',
                style: GoogleFonts.manrope(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Pressione e segure para desbloquear',
                style: GoogleFonts.manrope(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
