enum PasswordStrength { empty, weak, medium, strong }

/// Evaluates password strength purely in-memory without logging or persisting
/// plaintext passwords. Kept separate from Supabase's minimum auth policy.
abstract final class PasswordStrengthEvaluator {
  static const int minWeakCutoff = 5;
  static const int minMediumLength = 7;
  static const int minStrongLength = 8;

  static const List<String> _commonPatterns = <String>[
    'password',
    'passw0rd',
    'qwerty',
    '123456',
    '12345',
    '1234',
    'abcd',
    'letmein',
    'welcome',
    'admin',
    'cleanhouse',
    'iloveyou',
    '0000',
    '1111',
  ];

  static PasswordStrength evaluate(String password) {
    if (password.isEmpty) return PasswordStrength.empty;

    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasDigit = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    final categoryCount = [
      hasLower,
      hasUpper,
      hasDigit,
      hasSpecial,
    ].where((present) => present).length;

    final lower = password.toLowerCase();
    final hasCommonPattern = _commonPatterns.any(lower.contains);
    final hasRepeatedRun = RegExp(r'(.)\1{3,}').hasMatch(password);

    // Weak: < 5 (and below medium threshold 7), single-category, or weak patterns.
    if (password.length < minWeakCutoff ||
        password.length < minMediumLength ||
        categoryCount < 2 ||
        hasRepeatedRun ||
        (hasCommonPattern &&
            (password.length < minStrongLength || categoryCount < 3))) {
      return PasswordStrength.weak;
    }

    // Strong: >= 8 chars, all 4 categories, and no obvious common patterns.
    if (password.length >= minStrongLength &&
        categoryCount == 4 &&
        !hasCommonPattern) {
      return PasswordStrength.strong;
    }

    return PasswordStrength.medium;
  }
}
