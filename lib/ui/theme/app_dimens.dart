/// Spacing scale from design/DESIGN.md, in logical pixels.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pageMargin = 20;
  static const double section = 28;
}

/// Corner radii from design/DESIGN.md.
abstract final class AppRadius {
  static const double sm = 8;
  static const double base = 12;
  static const double md = 16;

  /// Masonry artwork cards.
  static const double lg = 20;

  /// The featured artwork of the day card.
  static const double xl = 24;

  /// Fully round ends: pills, chips, the search field.
  static const double full = 9999;
}

/// Fixed sizes of interactive elements.
abstract final class AppSizes {
  /// Smallest tap target allowed by the accessibility guidelines.
  static const double minTapTarget = 48;
  static const double navIcon = 20;

  /// Space the floating pill bar leaves above the bottom edge.
  static const double navBarBottomMargin = 20;

  /// Empty space at the end of scrolling pages, so the floating pill bar
  /// never covers the last items.
  static const double scrollBottomPadding = 128;

  /// Square thumbnail in an artwork row.
  static const double rowThumbnail = 72;

  /// Round icon badge above an error or empty message.
  static const double stateBadge = 48;
  static const double stateIcon = 22;

  /// Small icon inside a status pill.
  static const double pillIcon = 14;

  /// Error and empty messages stay narrow, like in the design.
  static const double messageMaxWidth = 320;
}

/// The translucent "glass" chrome that floats over artworks.
abstract final class AppGlass {
  /// Opacity of the surface colour behind the blur.
  static const double opacity = 0.6;

  /// Blur strength, like `backdrop-blur-xl` in the design.
  static const double blurSigma = 24;
  static const double borderWidth = 1;
}
