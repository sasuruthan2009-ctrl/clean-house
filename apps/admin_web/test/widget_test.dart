import 'package:admin_web/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Admin web boots to Dashboard placeholder route', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CleanHouseAdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsAtLeastNWidgets(1));
    expect(find.text('Route: /dashboard'), findsOneWidget);
  });
}
