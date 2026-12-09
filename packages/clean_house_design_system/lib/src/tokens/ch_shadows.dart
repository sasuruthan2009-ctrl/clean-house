import 'package:flutter/widgets.dart';

/// Shadow and motion tokens extracted from the Stitch Clean House design system.
abstract final class ChShadows {
  static const List<BoxShadow> subtle = [
    BoxShadow(
      color: Color(0x0D000000), // rgba(0,0,0,0.05)
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F000000), // rgba(0,0,0,0.06)
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x14000000), // rgba(0,0,0,0.08)
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x1A000000), // rgba(0,0,0,0.10)
      blurRadius: 30,
      offset: Offset(0, 8),
    ),
  ];
}

abstract final class ChMotion {
  static const Duration stateChange = Duration(milliseconds: 150);
  static const Duration surfaceEnter = Duration(milliseconds: 240);
  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Cubic(0.2, 0.0, 0.0, 1.0);
}
