import 'dart:async';
import 'dart:io';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/features/authentication/data/auth_error_mapper.dart';
import 'package:customer_app/features/authentication/data/auth_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/authentication/presentation/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  int signUpCalls = 0;
  bool shouldFailNetwork = true;

  @override
  Stream<AuthChangeEvent> authEvents() => const Stream.empty();

  @override
  Future<AuthSessionState> activateGuestSession() async =>
      const AuthSessionState.guest();

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<AuthSessionState> restoreSession() async =>
      const AuthSessionState.unauthenticated();

  @override
  Future<AuthSessionState> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      const AuthSessionState.unauthenticated();

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  }) async {
    signUpCalls++;
    if (shouldFailNetwork) {
      throw AuthErrorMapper.map(
        const SocketException(
          "Failed host lookup: 'bsxefgbefznuvzywvgrw.supabase.co'",
        ),
      );
    }
    return AuthSessionState(
      status: AuthStatus.authenticated,
      role: AppRole.client,
      userId: 'user-1',
      email: email,
      displayName: fullName,
    );
  }
}

void main() {
  group('AuthErrorMapper', () {
    test('maps SocketException and DNS lookup errors without leaking hostnames',
        () {
      const rawError = SocketException(
        "Failed host lookup: 'bsxefgbefznuvzywgrw.supabase.co'",
      );
      final failure = AuthErrorMapper.map(rawError);
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, AuthErrorMapper.networkMessage);
      expect(failure.message, isNot(contains('SocketException')));
      expect(failure.message, isNot(contains('Failed host lookup')));
      expect(failure.message, isNot(contains('supabase.co')));
    });

    test('maps AuthRetryableFetchException and TimeoutException to network', () {
      final retryable = AuthErrorMapper.map(
        AuthRetryableFetchException(
          message:
              "ClientException with SocketException: Failed host lookup: 'example.supabase.co'",
        ),
      );
      expect(retryable, isA<NetworkFailure>());
      expect(retryable.message, AuthErrorMapper.networkMessage);

      final timeout = AuthErrorMapper.map(TimeoutException('timed out'));
      expect(timeout, isA<NetworkFailure>());
      expect(timeout.message, AuthErrorMapper.networkMessage);
    });

    test('maps Supabase AuthException cases to safe user-facing copy', () {
      expect(
        AuthErrorMapper.map(
          const AuthException('User already registered', code: 'user_already_exists'),
        ).message,
        AuthErrorMapper.existingAccountMessage,
      );
      expect(
        AuthErrorMapper.map(
          const AuthException('Invalid login credentials', code: 'invalid_credentials'),
        ).message,
        AuthErrorMapper.invalidCredentialsMessage,
      );
      expect(
        AuthErrorMapper.map(
          const AuthException('Email not confirmed', code: 'email_not_confirmed'),
        ).message,
        AuthErrorMapper.emailConfirmationMessage,
      );
      expect(
        AuthErrorMapper.map(
          const AuthException('Rate limit exceeded', statusCode: '429'),
        ).message,
        AuthErrorMapper.rateLimitMessage,
      );
      expect(
        AuthErrorMapper.map(
          const AuthException('Password should be at least 6 characters', code: 'weak_password'),
        ).message,
        AuthErrorMapper.weakPasswordMessage,
      );
      expect(
        AuthErrorMapper.map(
          const AuthException('Unable to validate email address: invalid format'),
        ).message,
        AuthErrorMapper.invalidEmailMessage,
      );
    });
  });

  testWidgets(
      'RegisterPage shows Connection problem banner, preserves password, and supports manual Retry',
      (tester) async {
    final repo = _FakeAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'alex@example.com');
    await tester.enterText(fields.at(2), 'StrongPass!123');
    await tester.enterText(fields.at(3), 'StrongPass!123');

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create Account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pumpAndSettle();

    // Failed connectivity: shows friendly Connection problem + Retry, no raw error.
    expect(find.text('Connection problem'), findsOneWidget);
    expect(find.text(AuthErrorMapper.networkMessage), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('SocketException'), findsNothing);
    expect(find.textContaining('supabase.co'), findsNothing);
    expect(repo.signUpCalls, 1);

    // Password fields are preserved after failure.
    final passwordField = tester.widget<TextFormField>(fields.at(2));
    final confirmField = tester.widget<TextFormField>(fields.at(3));
    expect(passwordField.controller?.text, 'StrongPass!123');
    expect(confirmField.controller?.text, 'StrongPass!123');

    // Manual Retry succeeds when connectivity is restored without duplicate calls.
    repo.shouldFailNetwork = false;
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repo.signUpCalls, 2);
    expect(find.text('Connection problem'), findsNothing);
  });
}
