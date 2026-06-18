import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../domain/run_state.dart';
import '../domain/run_status.dart';
import 'location_service.dart';

/// Provider do serviço de localização (injetável/mockável em testes).
final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);

/// Estado de bloqueio da tela (overlay). Mantido fora do [RunState]
/// por ser uma preocupação puramente de UI.
final screenLockedProvider = StateProvider<bool>((ref) => false);

/// Disponibilidade de localização para feedback ao usuário.
final locationAvailabilityProvider =
    StateProvider<LocationAvailability?>((ref) => null);

/// Controller principal da sessão de corrida.
final trackingControllerProvider =
    NotifierProvider<TrackingController, RunState>(TrackingController.new);

class TrackingController extends Notifier<RunState> {
  Timer? _ticker;
  StreamSubscription<Position>? _positionSub;
  final _distance = const Distance();
  final _random = math.Random();

  /// Distância (m) acumulada desde o último reverse geocoding,
  /// usada para evitar chamadas excessivas ao geocoder.
  double _metersSinceGeocode = 0;

  /// Peso padrão (kg) usado na estimativa de calorias.
  static const double _weightKg = 70;

  /// Centro padrão exibido antes do primeiro fix de GPS.
  static const LatLng _defaultCenter = LatLng(-23.5874, -46.6576);

  @override
  RunState build() {
    ref.onDispose(_disposeResources);
    return RunState.initial();
  }

  LocationService get _location => ref.read(locationServiceProvider);

  /// Inicia a corrida: pede permissão, liga cronômetro e o stream de GPS.
  Future<void> start() async {
    if (state.status == RunStatus.running) return;

    // Começa sempre de um estado limpo (inclusive ao iniciar um novo treino).
    _disposeResources();
    _metersSinceGeocode = 0;
    state = RunState.initial();

    final availability = await _location.ensurePermission();
    ref.read(locationAvailabilityProvider.notifier).state = availability;

    state = state.copyWith(
      status: RunStatus.running,
      gpsActive: availability == LocationAvailability.ready,
    );

    if (availability == LocationAvailability.ready) {
      await _seedInitialPosition();
      _listenPosition();
    }
    _startTicker();
  }

  void pause() {
    if (state.status != RunStatus.running) return;
    state = state.copyWith(status: RunStatus.paused, speedKmh: 0);
  }

  void resume() {
    if (state.status != RunStatus.paused) return;
    state = state.copyWith(status: RunStatus.running);
  }

  /// Encerra a sessão, parando timers e o stream.
  void finish() {
    _disposeResources();
    state = state.copyWith(status: RunStatus.finished, speedKmh: 0);
  }

  /// Reinicia o estado para uma nova corrida.
  void reset() {
    _disposeResources();
    state = RunState.initial();
  }

  // --- Internos -------------------------------------------------------------

  Future<void> _seedInitialPosition() async {
    try {
      final pos = await _location.currentPosition();
      state = state.copyWith(
        position: LatLng(pos.latitude, pos.longitude),
        route: [LatLng(pos.latitude, pos.longitude)],
      );
      await _resolveLocationName(pos.latitude, pos.longitude);
    } catch (_) {
      state = state.copyWith(position: _defaultCenter);
    }
  }

  /// Resolve o nome do local (reverse geocoding) e atualiza o estado.
  Future<void> _resolveLocationName(double latitude, double longitude) async {
    final name = await _location.describePosition(latitude, longitude);
    if (name != null && name.isNotEmpty) {
      state = state.copyWith(locationName: name);
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != RunStatus.running) return;
      state = state.copyWith(
        elapsed: state.elapsed + const Duration(seconds: 1),
        heartRate: _simulateHeartRate(),
      );
    });
  }

  void _listenPosition() {
    _positionSub?.cancel();
    _positionSub = _location.positionStream().listen(
      _onPosition,
      onError: (_) => state = state.copyWith(gpsActive: false),
    );
  }

  void _onPosition(Position pos) {
    if (state.status != RunStatus.running) return;

    final point = LatLng(pos.latitude, pos.longitude);
    final route = List<LatLng>.from(state.route);

    var distance = state.distanceMeters;
    if (route.isNotEmpty) {
      final delta = _distance(route.last, point);
      // Filtra ruído de GPS: ignora saltos minúsculos ou irreais.
      if (delta >= 2 && delta < 60) {
        distance += delta;
        _metersSinceGeocode += delta;
      }
    }
    route.add(point);

    // Reavalia o nome do local a cada ~500m percorridos.
    if (_metersSinceGeocode >= 500) {
      _metersSinceGeocode = 0;
      _resolveLocationName(pos.latitude, pos.longitude);
    }

    // Velocidade: usa a do GPS quando confiável, senão mantém 0.
    final speedKmh = pos.speed.isFinite && pos.speed > 0
        ? pos.speed * 3.6
        : state.speedKmh;

    state = state.copyWith(
      position: point,
      route: route,
      distanceMeters: distance,
      speedKmh: speedKmh,
      gpsActive: true,
      calories: _estimateCalories(distance),
    );
  }

  /// Estimativa simples: ~1.036 kcal por kg por km percorrido.
  double _estimateCalories(double meters) {
    return _weightKg * (meters / 1000) * 1.036;
  }

  /// Simula a frequência cardíaca em função da velocidade, com leve variação.
  int _simulateHeartRate() {
    final target = 120 + (state.speedKmh * 4.2);
    final jitter = _random.nextInt(7) - 3;
    final value = (target + jitter).round();
    return value.clamp(80, 195);
  }

  void _disposeResources() {
    _ticker?.cancel();
    _ticker = null;
    _positionSub?.cancel();
    _positionSub = null;
  }
}
