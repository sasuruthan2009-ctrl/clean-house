import 'package:clean_house_core/clean_house_core.dart';

enum AuthStatus {
  loading,
  unauthenticated,
  guest,
  authenticated,
  accessDenied,
}

class AuthSessionState {
  const AuthSessionState({
    required this.status,
    required this.role,
    this.userId,
    this.email,
    this.displayName,
    this.errorMessage,
  });

  const AuthSessionState.loading()
      : status = AuthStatus.loading,
        role = AppRole.guest,
        userId = null,
        email = null,
        displayName = null,
        errorMessage = null;

  const AuthSessionState.unauthenticated({this.errorMessage})
      : status = AuthStatus.unauthenticated,
        role = AppRole.guest,
        userId = null,
        email = null,
        displayName = null;

  const AuthSessionState.guest()
      : status = AuthStatus.guest,
        role = AppRole.guest,
        userId = null,
        email = null,
        displayName = null,
        errorMessage = null;

  const AuthSessionState.accessDenied({
    required String message,
    this.userId,
    this.email,
  })  : status = AuthStatus.accessDenied,
        role = AppRole.guest,
        displayName = null,
        errorMessage = message;

  final AuthStatus status;
  final AppRole role;
  final String? userId;
  final String? email;
  final String? displayName;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => status == AuthStatus.guest;
}
