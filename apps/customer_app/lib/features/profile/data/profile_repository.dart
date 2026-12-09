import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/profile_models.dart';

abstract interface class ProfileRepository {
  CustomerSessionState getCurrentSession();
  Future<List<AuthorizedBookingSummary>> fetchAuthorizedBookings();
  Future<void> endSession();
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._config);

  final SupabaseConfig _config;

  bool get _hasClient => _config.isConfigured;

  @override
  CustomerSessionState getCurrentSession() {
    if (!_hasClient) return const CustomerSessionState.guest();

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return const CustomerSessionState.guest();

      final metaName = user.userMetadata?['full_name'] as String?;
      return CustomerSessionState(
        isAuthenticated: true,
        displayName: metaName,
        sessionDetail: user.email ?? user.phone ?? 'Authenticated session',
      );
    } catch (e, st) {
      AppLogger.warning('Unable to read Supabase auth session: $e');
      AppLogger.debug('$st');
      return const CustomerSessionState.guest();
    }
  }

  @override
  Future<List<AuthorizedBookingSummary>> fetchAuthorizedBookings() async {
    final session = getCurrentSession();
    if (!session.isAuthenticated || !_hasClient) {
      // Guest sessions never expose stored customer booking histories.
      return const [];
    }

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return const [];

      final rows = await Supabase.instance.client
          .from('bookings')
          .select('id, booking_code, service_title, scheduled_at, status')
          .eq('user_id', user.id)
          .order('scheduled_at', ascending: false)
          .limit(20);

      return (rows as List<dynamic>).map((raw) {
        final map = raw as Map<String, dynamic>;
        return AuthorizedBookingSummary(
          bookingId: map['id']?.toString() ?? '',
          bookingCode: map['booking_code']?.toString() ?? '',
          serviceTitle: map['service_title']?.toString() ?? 'Cleaning Visit',
          scheduledLabel: map['scheduled_at']?.toString() ?? '',
          statusLabel: map['status']?.toString() ?? 'pending',
        );
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Failed to fetch authorized bookings',
        error: e,
        stackTrace: st,
      );
      throw const NetworkFailure('Unable to load your bookings right now.');
    }
  }

  @override
  Future<void> endSession() async {
    if (!_hasClient) return;
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      AppLogger.warning('Sign-out skipped: $e');
    }
  }
}
