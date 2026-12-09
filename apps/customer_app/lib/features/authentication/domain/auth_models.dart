import 'package:clean_house_core/clean_house_core.dart';

class AuthSessionState {
  const AuthSessionState({
    required this.isAuthenticated,
    required this.role,
    this.userId,
    this.email,
    this.displayName,
  });

  const AuthSessionState.guest()
      : isAuthenticated = false,
        role = AppRole.guest,
        userId = null,
        email = null,
        displayName = null;

  final bool isAuthenticated;
  final AppRole role;
  final String? userId;
  final String? email;
  final String? displayName;

  bool get isGuest => !isAuthenticated || role == AppRole.guest;
}
