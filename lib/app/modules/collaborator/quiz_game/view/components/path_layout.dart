import 'package:flutter/widgets.dart';

class PathLayout {
  static const double cardWidth = 250;
  static const double cardHeight = cardWidth * 200 / 490;

  static const double starFraction = 0.2;

  static const double actionHeight = 30;

  static const double rowHeight = 150;
  static const double topPadding = 60;

  static const double starOffset = 25;

  static const double _margin = 8;

  static bool starOnLeft(int index) => index.isEven;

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

  static double top(int index) => topPadding + index * rowHeight;

  static Offset center(int index, double width) {
    final fraction = starOnLeft(index) ? starFraction : 1 - starFraction;
    return Offset(
      cardLeft(index, width) + cardWidth * fraction,
      top(index) + actionHeight + cardHeight / 2,
    );
  }

  static double height(int count) => topPadding + count * rowHeight;
}
