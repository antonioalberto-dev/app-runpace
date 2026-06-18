import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/utils/formatters.dart';
import '../application/location_service.dart';
import '../application/tracking_controller.dart';
import '../domain/run_status.dart';
import 'widgets/lock_overlay.dart';
import 'widgets/metric_card.dart';
import 'widgets/pace_display.dart';
import 'widgets/tracking_controls.dart';
import 'widgets/tracking_header.dart';
import 'widgets/tracking_map.dart';

class TrackingPage extends ConsumerStatefulWidget {
  const TrackingPage({super.key});

  @override
  ConsumerState<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends ConsumerState<TrackingPage> {
  Future<void> _confirmFinish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Finalizar corrida?',
          style: GoogleFonts.manrope(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Sua sessão será encerrada e o resumo exibido.',
          style: GoogleFonts.manrope(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancelar',
              style: GoogleFonts.manrope(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Finalizar',
              style: GoogleFonts.manrope(
                color: AppColors.dangerText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      ref.read(trackingControllerProvider.notifier).finish();
      _showSummary();
    }
  }

  void _showSummary() {
    final state = ref.read(trackingControllerProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumo da corrida',
              style: GoogleFonts.manrope(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _summaryRow('Tempo', Formatters.duration(state.elapsed)),
            _summaryRow(
              'Distância',
              '${Formatters.distanceKm(state.distanceMeters)} km',
            ),
            _summaryRow('Calorias', '${state.calories.round()} kcal'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(trackingControllerProvider.notifier).start();
                },
                child: Text(
                  'Nova corrida',
                  style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.manrope(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(screenLockedProvider);

    ref.listen(locationAvailabilityProvider, (previous, next) {
      if (next != null && next != LocationAvailability.ready && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_availabilityMessage(next))));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            // A barra inferior trata seu próprio inset para preencher a borda.
            bottom: false,
            child: Column(
              children: [
                const TrackingHeader(),
                const Divider(height: 1, color: AppColors.surfaceBorder),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 12),
                    children: const [
                      SizedBox(height: 16),
                      _TotalTime(),
                      SizedBox(height: 16),
                      PaceDisplay(),
                      SizedBox(height: 16),
                      _MetricsGrid(),
                      SizedBox(height: 16),
                      SizedBox(height: 220, child: TrackingMap()),
                    ],
                  ),
                ),
                _BottomBar(onFinish: _confirmFinish),
              ],
            ),
          ),
          if (locked) const LockOverlay(),
        ],
      ),
    );
  }

  String _availabilityMessage(LocationAvailability availability) {
    switch (availability) {
      case LocationAvailability.serviceDisabled:
        return 'Ative o GPS para registrar o trajeto.';
      case LocationAvailability.denied:
        return 'Permissão de localização negada.';
      case LocationAvailability.deniedForever:
        return 'Permissão negada permanentemente. Ajuste nas configurações.';
      case LocationAvailability.ready:
        return '';
    }
  }
}

class _TotalTime extends ConsumerWidget {
  const _TotalTime();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elapsed = ref.watch(
      trackingControllerProvider.select((s) => s.elapsed),
    );
    return Column(
      children: [
        Text(
          'TEMPO TOTAL',
          style: GoogleFonts.manrope(
            color: AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          Formatters.duration(elapsed),
          style: GoogleFonts.manrope(
            color: AppColors.lime,
            fontSize: 64,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _MetricsGrid extends ConsumerWidget {
  const _MetricsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trackingControllerProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: 'Distância',
                  value: Formatters.distanceKm(state.distanceMeters),
                  unit: 'km',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  label: 'Velocidade',
                  value: Formatters.speedKmh(state.speedKmh),
                  unit: 'km/h',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      trackingControllerProvider.select((s) => s.status),
    );

    if (status == RunStatus.running || status == RunStatus.paused) {
      return TrackingControls(onFinish: onFinish);
    }

    return _StartButton(
      label: status == RunStatus.finished
          ? 'Iniciar novo treino'
          : 'Iniciar treino',
      onTap: () => ref.read(trackingControllerProvider.notifier).start(),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.background,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: onTap,
          icon: const Icon(Icons.play_arrow_rounded, size: 26),
          label: Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
