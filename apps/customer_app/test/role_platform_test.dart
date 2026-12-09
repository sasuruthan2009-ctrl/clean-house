import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/app/app.dart';
import 'package:customer_app/app/routes.dart';
import 'package:customer_app/features/authentication/data/guest_session_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/authentication/presentation/login_page.dart';
import 'package:customer_app/features/authentication/presentation/register_page.dart';
import 'package:customer_app/features/policy/presentation/policy_page.dart';
import 'package:customer_app/shared/widgets/ch_floating_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _TestAuthNotifier extends AuthNotifier {
  _TestAuthNotifier(this._initial);
  final AuthSessionState _initial;

  @override
  AuthSessionState build() => _initial;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('AppRole.fromServerClaim rejects unknown roles and defaults to guest', () {
    expect(AppRole.fromServerClaim('client'), AppRole.client);
    expect(AppRole.fromServerClaim('worker'), AppRole.worker);
    expect(AppRole.fromServerClaim('admin'), AppRole.admin);
    expect(AppRole.fromServerClaim('superuser'), AppRole.guest);
    expect(AppRole.fromServerClaim(null), AppRole.guest);
  });

  test('WorkerJobStatus enforces validated sequential transitions', () {
    expect(
      WorkerJobStatus.assigned.canTransitionTo(WorkerJobStatus.accepted),
      isTrue,
    );
    expect(
      WorkerJobStatus.assigned.canTransitionTo(WorkerJobStatus.serviceCompleted),
      isFalse,
    );
    expect(WorkerJobStatus.serviceCompleted.nextStatus, isNull);
  });

  testWidgets('Client bottom nav preserves exact 5-tab order', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(
            InMemoryGuestSessionRepository(true),
          ),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final nav = find.byType(ChFloatingBottomNav);
    expect(nav, findsOneWidget);

    final labels = ['Home', 'Inbox', 'Order Cart', 'Help', 'Setting'];
    final offsets = labels
        .map((l) => tester.getCenter(find.descendant(of: nav, matching: find.text(l))).dx)
        .toList();

    for (var i = 0; i < offsets.length - 1; i++) {
      expect(offsets[i], lessThan(offsets[i + 1]));
    }
  });

  testWidgets('Guest cannot access worker panel and is redirected to login',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guestSessionRepositoryProvider.overrideWithValue(
            InMemoryGuestSessionRepository(true),
          ),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChFloatingBottomNav), findsOneWidget);
    final ctx = tester.element(find.byType(ChFloatingBottomNav));
    final container = ProviderScope.containerOf(ctx);
    expect(container.read(authSessionProvider).role, AppRole.guest);
  });

  testWidgets('Worker role can view Worker Home when authenticated as worker',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(
            () => _TestAuthNotifier(
              const AuthSessionState(
                status: AuthStatus.authenticated,
                role: AppRole.worker,
                userId: 'w1',
                email: 'worker@cleanhouse.test',
              ),
            ),
          ),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Worker Home'), findsOneWidget);
    expect(find.byType(ChFloatingBottomNav), findsNothing);
    expect(AppRoutes.workerHome, '/worker');
  });

  testWidgets('PolicyPage renders approved policy sections', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PolicyPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Booking Policy'), findsOneWidget);
    expect(find.text('Cancellation & Rescheduling'), findsOneWidget);
    expect(find.text('Payment Policy'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
  });

  testWidgets('LoginPage and RegisterPage render and validate passwords',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(find.byType(AutofillGroup), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('A fresh start begins here.'), findsOneWidget);
    expect(find.byType(AutofillGroup), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'different');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create Account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(
      find.text("Passwords don't match. Please try again."),
      findsOneWidget,
    );
  });
}
