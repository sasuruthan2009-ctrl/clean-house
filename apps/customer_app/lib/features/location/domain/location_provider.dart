import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/domain/cart_provider.dart';
import '../data/location_service.dart';

enum LocationDetectionStatus {
  initial,
  loading,
  success,
  permissionDenied,
  permissionPermanentlyDenied,
  gpsDisabled,
  failure,
}

class LocationDetectionState {
  const LocationDetectionState({
    this.status = LocationDetectionStatus.initial,
    this.message,
    this.detected,
  });

  final LocationDetectionStatus status;
  final String? message;
  final DetectedLocationResult? detected;

  bool get isLoading => status == LocationDetectionStatus.loading;
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

class LocationDetectionNotifier extends Notifier<LocationDetectionState> {
  static const permissionDeniedMessage =
      'Location permission is required to detect your area.';
  static const gpsDisabledMessage =
      'Turn on location services to detect your area.';
  static const failureMessage =
      "Couldn't detect your location. Try again.";

  @override
  LocationDetectionState build() {
    final visit = ref.watch(ephemeralVisitProvider);
    if (visit.area.trim().isNotEmpty) {
      return LocationDetectionState(
        status: LocationDetectionStatus.success,
        detected: DetectedLocationResult(
          area: visit.area,
          cityLine: visit.cityLine,
        ),
      );
    }
    return const LocationDetectionState();
  }

  Future<void> detectCurrentLocation() async {
    if (state.isLoading) return;
    final service = ref.read(locationServiceProvider);

    final enabled = await service.isLocationServiceEnabled();
    if (!enabled) {
      state = const LocationDetectionState(
        status: LocationDetectionStatus.gpsDisabled,
        message: gpsDisabledMessage,
      );
      return;
    }

    var permission = await service.checkPermission();
    if (permission == LocationPermissionResult.permanentlyDenied ||
        permission == LocationPermissionResult.restricted) {
      state = const LocationDetectionState(
        status: LocationDetectionStatus.permissionPermanentlyDenied,
        message: permissionDeniedMessage,
      );
      return;
    }

    if (permission == LocationPermissionResult.denied) {
      permission = await service.requestPermission();
      if (permission == LocationPermissionResult.permanentlyDenied ||
          permission == LocationPermissionResult.restricted) {
        state = const LocationDetectionState(
          status: LocationDetectionStatus.permissionPermanentlyDenied,
          message: permissionDeniedMessage,
        );
        return;
      }
      if (permission != LocationPermissionResult.granted) {
        state = const LocationDetectionState(
          status: LocationDetectionStatus.permissionDenied,
          message: permissionDeniedMessage,
        );
        return;
      }
    }

    state = const LocationDetectionState(
      status: LocationDetectionStatus.loading,
      message: 'Detecting location...',
    );

    try {
      final coords = await service.getCurrentCoordinates();
      final resolved = await service.reverseGeocode(
        latitude: coords.latitude,
        longitude: coords.longitude,
      );

      final current = ref.read(ephemeralVisitProvider);
      ref.read(ephemeralVisitProvider.notifier).updateAddress(
            area: resolved.area,
            addressNote: current.addressNote,
            cityLine: resolved.cityLine,
          );

      state = LocationDetectionState(
        status: LocationDetectionStatus.success,
        detected: resolved,
      );
    } on TimeoutException {
      state = const LocationDetectionState(
        status: LocationDetectionStatus.failure,
        message: failureMessage,
      );
    } catch (_) {
      state = const LocationDetectionState(
        status: LocationDetectionStatus.failure,
        message: failureMessage,
      );
    }
  }

  void setManualArea({
    required String area,
    String cityLine = '',
  }) {
    final trimmedArea = area.trim();
    if (trimmedArea.isEmpty) return;
    final trimmedCity = cityLine.trim();

    final current = ref.read(ephemeralVisitProvider);
    ref.read(ephemeralVisitProvider.notifier).updateAddress(
          area: trimmedArea,
          addressNote: current.addressNote,
          cityLine: trimmedCity,
        );

    state = LocationDetectionState(
      status: LocationDetectionStatus.success,
      detected: DetectedLocationResult(
        area: trimmedArea,
        cityLine: trimmedCity,
      ),
    );
  }
}

final locationDetectionProvider =
    NotifierProvider<LocationDetectionNotifier, LocationDetectionState>(
  LocationDetectionNotifier.new,
);
