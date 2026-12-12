import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';
import '../data/guest_session_repository.dart';
import 'auth_models.dart';

final guestSessionRepositoryProvider = Provider<GuestSessionRepository>(
  (ref) => InMemoryGuestSessionRepository(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(
    SupabaseConfig.fromEnvironment(),
    ref.watch(guestSessionRepositoryProvider),
  ),
);

class AuthNotifier extends Notifier<AuthSessionState> {
  StreamSubscription<AuthChangeEvent>? _sub;

  @override
  AuthSessionState build() {
    _sub?.cancel();
    _sub = ref.read(authRepositoryProvider).authEvents().listen((event) {
      if (event == AuthChangeEvent.signedOut) {
        state = const AuthSessionState.unauthenticated();
      } else if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.tokenRefreshed ||
          event == AuthChangeEvent.userUpdated) {
        unawaited(restore());
      }
    });
    ref.onDispose(() => _sub?.cancel());

    // Start in loading state until restore() completes on launch.
    unawaited(restore());
    return const AuthSessionState.loading();
  }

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

  Future<void> signInWithGoogle() async {
    await ref.read(authRepositoryProvider).signInWithGoogle();
  }

  Future<void> continueAsGuest() async {
    state = await ref.read(authRepositoryProvider).activateGuestSession();
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthSessionState.unauthenticated();
  }
}

final authSessionProvider = NotifierProvider<AuthNotifier, AuthSessionState>(
  AuthNotifier.new,
);
