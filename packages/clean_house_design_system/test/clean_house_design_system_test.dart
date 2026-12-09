import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('ChColors light and dark schemes expose Stitch tokens', () {
    expect(ChColors.lightScheme.brightness, Brightness.light);
    expect(ChColors.lightScheme.primary, ChColors.lightPrimary);
    expect(ChColors.darkScheme.brightness, Brightness.dark);
    expect(ChColors.darkScheme.primary, ChColors.darkPrimary);
  });

  testWidgets('ChTheme, ChButton, and ChCard render cleanly', (tester) async {
    final light = ChTheme.light();
    final dark = ChTheme.dark();
    expect(light.colorScheme.brightness, Brightness.light);
    expect(dark.colorScheme.brightness, Brightness.dark);

    await tester.pumpWidget(
      MaterialApp(
        theme: light,
        home: Scaffold(
          body: ChCard(
            child: ChButton(
              label: 'Book Now',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Book Now'), findsOneWidget);
  });
}
