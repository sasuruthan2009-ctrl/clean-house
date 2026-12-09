import 'package:flutter/widgets.dart';

/// Border radius tokens extracted from the Stitch Clean House design system.
abstract final class ChRadius {
  static const double sm = 8;
  static const double base = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
  static const double full = 9999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius baseAll = BorderRadius.all(Radius.circular(base));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}
