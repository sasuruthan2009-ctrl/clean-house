import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/domain/auth_provider.dart';
import '../data/worker_repository.dart';

final workerRepositoryProvider = Provider<WorkerRepository>(
  (ref) => SupabaseWorkerRepository(SupabaseConfig.fromEnvironment()),
);

final workerProfileProvider = FutureProvider<WorkerSummary?>((ref) async {
  final auth = ref.watch(authSessionProvider);
  if (auth.role != AppRole.worker) return null;
  return ref.read(workerRepositoryProvider).fetchMyWorkerProfile();
});

final workerAssignmentsProvider =
    FutureProvider<List<WorkerAssignment>>((ref) async {
  final auth = ref.watch(authSessionProvider);
  if (auth.role != AppRole.worker) return const [];
  return ref.read(workerRepositoryProvider).fetchMyAssignments();
});

class WorkerLocationSharingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setSharing(bool enabled) => state = enabled;
}

final workerLocationSharingProvider =
    NotifierProvider<WorkerLocationSharingNotifier, bool>(
  WorkerLocationSharingNotifier.new,
);
