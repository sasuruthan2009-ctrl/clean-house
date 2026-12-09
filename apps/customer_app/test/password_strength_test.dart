import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:customer_app/features/authentication/presentation/register_page.dart';
import 'package:customer_app/features/authentication/presentation/widgets/password_strength_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('PasswordStrengthEvaluator', () {
    test('Empty password returns empty', () {
      expect(PasswordStrengthEvaluator.evaluate(''), PasswordStrength.empty);
    });

    test('Short password returns weak', () {
      expect(
        PasswordStrengthEvaluator.evaluate('Ab1!'),
        PasswordStrength.weak,
      );
      expect(
        PasswordStrengthEvaluator.evaluate('123456'),
        PasswordStrength.weak,
      );
    });

    test('Password with only lowercase letters returns weak', () {
      expect(
        PasswordStrengthEvaluator.evaluate('abcdefghijklm'),
        PasswordStrength.weak,
      );
    });

    test('Medium requires >= 7 chars with mixed categories', () {
      expect(
        PasswordStrengthEvaluator.evaluate('Clean26'),
        PasswordStrength.medium,
      );
      expect(
        PasswordStrengthEvaluator.evaluate('Morn9425'),
        PasswordStrength.medium,
      );
    });

    test('Strong requires >= 8 chars with all 4 character types', () {
      expect(
        PasswordStrengthEvaluator.evaluate('K9#mP2\$v'),
        PasswordStrength.strong,
      );
      expect(
        PasswordStrengthEvaluator.evaluate('K9#mP2\$vL8qR'),
        PasswordStrength.strong,
      );
    });

    test('Common password patterns are never rated strong', () {
      expect(
        PasswordStrengthEvaluator.evaluate('Password@1234'),
        isNot(PasswordStrength.strong),
      );
      expect(
        PasswordStrengthEvaluator.evaluate('Qwerty@123456'),
        isNot(PasswordStrength.strong),
      );
      expect(
        PasswordStrengthEvaluator.evaluate('password123'),
        PasswordStrength.weak,
      );
      expect(
        PasswordStrengthEvaluator.evaluate('aaaaAAAA1111!'),
        PasswordStrength.weak,
      );
    });
  });

  testWidgets('PasswordStrengthIndicator renders exact colors & hides label when empty',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ChTheme.dark(),
          home: const RegisterPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Empty: label is hidden
    expect(find.text('Weak'), findsNothing);
    expect(find.text('Medium'), findsNothing);
    expect(find.text('Strong'), findsNothing);

    final passwordField = find.byType(TextFormField).at(2);

    // Weak
    await tester.enterText(passwordField, 'abc');
    await tester.pump();
    expect(find.text('Weak'), findsOneWidget);
    final weakText = tester.widget<Text>(find.text('Weak'));
    expect(weakText.style?.color, ChColors.strengthWeak);

    // Medium (>= 7)
    await tester.enterText(passwordField, 'Clean26');
    await tester.pump();
    expect(find.text('Medium'), findsOneWidget);
    final medText = tester.widget<Text>(find.text('Medium'));
    expect(medText.style?.color, ChColors.strengthMedium);

    // Strong (>= 8 with all 4 types)
    await tester.enterText(passwordField, 'K9#mP2\$v');
    await tester.pump();
    expect(find.text('Strong'), findsOneWidget);
    final strongText = tester.widget<Text>(find.text('Strong'));
    expect(strongText.style?.color, ChColors.strengthStrong);

    // Verify 3 segment containers exist inside PasswordStrengthIndicator
    final segments = find.descendant(
      of: find.byType(PasswordStrengthIndicator),
      matching: find.byType(Container),
    );
    expect(segments, findsNWidgets(3));
  });
}
