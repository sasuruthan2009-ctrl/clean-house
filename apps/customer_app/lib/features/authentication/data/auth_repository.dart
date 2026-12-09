import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_models.dart';
import 'guest_session_repository.dart';

abstract interface class AuthRepository {
  Future<AuthSessionState> restoreSession();
  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  });
  Future<void> requestPasswordReset(String email);
  Future<AuthSessionState> activateGuestSession();
  Future<void> signOut();
  Stream<AuthChangeEvent> authEvents();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._config, this._guestRepo);

  final SupabaseConfig _config;
  final GuestSessionRepository _guestRepo;

  bool get _hasClient => _config.isConfigured;

  @override
  Stream<AuthChangeEvent> authEvents() {
    if (!_hasClient) return const Stream.empty();
    try {
      return Supabase.instance.client.auth.onAuthStateChange
          .map((data) => data.event);
    } catch (_) {
      return const Stream.empty();
    }
  }

  @override
  Future<AuthSessionState> restoreSession() async {
    if (_hasClient) {
      try {
        final session = Supabase.instance.client.auth.currentSession;
        final user = Supabase.instance.client.auth.currentUser;
        if (session != null && user != null && !session.isExpired) {
          return await _resolveAuthenticatedState(user);
        }
      } catch (e) {
        AppLogger.warning('Unable to restore Supabase auth session: $e');
      }
    }

    if (_guestRepo.isGuestActive()) {
      return const AuthSessionState.guest();
    }
    return const AuthSessionState.unauthenticated();
  }

  @override
  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw const ValidationFailure('Email and password are required.');
    }
    if (!_hasClient) {
      throw const ConfigurationFailure(
        'Authentication requires Supabase configuration (SUPABASE_URL and '
        'SUPABASE_ANON_KEY).',
      );
    }

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = res.user;
      if (user == null || res.session == null) {
        throw const UnauthorizedFailure('Invalid login credentials.');
      }
      await _guestRepo.setGuestActive(false);
      return await _resolveAuthenticatedState(user);
    } on AppFailure {
      rethrow;
    } on AuthException catch (e) {
      throw UnauthorizedFailure(e.message);
    } catch (e, st) {
      AppLogger.error('Sign-in failed', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to sign in right now.');
    }
  }

  @override
  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.length < 6) {
      throw const ValidationFailure(
        'Enter a valid email and a password of at least 6 characters.',
      );
    }
    if (!_hasClient) {
      throw const ConfigurationFailure(
        'Client registration requires Supabase configuration.',
      );
    }

    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: trimmedEmail,
        password: password,
        data: fullName != null && fullName.trim().isNotEmpty
            ? {'full_name': fullName.trim()}
            : null,
      );
      final user = res.user;
      if (user == null) {
        throw const NetworkFailure('Unable to create client account.');
      }
      if (res.session == null) {
        // Email confirmation required; remain unauthenticated until confirmed.
        return const AuthSessionState.unauthenticated(
          errorMessage:
              'Account created. Please verify your email before signing in.',
        );
      }
      await _guestRepo.setGuestActive(false);
      return await _resolveAuthenticatedState(user);
    } on AuthException catch (e) {
      throw ValidationFailure(e.message);
    } catch (e, st) {
      AppLogger.error('Client registration failed', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to register right now.');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Please enter your email address.');
    }
    if (!_hasClient) {
      throw const ConfigurationFailure(
        'Password reset requires Supabase configuration.',
      );
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(trimmed);
    } on AuthException catch (e) {
      throw ValidationFailure(e.message);
    } catch (_) {
      throw const NetworkFailure('Unable to send password reset email.');
    }
  }

  @override
  Future<AuthSessionState> activateGuestSession() async {
    await _guestRepo.setGuestActive(true);
    return const AuthSessionState.guest();
  }

  Future<AuthSessionState> _resolveAuthenticatedState(User user) async {
    try {
      final row = await Supabase.instance.client
          .from('user_roles')
          .select('role')
          .eq('user_id', user.id)
          .maybeSingle();

      final rawRole = row?['role'] as String?;
      final role = AppRole.fromServerClaim(rawRole);
      if (row == null || role == AppRole.guest) {
        return AuthSessionState.accessDenied(
          message:
              'Your account role is missing or invalid. Please contact support.',
          userId: user.id,
          email: user.email,
        );
      }
      if (role == AppRole.admin) {
        return AuthSessionState.accessDenied(
          message:
              'Administrator accounts must use the Clean House Admin Web console.',
          userId: user.id,
          email: user.email,
        );
      }

      return AuthSessionState(
        status: AuthStatus.authenticated,
        role: role,
        userId: user.id,
        email: user.email,
        displayName: user.userMetadata?['full_name'] as String?,
      );
    } catch (e, st) {
      AppLogger.error('Role lookup failed', error: e, stackTrace: st);
      return AuthSessionState.accessDenied(
        message: 'Unable to verify account role. Please retry or sign out.',
        userId: user.id,
        email: user.email,
      );
    }
  }

  @override
  Future<void> signOut() async {
    await _guestRepo.setGuestActive(false);
    if (!_hasClient) return;
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      AppLogger.warning('Sign-out skipped: $e');
    }
  }
}
