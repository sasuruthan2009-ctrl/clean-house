import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminSessionState {
  const AdminSessionState({
    required this.isAuthorized,
    this.userId,
    this.email,
  });

  const AdminSessionState.unauthenticated()
      : isAuthorized = false,
        userId = null,
        email = null;

  final bool isAuthorized;
  final String? userId;
  final String? email;
}

abstract interface class AdminAuthRepository {
  Future<AdminSessionState> restoreSession();
  Future<AdminSessionState> signIn({
    required String email,
    required String password,
  });
  Future<void> signOut();
}

class SupabaseAdminAuthRepository implements AdminAuthRepository {
  SupabaseAdminAuthRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<AdminSessionState> restoreSession() async {
    if (!_config.isConfigured) return const AdminSessionState.unauthenticated();
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return const AdminSessionState.unauthenticated();
      final isAdmin = await _verifyAdminRole(user.id);
      if (!isAdmin) return const AdminSessionState.unauthenticated();
      return AdminSessionState(
        isAuthorized: true,
        userId: user.id,
        email: user.email,
      );
    } catch (_) {
      return const AdminSessionState.unauthenticated();
    }
  }

  @override
  Future<AdminSessionState> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const ValidationFailure('Email and password are required.');
    }
    if (!_config.isConfigured) {
      throw const ConfigurationFailure(
        'Admin authentication requires SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = res.user;
      if (user == null) {
        throw const UnauthorizedFailure('Invalid credentials.');
      }
      final isAdmin = await _verifyAdminRole(user.id);
      if (!isAdmin) {
        await Supabase.instance.client.auth.signOut();
        throw const UnauthorizedFailure(
          'This account does not have administrator permissions.',
        );
      }
      return AdminSessionState(
        isAuthorized: true,
        userId: user.id,
        email: user.email,
      );
    } on AppFailure {
      rethrow;
    } on AuthException catch (e) {
      throw UnauthorizedFailure(e.message);
    } catch (e, st) {
      AppLogger.error('Admin sign-in failed', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to sign in right now.');
    }
  }

  Future<bool> _verifyAdminRole(String userId) async {
    final row = await Supabase.instance.client
        .from('user_roles')
        .select('role')
        .eq('user_id', userId)
        .maybeSingle();
    return AppRole.fromServerClaim(row?['role'] as String?) == AppRole.admin;
  }

  @override
  Future<void> signOut() async {
    if (!_config.isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }
}
