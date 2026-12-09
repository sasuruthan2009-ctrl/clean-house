import 'dart:async';
import 'dart:io';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maps Supabase Auth, HTTP, and DNS/socket exceptions into safe,
/// user-facing [AppFailure] instances without exposing internal details.
class AuthErrorMapper {
  const AuthErrorMapper._();

  static const String networkMessage =
      'Unable to connect. Please check your internet connection and try again.';
  static const String invalidEmailMessage =
      'Please enter a valid email address.';
  static const String weakPasswordMessage =
      "Your password doesn't meet the security requirements.";
  static const String passwordMismatchMessage =
      "Passwords don't match. Please try again.";
  static const String existingAccountMessage =
      'An account with this email already exists. Try signing in.';
  static const String invalidCredentialsMessage =
      'The email or password is incorrect.';
  static const String emailConfirmationMessage =
      'Check your inbox for a verification link.';
  static const String rateLimitMessage =
      'Too many attempts. Please wait a moment and try again.';
  static const String unexpectedServerMessage =
      'Something went wrong. Please try again later.';

  static AppFailure map(Object error, {StackTrace? stackTrace}) {
    if (error is AppFailure) return error;

    _logDebugOnly(error, stackTrace);

    if (_isNetworkError(error)) {
      return const NetworkFailure(networkMessage);
    }

    if (error is AuthException) {
      return _mapAuthException(error);
    }

    return const UnknownFailure(unexpectedServerMessage);
  }

  static bool _isNetworkError(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is HttpException ||
        error is AuthRetryableFetchException) {
      return true;
    }

    final raw = error.toString().toLowerCase();
    return raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('clientexception') ||
        raw.contains('connection refused') ||
        raw.contains('connection reset') ||
        raw.contains('network is unreachable') ||
        raw.contains('timed out');
  }

  static AppFailure _mapAuthException(AuthException error) {
    final code = (error.code ?? '').toLowerCase();
    final status = (error.statusCode ?? '').trim();
    final msg = error.message.toLowerCase();

    if (_isNetworkError(error) ||
        msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('clientexception') ||
        msg.contains('network')) {
      return const NetworkFailure(networkMessage);
    }

    if (status == '429' ||
        code == 'over_request_rate_limit' ||
        code == 'over_email_send_rate_limit' ||
        msg.contains('rate limit') ||
        msg.contains('too many requests')) {
      return const ValidationFailure(rateLimitMessage);
    }

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('already registered') ||
        msg.contains('already exists') ||
        msg.contains('user already')) {
      return const ValidationFailure(existingAccountMessage);
    }

    if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
      return const UnauthorizedFailure(emailConfirmationMessage);
    }

    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials') ||
        msg.contains('invalid credentials')) {
      return const UnauthorizedFailure(invalidCredentialsMessage);
    }

    if (code == 'weak_password' ||
        (msg.contains('password') &&
            (msg.contains('weak') ||
                msg.contains('short') ||
                msg.contains('least') ||
                msg.contains('requirement') ||
                msg.contains('character')))) {
      return const ValidationFailure(weakPasswordMessage);
    }

    if (code == 'email_address_invalid' ||
        msg.contains('invalid email') ||
        msg.contains('unable to validate email') ||
        msg.contains('valid email')) {
      return const ValidationFailure(invalidEmailMessage);
    }

    return const UnknownFailure(unexpectedServerMessage);
  }

  static void _logDebugOnly(Object error, StackTrace? stackTrace) {
    if (!kDebugMode) return;
    AppLogger.error(
      'Auth request failed (${error.runtimeType})',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
