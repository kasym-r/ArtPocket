import 'package:material_ui/material_ui.dart';

/// Calm motion from design/DESIGN.md: quick, no bounce, nothing loops.
abstract final class AppMotion {
  /// A control changes its state, e.g. a tab becomes selected.
  static const stateChange = Duration(milliseconds: 140);
  static const stateChangeCurve = Curves.easeOut;

  /// A page or sheet appears.
  static const surfaceEnter = Duration(milliseconds: 240);
  static const surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// A page or sheet goes away.
  static const surfaceExit = Duration(milliseconds: 160);
  static const surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
