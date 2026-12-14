import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// From this width (a phone in landscape, a tablet) screens use the wide
/// layout.
const _wideBreakpoint = 600.0;

/// A grid adds a column for every such part of the screen width.
const _artworkColumnWidth = 200.0;
const _minArtworkColumns = 2;
const _collectionColumnWidth = 300.0;

/// Decides how a screen uses its width. The widgets that ask are rebuilt
/// when the phone rotates, because `MediaQuery` changes.
abstract final class AppLayout {
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _wideBreakpoint;

  /// Two columns on a phone in portrait, more on wider screens.
  static int artworkColumns(BuildContext context) => max(
    _minArtworkColumns,
    MediaQuery.sizeOf(context).width ~/ _artworkColumnWidth,
  );

  /// One column on a phone in portrait, more on wider screens.
  static int collectionColumns(BuildContext context) =>
      max(1, MediaQuery.sizeOf(context).width ~/ _collectionColumnWidth);
}
