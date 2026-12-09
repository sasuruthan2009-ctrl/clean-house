import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_models.dart';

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
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._config);

  final SupabaseConfig _config;

  bool get _hasClient => _config.isConfigured;

  @override
  Future<AuthSessionState> restoreSession() async {
    if (!_hasClient) return const AuthSessionState.guest();
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return const AuthSessionState.guest();
      final role = await _fetchServerRole(user.id);
      return AuthSessionState(
        isAuthenticated: true,
        role: role,
        userId: user.id,
        email: user.email,
        displayName: user.userMetadata?['full_name'] as String?,
      );
    } catch (e) {
      AppLogger.warning('Unable to restore auth session: $e');
      return const AuthSessionState.guest();
    }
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
      if (user == null) {
        throw const UnauthorizedFailure('Invalid login credentials.');
      }
      // Role is always resolved from server-side user_roles, never UI tabs.
      final role = await _fetchServerRole(user.id);
      return AuthSessionState(
        isAuthenticated: true,
        role: role,
        userId: user.id,
        email: user.email,
        displayName: user.userMetadata?['full_name'] as String?,
      );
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
      // Self-registration is strictly client role; worker/admin require admin provisioning.
      return AuthSessionState(
        isAuthenticated: res.session != null,
        role: res.session != null ? AppRole.client : AppRole.guest,
        userId: user.id,
        email: user.email,
        displayName: fullName?.trim(),
      );
    } on AuthException catch (e) {
      throw ValidationFailure(e.message);
    } catch (e, st) {
      AppLogger.error('Client registration failed', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to register right now.');
    }
  }

  Future<AppRole> _fetchServerRole(String userId) async {
    final row = await Supabase.instance.client
        .from('user_roles')
        .select('role')
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) return AppRole.client;
    return AppRole.fromServerClaim(row['role'] as String?);
  }

  @override
  Future<void> signOut() async {
    if (!_hasClient) return;
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      AppLogger.warning('Sign-out skipped: $e');
    }
  }
}
