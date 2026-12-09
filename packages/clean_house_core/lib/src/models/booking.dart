import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

enum BookingStatus {
  pending,
  confirmed,
  assigned,
  enRoute,
  inProgress,
  completed,
  cancelled,
}

/// Ephemeral service address attached to a single booking.
///
/// Clean House does not persist customer profiles or address books.
@freezed
abstract class ServiceAddress with _$ServiceAddress {
  const factory ServiceAddress({
    required String line1,
    String? line2,
    required String locality,
    required String city,
    required String postalCode,
    double? latitude,
    double? longitude,
  }) = _ServiceAddress;

  factory ServiceAddress.fromJson(Map<String, dynamic> json) =>
      _$ServiceAddressFromJson(json);
}

/// Privacy-conscious booking record without persistent customer profile IDs.
@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String bookingCode,
    required String contactName,
    required String contactPhone,
    required ServiceAddress address,
    required DateTime scheduledAt,
    required List<String> serviceIds,
    required int totalAmountInPaise,
    required BookingStatus status,
    String? assignedTeamId,
    String? notes,
    required DateTime createdAt,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}
