import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';

/// Game palette: Unimed greens for progress, gold for completed sections and
/// the classic green/red feedback, each with a darker "3D" shadow tone.
class QuizColors {
  static const Color primary = AppColor.highlight1;
  static const Color primaryShadow = AppColor.highlight10;
  static const Color gold = Color(0xFFFFC800);
  static const Color goldShadow = Color(0xFFE09B00);
  static const Color locked = Color(0xFFE5E5E5);
  static const Color lockedShadow = Color(0xFFB7B7B7);
  static const Color lockedIcon = Color(0xFFAFAFAF);
  static const Color correct = Color(0xFF58A700);
  static const Color correctBackground = Color(0xFFD7FFB8);
  static const Color wrong = Color(0xFFEA2B2B);
  static const Color wrongShadow = Color(0xFFB71C1C);
  static const Color wrongBackground = Color(0xFFFFDFE0);
  static const Color border = Color(0xFFE5E5E5);
  static const Color text = Color(0xFF3C3C3C);
  static const Color mutedText = Color(0xFF777777);
  static const Color skyTop = Color(0xFFE5F3ED);
}
