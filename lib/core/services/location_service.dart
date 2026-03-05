import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  Future<GeoPoint> getCurrentGeoPoint() async {
    // Step 1 — check if location service is enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    // Step 2 — request permission
    PermissionStatus status = await Permission.location.request();

    if (status.isDenied) {
      throw Exception('Location permission is required');
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      throw Exception('Please enable location permission from settings');
    }

    // Step 3 — get actual position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Step 4 — return as GeoPoint for Firestore
    return GeoPoint(position.latitude, position.longitude);
  }
}
