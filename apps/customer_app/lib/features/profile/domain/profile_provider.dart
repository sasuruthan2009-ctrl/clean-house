import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';
import 'profile_models.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(SupabaseConfig.fromEnvironment()),
);

class CustomerSessionNotifier extends Notifier<CustomerSessionState> {
  @override
  CustomerSessionState build() {
    return ref.watch(profileRepositoryProvider).getCurrentSession();
  }

  void refresh() {
    state = ref.read(profileRepositoryProvider).getCurrentSession();
  }

  Future<void> endSession() async {
    await ref.read(profileRepositoryProvider).endSession();
    state = const CustomerSessionState.guest();
  }
}

final customerSessionProvider =
    NotifierProvider<CustomerSessionNotifier, CustomerSessionState>(
  CustomerSessionNotifier.new,
);

final authorizedBookingsProvider =
    FutureProvider<List<AuthorizedBookingSummary>>((ref) async {
  final session = ref.watch(customerSessionProvider);
  if (!session.isAuthenticated) return const [];
  return ref.read(profileRepositoryProvider).fetchAuthorizedBookings();
});
