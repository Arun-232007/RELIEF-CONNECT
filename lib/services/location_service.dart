import 'package:geolocator/geolocator.dart';

/// Thin wrapper around `geolocator` covering everything the map feature
/// needs: permission handling, one-shot position fetch, a live position
/// stream (for the "center on me" button / blue dot), and distance calc
/// used by request_card.dart to show "2.3 km away".
///
/// Kept deliberately free of any UI/state-management dependency so it can
/// be unit tested and reused by other members' features (e.g. tagging a
/// new relief request with the reporter's current location).
class LocationService {
  /// Checks whether location services are enabled on the device at all
  /// (independent of app permission).
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Returns the current permission state without prompting the user.
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  /// Prompts the user for permission if not already granted/denied
  /// forever. Returns the resulting permission state.
  Future<LocationPermission> requestPermission() {
    return Geolocator.requestPermission();
  }

  /// Convenience helper: ensures services are on and permission granted,
  /// throwing a [LocationServiceException] with a user-friendly message
  /// if not. Call this before getCurrentLocation()/watchPosition() from
  /// UI code so you can show one consistent error state.
  Future<void> ensureReady() async {
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        'Location services are turned off. Enable them to see your '
        'position on the map.',
      );
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(
          'Location permission was denied. ReliefConnect needs it to show '
          'nearby requests and shelters.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'Location permission is permanently denied. Enable it from app '
        'settings to use the map.',
      );
    }
  }

  /// One-shot current position fetch. Call [ensureReady] first, or catch
  /// the thrown [LocationServiceException] / [TimeoutException].
  Future<Position> getCurrentLocation({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    await ensureReady();
    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    ).timeout(timeout);
  }

  /// Live stream of position updates, e.g. for a "you are here" marker.
  /// [distanceFilterMeters] throttles updates to save battery — sensible
  /// default for a walking/vehicle relief volunteer.
  Stream<Position> watchPosition({int distanceFilterMeters = 10}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    );
  }

  /// Straight-line distance in meters between two coordinates.
  double distanceBetween(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  /// Formats a meter distance into a short human string, e.g. "850 m" or
  /// "2.3 km" — used by request_card.dart.
  String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Opens the device's app settings screen — call this when permission is
  /// denied forever so the user has a path forward.
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Opens the device's location settings screen (to toggle GPS on).
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

class LocationServiceException implements Exception {
  final String message;
  const LocationServiceException(this.message);

  @override
  String toString() => message;
}
