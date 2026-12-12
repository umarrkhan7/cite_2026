import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../utils/strings/app_strings.dart';

enum LocationIssue { serviceOff, denied, deniedForever }

class LocationException implements Exception {
  LocationException(this.issue);
  final LocationIssue issue;

  String get message => switch (issue) {
    LocationIssue.serviceOff => AppStrings.locationOff,
    LocationIssue.denied => AppStrings.locationDenied,
    LocationIssue.deniedForever => AppStrings.locationDeniedForever,
  };

  @override
  String toString() => message;
}

/// Wraps geolocator: permission flow + current position, with clear errors.
class LocationService extends GetxService {
  Position? lastPosition;

  Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationException(LocationIssue.serviceOff);
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) {
      throw LocationException(LocationIssue.denied);
    }
    if (perm == LocationPermission.deniedForever) {
      throw LocationException(LocationIssue.deniedForever);
    }
    try {
      lastPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      // Timeout indoors: fall back to the last known fix if there is one.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) rethrow;
      lastPosition = last;
    }
    return lastPosition!;
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
  Future<void> openAppSettings() => Geolocator.openAppSettings();
}
