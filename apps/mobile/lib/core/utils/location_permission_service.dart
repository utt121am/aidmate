import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationPermissionResult {
  const LocationPermissionResult({required this.granted, required this.message, this.position});

  final bool granted;
  final String message;
  final Position? position;
}

class LocationPermissionService {
  const LocationPermissionService();

  Future<LocationPermissionResult> requestAndGetLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationPermissionResult(
          granted: false,
          message: 'Location services are turned off. Please enable location and try again, or enter your area manually.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationPermissionResult(
          granted: false,
          message: 'Location permission was not granted. You can enter your area manually.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationPermissionResult(
          granted: false,
          message: 'Location permission is blocked. Please allow it in system settings, or enter your area manually.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
      );
      return LocationPermissionResult(
        granted: true,
        message: 'Location access granted for nearby help (demo uses sample listings).',
        position: position,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Location permission/location error: $e');
      }
      return const LocationPermissionResult(
        granted: false,
        message: 'Could not access location right now. You can enter your area manually.',
      );
    }
  }
}
