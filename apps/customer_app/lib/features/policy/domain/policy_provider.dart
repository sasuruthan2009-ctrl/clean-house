import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/policy_repository.dart';

final policyRepositoryProvider = Provider<PolicyRepository>(
  (ref) => SupabasePolicyRepository(SupabaseConfig.fromEnvironment()),
);

final policiesProvider = FutureProvider<List<PlatformPolicy>>((ref) {
  return ref.read(policyRepositoryProvider).fetchPolicies();
});
