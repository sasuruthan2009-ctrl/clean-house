import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_models.dart';
import 'auth_error_mapper.dart';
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
  Future<void> signInWithGoogle();
  Future<void> requestPasswordReset(String email);
  Future<AuthSessionState> activateGuestSession();
  Future<void> signOut();
  Stream<AuthChangeEvent> authEvents();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._config, this._guestRepo);

  final SupabaseConfig _config;
  final GuestSessionRepository _guestRepo;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool get _hasClient => _config.isConfigured;

  bool _isValidEmail(String email) => _emailPattern.hasMatch(email);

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
    if (!_isValidEmail(trimmedEmail)) {
      throw const ValidationFailure(AuthErrorMapper.invalidEmailMessage);
    }
    if (password.isEmpty) {
      throw const UnauthorizedFailure(
        AuthErrorMapper.invalidCredentialsMessage,
      );
    }
    if (!_hasClient) {
      throw const NetworkFailure(AuthErrorMapper.networkMessage);
    }

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = res.user;
      if (user == null || res.session == null) {
        throw const UnauthorizedFailure(
          AuthErrorMapper.invalidCredentialsMessage,
        );
      }
      await _guestRepo.setGuestActive(false);
      return await _resolveAuthenticatedState(user);
    } on AppFailure {
      rethrow;
    } catch (e, st) {
      throw AuthErrorMapper.map(e, stackTrace: st);
    }
  }

  @override
  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final trimmedEmail = email.trim();
    if (!_isValidEmail(trimmedEmail)) {
      throw const ValidationFailure(AuthErrorMapper.invalidEmailMessage);
    }
    if (password.length < 6) {
      throw const ValidationFailure(AuthErrorMapper.weakPasswordMessage);
    }
    if (!_hasClient) {
      throw const NetworkFailure(AuthErrorMapper.networkMessage);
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
        throw const UnknownFailure(AuthErrorMapper.unexpectedServerMessage);
      }
      if (res.session == null) {
        // Email confirmation required; remain unauthenticated until confirmed.
        return const AuthSessionState.unauthenticated(
          errorMessage: AuthErrorMapper.emailConfirmationMessage,
        );
      }
      await _guestRepo.setGuestActive(false);
      return await _resolveAuthenticatedState(user);
    } on AppFailure {
      rethrow;
    } catch (e, st) {
      throw AuthErrorMapper.map(e, stackTrace: st);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    if (!_hasClient) {
      throw const NetworkFailure(
        'Unable to connect. Please check your internet connection and try again.',
      );
    }
    try {
      final launched = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : 'io.supabase.cleanhouse://login-callback/',
      );
      if (!launched) {
        throw const UnknownFailure(
          'Something went wrong. Please try again later.',
        );
      }
    } catch (e) {
      if (e is AppFailure) rethrow;
      AppLogger.warning('Google sign-in failed: $e');
      throw AuthErrorMapper.map(e);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final trimmed = email.trim();
    if (!_isValidEmail(trimmed)) {
      throw const ValidationFailure(AuthErrorMapper.invalidEmailMessage);
    }
    if (!_hasClient) {
      throw const NetworkFailure(AuthErrorMapper.networkMessage);
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(trimmed);
    } on AppFailure {
      rethrow;
    } catch (e, st) {
      throw AuthErrorMapper.map(e, stackTrace: st);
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
