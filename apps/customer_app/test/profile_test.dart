import 'package:customer_app/features/profile/data/profile_repository.dart';
import 'package:customer_app/features/profile/domain/profile_models.dart';
import 'package:customer_app/features/profile/domain/profile_provider.dart';
import 'package:customer_app/features/profile/presentation/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this._session, this._bookings);

  CustomerSessionState _session;
  final List<AuthorizedBookingSummary> _bookings;
  bool endSessionCalled = false;

  @override
  CustomerSessionState getCurrentSession() => _session;

  @override
  Future<List<AuthorizedBookingSummary>> fetchAuthorizedBookings() async {
    if (!_session.isAuthenticated) return const [];
    return _bookings;
  }

  @override
  Future<void> endSession() async {
    endSessionCalled = true;
    _session = const CustomerSessionState.guest();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Guest profile renders without crashing on missing info',
      (tester) async {
    final repo = _FakeProfileRepository(
      const CustomerSessionState.guest(),
      const [
        AuthorizedBookingSummary(
          bookingId: '1',
          bookingCode: 'CH-9999',
          serviceTitle: 'Should Not Leak',
          scheduledLabel: 'Today',
          statusLabel: 'confirmed',
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guest Access'), findsOneWidget);
    expect(find.text('G'), findsOneWidget);
    expect(
      find.text('No persistent booking history in guest mode'),
      findsOneWidget,
    );
    // Unauthorized bookings must never be exposed in guest mode.
    expect(find.text('Should Not Leak'), findsNothing);
  });

  testWidgets('Authenticated session shows authorized bookings and signs out',
      (tester) async {
    final repo = _FakeProfileRepository(
      const CustomerSessionState(
        isAuthenticated: true,
        displayName: 'Asha Rao',
        sessionDetail: 'asha@example.com',
      ),
      const [
        AuthorizedBookingSummary(
          bookingId: 'b1',
          bookingCode: 'CH-1001',
          serviceTitle: 'Full Home Deep Cleaning',
          scheduledLabel: 'Dec 9',
          statusLabel: 'confirmed',
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Full Home Deep Cleaning'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(repo.endSessionCalled, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Guest Access'), findsOneWidget);
  });
}
