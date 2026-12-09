import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/data/catalog_data.dart';

class ValidatedBookingResult {
  const ValidatedBookingResult({
    required this.bookingId,
    required this.bookingCode,
    required this.totalAmountPaise,
    required this.status,
  });

  final String bookingId;
  final String bookingCode;
  final int totalAmountPaise;
  final String status;
}

class BookingPriceChangedFailure implements Exception {
  const BookingPriceChangedFailure(
    this.message, {
    required this.updatedTotalPaise,
  });

  final String message;
  final int updatedTotalPaise;
}

abstract interface class CartRepository {
  Future<Map<String, CatalogService>> fetchAuthoritativeServices();
  Future<ValidatedBookingResult> createValidatedBooking({
    required List<({String serviceId, int quantity})> items,
    required Map<String, dynamic> ephemeralAddress,
    required DateTime scheduledAt,
    required int expectedTotalPaise,
  });
}

class SupabaseCartRepository implements CartRepository {
  SupabaseCartRepository(this._config);

  final SupabaseConfig _config;

  static const Map<String, ServiceCategory> _categoryByKey = {
    'regular_home': ServiceCategory.regularHome,
    'deep_cleaning': ServiceCategory.deepCleaning,
    'kitchen': ServiceCategory.kitchen,
    'bathroom': ServiceCategory.bathroom,
    'sofa_upholstery': ServiceCategory.sofaUpholstery,
    'carpet_rug': ServiceCategory.carpetRug,
    'window': ServiceCategory.window,
    'pest_control': ServiceCategory.pestControl,
  };

  bool get _hasClient => _config.isConfigured;

  @override
  Future<Map<String, CatalogService>> fetchAuthoritativeServices() async {
    if (!_hasClient) {
      throw const NetworkFailure(
        'Unable to load services right now. Please check your connection and try again.',
      );
    }

    try {
      final rows = await Supabase.instance.client
          .from('services')
          .select(
            'id, title, category, description, duration_minutes, base_price_paise, is_active',
          )
          .eq('is_active', true);

      final result = <String, CatalogService>{};
      for (final raw in (rows as List<dynamic>)) {
        final map = raw as Map<String, dynamic>;
        final id = map['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final localMeta = kCatalogServices.cast<CatalogService?>().firstWhere(
              (s) => s?.id == id,
              orElse: () => null,
            );
        final durationMins = (map['duration_minutes'] as num?)?.toInt() ?? 60;
        final categoryKey = map['category']?.toString() ?? '';
        final category =
            _categoryByKey[categoryKey] ?? ServiceCategory.regularHome;

        result[id] = CatalogService(
          id: id,
          title: map['title']?.toString() ?? localMeta?.title ?? id,
          shortTitle: localMeta?.shortTitle ??
              map['title']?.toString() ??
              'Cleaning Service',
          categoryLabel: localMeta?.categoryLabel ?? 'Cleaning Service',
          category: category,
          durationLabel: '$durationMins mins',
          description: map['description']?.toString() ??
              localMeta?.description ??
              '',
          priceInPaise: (map['base_price_paise'] as num?)?.toInt() ?? 0,
          imageAsset: localMeta?.imageAsset ?? 'assets/images/home-1.jpg',
          rating: localMeta?.rating ?? '4.9',
          reviewCount: localMeta?.reviewCount ?? 0,
          teamLabel: localMeta?.teamLabel ?? 'Cleaning team',
        );
      }
      return result;
    } catch (e, st) {
      AppLogger.error(
        'Failed to fetch authoritative services',
        error: e,
        stackTrace: st,
      );
      throw const NetworkFailure(
        'Unable to load latest service pricing. Please try again.',
      );
    }
  }

  @override
  Future<ValidatedBookingResult> createValidatedBooking({
    required List<({String serviceId, int quantity})> items,
    required Map<String, dynamic> ephemeralAddress,
    required DateTime scheduledAt,
    required int expectedTotalPaise,
  }) async {
    if (items.isEmpty) {
      throw const ValidationFailure('Your cart is empty.');
    }
    if (!_hasClient) {
      throw const NetworkFailure(
        'Unable to connect right now. Please check your connection and try again.',
      );
    }

    try {
      final payload = items
          .map((e) => {'service_id': e.serviceId, 'quantity': e.quantity})
          .toList();

      final raw = await Supabase.instance.client.rpc(
        'create_validated_booking',
        params: {
          'p_items': payload,
          'p_ephemeral_address': ephemeralAddress,
          'p_scheduled_at': scheduledAt.toUtc().toIso8601String(),
          'p_expected_total_paise': expectedTotalPaise,
        },
      );

      final map = raw as Map<String, dynamic>;
      return ValidatedBookingResult(
        bookingId: map['booking_id']?.toString() ?? '',
        bookingCode: map['booking_code']?.toString() ?? '',
        totalAmountPaise: (map['total_amount_paise'] as num?)?.toInt() ?? 0,
        status: map['status']?.toString() ?? 'pending',
      );
    } on PostgrestException catch (e) {
      final msg = e.message;
      if (msg.contains('PRICE_CHANGED:')) {
        final updated = int.tryParse(msg.split('PRICE_CHANGED:').last.trim()) ??
            expectedTotalPaise;
        throw BookingPriceChangedFailure(
          'Service prices have changed. Review the updated total and try again.',
          updatedTotalPaise: updated,
        );
      }
      if (msg.contains('SERVICE_UNAVAILABLE:')) {
        throw const ValidationFailure(
          'One or more selected services are currently unavailable.',
        );
      }
      if (msg.contains('CART_EMPTY:')) {
        throw const ValidationFailure('Your cart is empty.');
      }
      AppLogger.error('Booking validation failed', error: e);
      throw const NetworkFailure(
        'Unable to confirm your booking right now. Please try again.',
      );
    } catch (e, st) {
      AppLogger.error('Booking creation failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to connect right now. Please check your connection and try again.',
      );
    }
  }
}
