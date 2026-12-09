import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Privacy-conscious one-shot service location model (never persisted).
class ServiceLocationInput {
  const ServiceLocationInput({
    required this.area,
    required this.cityLine,
    this.addressLine = '',
    this.latitude,
    this.longitude,
  });

  final String area;
  final String cityLine;
  final String addressLine;
  final double? latitude;
  final double? longitude;
}

enum LocationPermissionResult {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

class DetectedLocationResult {
  const DetectedLocationResult({
    required this.area,
    required this.cityLine,
    this.state,
  });

  final String area;
  final String cityLine;
  final String? state;
}

/// Requests device location only on explicit user action without continuous tracking.
abstract interface class LocationService {
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermissionResult> checkPermission();
  Future<LocationPermissionResult> requestPermission();
  Future<({double latitude, double longitude})> getCurrentCoordinates({
    Duration timeout = const Duration(seconds: 12),
  });
  Future<DetectedLocationResult> reverseGeocode({
    required double latitude,
    required double longitude,
  });
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}

class GeolocatorLocationService implements LocationService {
  static LocationPermissionResult _mapPermission(LocationPermission p) {
    switch (p) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionResult.granted;
      case LocationPermission.denied:
        return LocationPermissionResult.denied;
      case LocationPermission.deniedForever:
        return LocationPermissionResult.permanentlyDenied;
      case LocationPermission.unableToDetermine:
        return LocationPermissionResult.restricted;
    }
  }

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermissionResult> checkPermission() async =>
      _mapPermission(await Geolocator.checkPermission());

  @override
  Future<LocationPermissionResult> requestPermission() async =>
      _mapPermission(await Geolocator.requestPermission());

  @override
  Future<({double latitude, double longitude})> getCurrentCoordinates({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: timeout,
      ),
    );
    return (latitude: pos.latitude, longitude: pos.longitude);
  }

  @override
  Future<DetectedLocationResult> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final placemarks = await Geocoding().placemarkFromCoordinates(
      latitude,
      longitude,
    );
    if (placemarks.isEmpty) {
      throw const NotFoundFailure('No address found for coordinates.');
    }

    final place = placemarks.first;
    final candidates = [
      place.subLocality,
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
    ]
        .map((e) => (e ?? '').trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (candidates.isEmpty) {
      throw const NotFoundFailure('Unable to resolve readable locality.');
    }

    final area = candidates.first;
    final city = (place.locality ?? '').trim();
    final state = (place.administrativeArea ?? '').trim();
    final cityLineParts = <String>[
      if (city.isNotEmpty) city,
      if (state.isNotEmpty && state != city) state,
    ];

    return DetectedLocationResult(
      area: area,
      cityLine: cityLineParts.join(', '),
      state: state.isEmpty ? null : state,
    );
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
