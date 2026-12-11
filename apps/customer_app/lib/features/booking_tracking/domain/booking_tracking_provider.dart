import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/booking_tracking_repository.dart';

final bookingTrackingRepositoryProvider = Provider<BookingTrackingRepository>(
  (ref) => SupabaseBookingTrackingRepository(SupabaseConfig.fromEnvironment()),
);

final bookingTrackingProvider =
    FutureProvider.family<BookingTrackingDetails?, String>((ref, code) {
  return ref.read(bookingTrackingRepositoryProvider).trackBooking(code);
});
