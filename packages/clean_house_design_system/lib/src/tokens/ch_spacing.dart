import 'package:flutter/widgets.dart';

/// Spacing tokens extracted from the Stitch Clean House design system.
abstract final class ChSpacing {
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 20;
  static const double section = 24;
  static const double pageMargin = 20;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: pageMargin,
    vertical: gutterLg,
  );
}
