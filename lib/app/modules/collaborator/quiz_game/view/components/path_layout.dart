import 'package:flutter/widgets.dart';

/// Geometry of the learning path (pure, unit tested).
///
/// Each section is a card (rounded box + animated star). Cards alternate
/// sides: even sections have the star on the left, odd ones on the right,
/// so the stars zigzag around the middle and the path line joins them.
class PathLayout {
  /// Card size, in the proportion of the Rive artboard (490x200).
  static const double cardWidth = 250;
  static const double cardHeight = cardWidth * 200 / 490;

  /// Horizontal position of the star inside the card (0..1 of its width).
  static const double starFraction = 0.2;

  /// Space above the card for the call to action bubble.
  static const double actionHeight = 30;

  static const double rowHeight = 150;
  static const double topPadding = 60;

  /// How far each star sits from the middle of the path.
  static const double starOffset = 25;

  static const double _margin = 8;

  static bool starOnLeft(int index) => index.isEven;

  /// Left edge of the card of the section at [index].
  static double cardLeft(int index, double width) {
    final star = width / 2 + (starOnLeft(index) ? -starOffset : starOffset);
    final left = starOnLeft(index)
        ? star - cardWidth * starFraction
        : star - cardWidth * (1 - starFraction);
    final max = width - _margin - cardWidth;
    return max < _margin
        ? (width - cardWidth) / 2
        : left.clamp(_margin, max).toDouble();
  }

  /// Top edge of the widget of the section at [index] (bubble included).
  static double top(int index) => topPadding + index * rowHeight;

  /// Center of the star of the section at [index]: where the path line passes.
  static Offset center(int index, double width) {
    final fraction = starOnLeft(index) ? starFraction : 1 - starFraction;
    return Offset(
      cardLeft(index, width) + cardWidth * fraction,
      top(index) + actionHeight + cardHeight / 2,
    );
  }

  static double height(int count) => topPadding + count * rowHeight;
}
