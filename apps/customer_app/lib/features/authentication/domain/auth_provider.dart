import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(SupabaseConfig.fromEnvironment()),
);

class AuthNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState.guest();

  Future<void> restore() async {
    state = await ref.read(authRepositoryProvider).restoreSession();
  }

  Future<AuthSessionState> signIn({
    required String email,
    required String password,
  }) async {
    final next = await ref
        .read(authRepositoryProvider)
        .signInWithEmail(email: email, password: password);
    state = next;
    return next;
  }

  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final next = await ref.read(authRepositoryProvider).signUpClient(
          email: email,
          password: password,
          fullName: fullName,
        );
    state = next;
    return next;
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthSessionState.guest();
  }
}

final authSessionProvider = NotifierProvider<AuthNotifier, AuthSessionState>(
  AuthNotifier.new,
);
