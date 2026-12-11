import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingTrackingDetails {
  const BookingTrackingDetails({
    required this.authorized,
    required this.bookingId,
    required this.bookingCode,
    required this.serviceTitle,
    required this.status,
    required this.totalAmountPaise,
    this.scheduledAt,
    this.assignedWorker,
    this.addressArea = '',
  });

  final bool authorized;
  final String bookingId;
  final String bookingCode;
  final String serviceTitle;
  final String status;
  final int totalAmountPaise;
  final DateTime? scheduledAt;
  final String? assignedWorker;
  final String addressArea;
}

abstract interface class BookingTrackingRepository {
  Future<BookingTrackingDetails?> trackBooking(
    String bookingCode, {
    String? guestTrackingToken,
  });
}

class SupabaseBookingTrackingRepository implements BookingTrackingRepository {
  SupabaseBookingTrackingRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<BookingTrackingDetails?> trackBooking(
    String bookingCode, {
    String? guestTrackingToken,
  }) async {
    final code = bookingCode.trim().toUpperCase();
    if (code.isEmpty) return null;
    if (!_config.isConfigured) {
      throw const NetworkFailure(
        'Unable to connect right now. Please check your connection and try again.',
      );
    }

    try {
      final raw = await Supabase.instance.client.rpc(
        'track_booking_secure',
        params: {
          'p_booking_code': code,
          if (guestTrackingToken != null && guestTrackingToken.isNotEmpty)
            'p_tracking_token': guestTrackingToken,
        },
      );
      if (raw == null) return null;

      final map = raw as Map<String, dynamic>;
      final authorized = map['authorized'] == true;
      if (!authorized) {
        return BookingTrackingDetails(
          authorized: false,
          bookingId: '',
          bookingCode: code,
          serviceTitle: '',
          status: '',
          totalAmountPaise: 0,
        );
      }

      return BookingTrackingDetails(
        authorized: true,
        bookingId: map['booking_id']?.toString() ?? '',
        bookingCode: map['booking_code']?.toString() ?? code,
        serviceTitle: map['service_title']?.toString() ?? 'Cleaning Visit',
        status: map['status']?.toString() ?? 'pending',
        totalAmountPaise:
            (map['total_amount_paise'] as num?)?.toInt() ?? 0,
        scheduledAt: DateTime.tryParse(map['scheduled_at']?.toString() ?? ''),
        assignedWorker: map['assigned_worker']?.toString(),
        addressArea: map['address_area']?.toString() ?? '',
      );
    } catch (e, st) {
      AppLogger.error('Booking tracking failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to load booking details right now. Please try again.',
      );
    }
  }
}
