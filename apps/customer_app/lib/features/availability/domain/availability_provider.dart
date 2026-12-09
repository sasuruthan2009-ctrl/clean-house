import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/availability_repository.dart';

final availabilityRepositoryProvider = Provider<AvailabilityRepository>(
  (ref) => SupabaseAvailabilityRepository(SupabaseConfig.fromEnvironment()),
);

final availableWorkersProvider =
    FutureProvider.family<List<WorkerSummary>, String?>((ref, area) {
  return ref.read(availabilityRepositoryProvider).fetchAvailableWorkers(
        area: area,
      );
});
