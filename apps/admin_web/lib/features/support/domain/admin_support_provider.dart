import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_support_repository.dart';

final adminSupportRepositoryProvider = Provider<AdminSupportRepository>(
  (ref) => SupabaseAdminSupportRepository(SupabaseConfig.fromEnvironment()),
);

final adminFaqsProvider = FutureProvider<List<AdminFaqItem>>((ref) {
  return ref.read(adminSupportRepositoryProvider).fetchFaqs();
});
