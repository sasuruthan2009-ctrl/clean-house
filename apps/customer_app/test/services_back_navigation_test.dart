import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/app/routes.dart';
import 'package:customer_app/features/authentication/domain/auth_models.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/services/presentation/services_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FixedAuthNotifier extends AuthNotifier {
  _FixedAuthNotifier(this._state);
  final AuthSessionState _state;

  @override
  AuthSessionState build() => _state;
}

void main() {
  testWidgets('ServicesPage circular back button pops back to Home',
      (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.push(AppRoutes.services),
                child: const Text('Open Services'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.services,
          builder: (_, _) => const ServicesPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(
            () => _FixedAuthNotifier(
              const AuthSessionState(
                status: AuthStatus.authenticated,
                role: AppRole.client,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Services'));
    await tester.pumpAndSettle();

    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('Services'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Open Services'), findsOneWidget);
  });

  testWidgets(
      'ServicesPage circular back button falls back to Home when no previous route',
      (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.services,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Scaffold(body: Text('Home Fallback')),
        ),
        GoRoute(
          path: AppRoutes.services,
          builder: (_, _) => const ServicesPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(
            () => _FixedAuthNotifier(
              const AuthSessionState(
                status: AuthStatus.authenticated,
                role: AppRole.client,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Home Fallback'), findsOneWidget);
  });
}
