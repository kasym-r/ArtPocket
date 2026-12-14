import 'dart:math';

import 'package:artpocket/ui/theme/app_dimens.dart';
import 'package:artpocket/ui/theme/app_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Portrait: one tall 3:4 card, and the next one peeks in.
const _cardFraction = 0.85;
const _cardAspectRatio = 3 / 4;

/// Wide screens: a lower 4:3 card and most of the next one.
const _wideCardFraction = 0.55;
const _wideCardAspectRatio = 4 / 3;

/// The feed below always stays visible, however low the screen is.
const _maxHeightFraction = 0.7;

/// Size of the cards in the carousel. The real carousel and its skeleton
/// share it, so nothing jumps when the data arrives.
class CarouselLayout {
  const CarouselLayout._({required this.cardFraction, required this.cardSize});

  /// [availableWidth] is the width of the page without the side bar.
  factory CarouselLayout.of(BuildContext context, double availableWidth) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isWide = AppLayout.isWide(context);
    final fraction = isWide ? _wideCardFraction : _cardFraction;
    final ratio = isWide ? _wideCardAspectRatio : _cardAspectRatio;
    final width = availableWidth * fraction - AppSpacing.pageMargin;
    final height = min(width / ratio, screenHeight * _maxHeightFraction);
    return CarouselLayout._(
      cardFraction: fraction,
      cardSize: Size(width, height),
    );
  }

  /// Part of the page width that one card takes, with its margin.
  final double cardFraction;
  final Size cardSize;
}
