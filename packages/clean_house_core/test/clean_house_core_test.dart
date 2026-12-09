import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SupabaseConfig reads empty values safely by default', () {
    final config = SupabaseConfig.fromEnvironment();
    expect(config.isConfigured, isFalse);
  });

  test('CurrencyFormatter formats paise into INR string', () {
    expect(CurrencyFormatter.formatInrFromPaise(149900), '₹1,499');
    expect(CurrencyFormatter.formatInrFromPaise(10000000), '₹1,00,000');
  });

  test('Booking serializes and deserializes cleanly', () {
    final booking = Booking(
      id: 'b1',
      bookingCode: 'CH-1001',
      contactName: 'Guest',
      contactPhone: '+910000000000',
      address: const ServiceAddress(
        line1: '123 Main St',
        locality: 'Indiranagar',
        city: 'Bengaluru',
        postalCode: '560038',
      ),
      scheduledAt: DateTime.utc(2026, 12, 10, 10),
      serviceIds: const ['s1'],
      totalAmountInPaise: 149900,
      status: BookingStatus.pending,
      createdAt: DateTime.utc(2026, 12, 9, 10),
    );

    final roundTrip = Booking.fromJson(booking.toJson());
    expect(roundTrip, equals(booking));
  });
}
