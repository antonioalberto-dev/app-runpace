import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../application/tracking_controller.dart';

/// Barra inferior de controles: Pausar/Retomar, Bloquear e Finalizar.
class TrackingControls extends ConsumerWidget {
  const TrackingControls({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPaused =
        ref.watch(trackingControllerProvider.select((s) => s.isPaused));
    final controller = ref.read(trackingControllerProvider.notifier);

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: isPaused ? 'RETOMAR' : 'PAUSAR',
            background: AppColors.surfaceAlt,
            iconColor: AppColors.textPrimary,
            onTap: () =>
                isPaused ? controller.resume() : controller.pause(),
          ),
          _ControlButton(
            icon: Icons.lock_outline_rounded,
            label: 'BLOQUEAR',
            background: AppColors.surfaceAlt,
            iconColor: AppColors.textPrimary,
            onTap: () =>
                ref.read(screenLockedProvider.notifier).state = true,
          ),
          _ControlButton(
            icon: Icons.stop_rounded,
            label: 'FINALIZAR',
            background: AppColors.danger,
            iconColor: Colors.white,
            labelColor: AppColors.dangerText,
            onTap: onFinish,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.iconColor,
    required this.onTap,
    this.labelColor,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color iconColor;
  final Color? labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: background,
          borderRadius: BorderRadius.circular(500),
          child: InkWell(
            borderRadius: BorderRadius.circular(500),
            onTap: onTap,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Icon(icon, color: iconColor, size: 30),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.manrope(
            color: labelColor ?? AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
