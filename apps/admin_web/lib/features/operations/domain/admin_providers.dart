import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => SupabaseAdminRepository(SupabaseConfig.fromEnvironment()),
);

final adminDashboardStatsProvider = FutureProvider<AdminDashboardStats>((ref) {
  return ref.read(adminRepositoryProvider).fetchDashboardStats();
});

final adminWorkersProvider = FutureProvider<List<WorkerSummary>>((ref) {
  return ref.read(adminRepositoryProvider).fetchWorkers();
});
