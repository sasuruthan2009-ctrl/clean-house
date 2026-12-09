import 'package:customer_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Customer app boots to Stitch Home screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home Care, Made\nEffortless.'), findsOneWidget);
    expect(find.text('Service Categories'), findsOneWidget);
    expect(find.text('Popular Cleaning Services'), findsOneWidget);
  });
}
