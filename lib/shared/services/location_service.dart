import 'dart:async';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  LocationService._();

  Position? _currentPosition;
  DateTime? _lastLocationUpdate;

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppLogger.error('Location services are disabled');
        // Try to prompt user to enable location services
        return null;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        AppLogger.info('Requesting location permission...');
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          AppLogger.error('Location permissions are denied by user');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        AppLogger.error('Location permissions are permanently denied');
        return null;
      }

      AppLogger.info('Getting current position with high accuracy...');
      // Get current position with increased timeout and better accuracy
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15), // Increased timeout
      );

      _currentPosition = position;
      _lastLocationUpdate = DateTime.now();

      AppLogger.info(
        'Location obtained successfully: ${position.latitude}, ${position.longitude}',
      );

      // Save location to persistent storage
      await SharedPrefsService.saveLocation(
        position.latitude,
        position.longitude,
        null,
      );

      return position;
    } on LocationServiceDisabledException {
      AppLogger.error('Location services are disabled on device');
      return null;
    } on PermissionDeniedException {
      AppLogger.error('Location permission denied');
      return null;
    } catch (e) {
      if (e.toString().contains('timeout') || e.toString().contains('time')) {
        AppLogger.error('Location request timed out');
      } else {
        AppLogger.error('Unexpected error getting location', e);
      }
      return null;
    }
  }

  /// Get cached location if available and recent
  Position? getCachedLocation() {
    if (_currentPosition != null && _lastLocationUpdate != null) {
      final timeSinceUpdate = DateTime.now().difference(_lastLocationUpdate!);
      // Return cached location if it's less than 10 minutes old
      if (timeSinceUpdate.inMinutes < 10) {
        return _currentPosition;
      }
    }
    return null;
  }

  /// Get location with fallback to cached or persistent storage
  Future<Position> getLocationWithFallback() async {
    // Try to get current location
    final currentLocation = await getCurrentLocation();
    if (currentLocation != null) {
      return currentLocation;
    }

    // Fallback to cached location
    final cachedLocation = getCachedLocation();
    if (cachedLocation != null) {
      AppLogger.info('Using cached location from memory');
      return cachedLocation;
    }

    // Fallback to persistent storage (previously saved location)
    final savedLocationData = SharedPrefsService.getSavedLocation();
    if (savedLocationData != null) {
      AppLogger.info('Using previously saved location from storage');
      return Position(
        longitude: savedLocationData['longitude'],
        latitude: savedLocationData['latitude'],
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          savedLocationData['timestamp'] ??
              DateTime.now().millisecondsSinceEpoch,
        ),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    }

    // Final fallback - throw error to prompt user to enable location
    AppLogger.error('Unable to get location - all fallback methods exhausted');
    throw Exception('Location services unavailable. Please enable location services in settings and try again.');
  }

  /// Check if location permission is granted
  Future<bool> isLocationPermissionGranted() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (e) {
      AppLogger.error('Error checking location permission', e);
      return false;
    }
  }

  /// Request location permission
  Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.requestPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (e) {
      AppLogger.error('Error requesting location permission', e);
      return false;
    }
  }

  /// Open app settings for location permission
  Future<void> openLocationSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      AppLogger.error('Error opening location settings', e);
    }
  }

  /// Calculate distance between two points in kilometers
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
          startLatitude,
          startLongitude,
          endLatitude,
          endLongitude,
        ) /
        1000; // Convert to kilometers
  }

  /// Format distance for display
  String formatDistance(double distanceInKm) {
    if (distanceInKm < 1) {
      return '${(distanceInKm * 1000).toInt()} m';
    } else {
      return '${distanceInKm.toStringAsFixed(1)} km';
    }
  }

  /// Get address from coordinates (requires reverse geocoding package)
  /// This is a placeholder - you can implement with geocoding package if needed
  Future<String?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      ).timeout(const Duration(seconds: 10));

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final locality = place.locality ?? '';
        final adminArea = place.administrativeArea ?? '';
        final country = place.country ?? '';

        // Create a readable address
        final addressComponents = <String>[];

        if (locality.isNotEmpty) {
          addressComponents.add(locality);
        }
        if (adminArea.isNotEmpty && adminArea != locality) {
          addressComponents.add(adminArea);
        }
        // if (country.isNotEmpty) {
        //   addressComponents.add(country);
        // }

        final address = addressComponents.join(', ');

        AppLogger.info('Address resolved: $address');
        AppLogger.info('City: $locality, State: $adminArea, Country: $country');

        // Save address to persistent storage
        if (address.isNotEmpty) {
          await SharedPrefsService.saveLocation(latitude, longitude, address);
        }

        return address.isNotEmpty ? address : null;
      }

      return null;
    } catch (e) {
      AppLogger.error('Error getting address from coordinates', e);
      // Return coordinates as fallback
      return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    }
  }
}
