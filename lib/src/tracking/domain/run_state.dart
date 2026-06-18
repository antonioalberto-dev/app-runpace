import 'package:latlong2/latlong.dart';

import 'run_status.dart';

class RunState {
  const RunState({
    required this.status,
    required this.elapsed,
    required this.distanceMeters,
    required this.speedKmh,
    required this.heartRate,
    required this.calories,
    required this.route,
    required this.position,
    required this.gpsActive,
    required this.locationName,
  });

  factory RunState.initial() => const RunState(
    status: RunStatus.idle,
    elapsed: Duration.zero,
    distanceMeters: 0,
    speedKmh: 0,
    heartRate: 0,
    calories: 0,
    route: <LatLng>[],
    position: null,
    gpsActive: false,
    locationName: 'Localizando...',
  );

  final RunStatus status;
  final Duration elapsed;
  final double distanceMeters;
  final double speedKmh;
  final int heartRate;
  final double calories;
  final List<LatLng> route;
  final LatLng? position;
  final bool gpsActive;
  final String locationName;

  double get distanceKm => distanceMeters / 1000;

  Duration get pace {
    if (speedKmh < 0.8) return Duration.zero;
    final secondsPerKm = 3600 / speedKmh;
    return Duration(seconds: secondsPerKm.round());
  }

  Duration get averagePace {
    if (distanceKm < 0.01 || elapsed == Duration.zero) return Duration.zero;
    final secondsPerKm = elapsed.inSeconds / distanceKm;
    return Duration(seconds: secondsPerKm.round());
  }

  bool get isRunning => status == RunStatus.running;
  bool get isPaused => status == RunStatus.paused;
  bool get isActive =>
      status == RunStatus.running || status == RunStatus.paused;

  RunState copyWith({
    RunStatus? status,
    Duration? elapsed,
    double? distanceMeters,
    double? speedKmh,
    int? heartRate,
    double? calories,
    List<LatLng>? route,
    LatLng? position,
    bool? gpsActive,
    String? locationName,
  }) {
    return RunState(
      status: status ?? this.status,
      elapsed: elapsed ?? this.elapsed,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      speedKmh: speedKmh ?? this.speedKmh,
      heartRate: heartRate ?? this.heartRate,
      calories: calories ?? this.calories,
      route: route ?? this.route,
      position: position ?? this.position,
      gpsActive: gpsActive ?? this.gpsActive,
      locationName: locationName ?? this.locationName,
    );
  }
}
