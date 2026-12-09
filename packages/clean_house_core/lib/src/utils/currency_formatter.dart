/// Formatting helpers shared across Clean House apps.
abstract final class CurrencyFormatter {
  /// Formats integer paise (e.g. `149900`) into an INR display string (`₹1,499`).
  static String formatInrFromPaise(int paise) {
    final isNegative = paise < 0;
    final wholeRupees = (paise.abs() / 100).round();
    final formatted = _formatIndianGrouping(wholeRupees.toString());
    return isNegative ? '-₹$formatted' : '₹$formatted';
  }

  static String _formatIndianGrouping(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < remaining.length; i++) {
      final posFromRight = remaining.length - i;
      buffer.write(remaining[i]);
      if (posFromRight > 1 && posFromRight.isOdd) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()},$lastThree';
  }
}
