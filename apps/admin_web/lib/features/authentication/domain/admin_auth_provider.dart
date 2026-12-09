import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_auth_repository.dart';

final adminAuthRepositoryProvider = Provider<AdminAuthRepository>(
  (ref) => SupabaseAdminAuthRepository(SupabaseConfig.fromEnvironment()),
);

class AdminAuthNotifier extends Notifier<AdminSessionState> {
  @override
  AdminSessionState build() => const AdminSessionState.unauthenticated();

  Future<void> restore() async {
    state = await ref.read(adminAuthRepositoryProvider).restoreSession();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = await ref
        .read(adminAuthRepositoryProvider)
        .signIn(email: email, password: password);
  }

  Future<void> signOut() async {
    await ref.read(adminAuthRepositoryProvider).signOut();
    state = const AdminSessionState.unauthenticated();
  }
}

final adminAuthProvider =
    NotifierProvider<AdminAuthNotifier, AdminSessionState>(
  AdminAuthNotifier.new,
);
