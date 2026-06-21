import 'dart:math';
import 'package:geolocator/geolocator.dart';

/// GPS Validation result model representing status, distance, and potential errors.
class GPSValidationResult {
  final String status; // 'IN_AREA', 'OUTSIDE_AREA', 'PERMISSION_DENIED', 'SERVICE_DISABLED', 'ERROR'
  final double? distanceMeters;
  final String? errorMessage;

  const GPSValidationResult({
    required this.status,
    this.distanceMeters,
    this.errorMessage,
  });

  bool get isInArea => status == 'IN_AREA';

  @override
  String toString() {
    return 'GPSValidationResult(status: $status, distanceMeters: $distanceMeters, errorMessage: $errorMessage)';
  }
}

/// Helper class to validate user coordinate proximity to factory office.
class GPSValidator {
  // Office coordinate constants (WGS 84)
  static const double officeLatitude = -6.2088;
  static const double officeLongitude = 106.8456;
  static const double maxRadiusMeters = 500.0;

  /// Calculates the distance between two coordinates in meters using the Haversine formula.
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371000; // Earth's mean radius in meters
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180;
  }

  /// Determines the current position of the user.
  ///
  /// Requests permissions if they are not already granted and verifies if
  /// location services are enabled on the device.
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const PermissionDeniedException('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Validates the user's current location relative to the office boundary.
  ///
  /// Takes an optional [customPositionGetter] to facilitate unit testing
  /// by overriding the native device GPS call.
  Future<GPSValidationResult> validateUserLocation({
    Future<Position> Function()? customPositionGetter,
  }) async {
    try {
      final Position position = customPositionGetter != null
          ? await customPositionGetter()
          : await _determinePosition();

      final double distance = calculateDistance(
        position.latitude,
        position.longitude,
        officeLatitude,
        officeLongitude,
      );

      final String status = distance <= maxRadiusMeters ? 'IN_AREA' : 'OUTSIDE_AREA';

      return GPSValidationResult(
        status: status,
        distanceMeters: distance,
      );
    } on LocationServiceDisabledException {
      return const GPSValidationResult(
        status: 'SERVICE_DISABLED',
        errorMessage: 'Location services are disabled. Please enable them in settings.',
      );
    } on PermissionDeniedException catch (e) {
      return GPSValidationResult(
        status: 'PERMISSION_DENIED',
        errorMessage: e.message ?? 'Location permission denied.',
      );
    } catch (e) {
      return GPSValidationResult(
        status: 'ERROR',
        errorMessage: 'An unexpected error occurred: $e',
      );
    }
  }
}
