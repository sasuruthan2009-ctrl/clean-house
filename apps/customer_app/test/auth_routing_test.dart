import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/app/app.dart';
import 'package:customer_app/features/authentication/data/auth_repository.dart';
import 'package:customer_app/features/authentication/data/guest_session_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._guestRepo);

  final GuestSessionRepository _guestRepo;
  final _events = StreamController<AuthChangeEvent>.broadcast();

  AuthSessionState nextSessionOnRestore =
      const AuthSessionState.unauthenticated();
  AuthSessionState? nextSignInResult;

  @override
  Stream<AuthChangeEvent> authEvents() => _events.stream;

  void emitEvent(AuthChangeEvent event) => _events.add(event);

  @override
  Future<AuthSessionState> restoreSession() async {
    if (nextSessionOnRestore.status == AuthStatus.authenticated ||
        nextSessionOnRestore.status == AuthStatus.accessDenied) {
      return nextSessionOnRestore;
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
    if (nextSignInResult != null) {
      await _guestRepo.setGuestActive(false);
      return nextSignInResult!;
    }
    throw const UnauthorizedFailure('Invalid credentials');
  }

  @override
  Future<AuthSessionState> signUpClient({
    required String email,
    required String password,
    String? fullName,
  }) async {
    await _guestRepo.setGuestActive(false);
    return const AuthSessionState(
      status: AuthStatus.authenticated,
      role: AppRole.client,
      userId: 'u-client',
      email: 'client@example.com',
    );
  }

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<AuthSessionState> activateGuestSession() async {
    await _guestRepo.setGuestActive(true);
    return const AuthSessionState.guest();
  }

  @override
  Future<void> signOut() async {
    await _guestRepo.setGuestActive(false);
    nextSessionOnRestore = const AuthSessionState.unauthenticated();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('1 & 2. Fresh install without session shows Sign In',
      (tester) async {
    final guestRepo = InMemoryGuestSessionRepository(false);
    final authRepo = _FakeAuthRepository(guestRepo);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Home Care, Made\nEffortless.'), findsNothing);
  });

  testWidgets('3 & 7 & 10. Explicit Continue as Guest -> Home, relaunch & sign out',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final guestRepo = SharedPreferencesGuestSessionRepository(prefs);
    final authRepo = _FakeAuthRepository(guestRepo);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Home Care, Made\nEffortless.'), findsOneWidget);
    expect(guestRepo.isGuestActive(), isTrue);

    // 10. Relaunch preserves explicit guest session
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(
            SharedPreferencesGuestSessionRepository(prefs),
          ),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home Care, Made\nEffortless.'), findsOneWidget);

    // 7. Sign out / End Guest Session clears guest flag and returns to Sign In
    final container = ProviderScope.containerOf(
      tester.element(find.text('Home Care, Made\nEffortless.')),
    );
    await container.read(authSessionProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(guestRepo.isGuestActive(), isFalse);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('4. Registered client signs in -> Client Home', (tester) async {
    final guestRepo = InMemoryGuestSessionRepository(false);
    final authRepo = _FakeAuthRepository(guestRepo)
      ..nextSignInResult = const AuthSessionState(
        status: AuthStatus.authenticated,
        role: AppRole.client,
        userId: 'u1',
        email: 'client@cleanhouse.test',
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'client@cleanhouse.test');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Home Care, Made\nEffortless.'), findsOneWidget);
  });

  testWidgets('5. Worker signs in -> Worker dashboard', (tester) async {
    final guestRepo = InMemoryGuestSessionRepository(false);
    final authRepo = _FakeAuthRepository(guestRepo)
      ..nextSignInResult = const AuthSessionState(
        status: AuthStatus.authenticated,
        role: AppRole.worker,
        userId: 'w1',
        email: 'worker@cleanhouse.test',
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'worker@cleanhouse.test');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Worker Home'), findsOneWidget);
    expect(find.text('Home Care, Made\nEffortless.'), findsNothing);
  });

  testWidgets('6 & 9. Invalid/missing role or Admin on mobile -> Access Denied, not Home',
      (tester) async {
    final guestRepo = InMemoryGuestSessionRepository(false);
    final authRepo = _FakeAuthRepository(guestRepo)
      ..nextSignInResult = const AuthSessionState.accessDenied(
        message: 'Your account role is missing or invalid.',
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'norole@cleanhouse.test');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Access Denied'), findsOneWidget);
    expect(find.text('Home Care, Made\nEffortless.'), findsNothing);

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('8. Expired session -> redirects back to Sign In',
      (tester) async {
    final guestRepo = InMemoryGuestSessionRepository(false);
    final authRepo = _FakeAuthRepository(guestRepo)
      ..nextSessionOnRestore = const AuthSessionState(
        status: AuthStatus.authenticated,
        role: AppRole.client,
        userId: 'u1',
        email: 'client@cleanhouse.test',
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(guestRepo),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home Care, Made\nEffortless.'), findsOneWidget);

    authRepo.emitEvent(AuthChangeEvent.signedOut);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
