import 'package:flutter/services.dart';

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

/// Requests device location only on explicit user action without continuous tracking.
abstract interface class LocationService {
  Future<bool> hasOrRequestWhenInUsePermission();
}

class PlatformLocationService implements LocationService {
  static const _channel = MethodChannel('com.cleanhouse/location');

  @override
  Future<bool> hasOrRequestWhenInUsePermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestWhenInUse');
      return granted ?? false;
    } on MissingPluginException {
      // Fallback to manual entry when native location channel is unavailable.
      return false;
    } catch (_) {
      return false;
    }
  }
}
