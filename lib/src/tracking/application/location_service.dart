import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationAvailability { ready, serviceDisabled, denied, deniedForever }

class LocationService {
  const LocationService();

  Future<LocationAvailability> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationAvailability.serviceDisabled;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    switch (permission) {
      case LocationPermission.denied:
        return LocationAvailability.denied;
      case LocationPermission.deniedForever:
        return LocationAvailability.deniedForever;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        return LocationAvailability.ready;
      case LocationPermission.unableToDetermine:
        return LocationAvailability.denied;
    }
  }

  Future<Position> currentPosition() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  Future<String?> describePosition(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('pt_BR');
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;

      final candidates = [
        p.subLocality,
        p.locality,
        p.subAdministrativeArea,
        p.administrativeArea,
        p.thoroughfare,
        p.name,
      ];
      for (final value in candidates) {
        if (value != null && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 4,
      ),
    );
  }
}
