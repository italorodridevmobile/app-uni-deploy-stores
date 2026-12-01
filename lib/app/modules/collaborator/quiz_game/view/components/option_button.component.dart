import 'package:flutter/material.dart';

import '../../../../utils/components/text_app.component.dart';
import 'quiz_colors.dart';

enum OptionVisualState { idle, selected, correct, wrong, disabled }

class OptionButtonComponent extends StatelessWidget {
  final String letter;
  final String text;
  final OptionVisualState state;
  final VoidCallback? onTap;

  const OptionButtonComponent({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    this.onTap,
  });

  ({Color border, Color background, Color text}) get _colors {
    switch (state) {
      case OptionVisualState.selected:
        return (
          border: const Color(0xFF84D8FF),
          background: const Color(0xFFDDF4FF),
          text: const Color(0xFF1899D6),
        );
      case OptionVisualState.correct:
        return (
          border: QuizColors.correct,
          background: QuizColors.correctBackground,
          text: QuizColors.correct,
        );
      case OptionVisualState.wrong:
        return (
          border: QuizColors.wrong,
          background: QuizColors.wrongBackground,
          text: QuizColors.wrong,
        );
      case OptionVisualState.disabled:
        return (
          border: QuizColors.border,
          background: Colors.white,
          text: QuizColors.lockedIcon,
        );
      case OptionVisualState.idle:
        return (
          border: QuizColors.border,
          background: Colors.white,
          text: QuizColors.text,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Semantics(
      button: true,
      selected: state == OptionVisualState.selected,
      label: 'Alternativa $letter: $text',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border(
              top: BorderSide(color: colors.border, width: 2),
              left: BorderSide(color: colors.border, width: 2),
              right: BorderSide(color: colors.border, width: 2),
              bottom: BorderSide(color: colors.border, width: 5),
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.border, width: 2),
                  ),
                  child: TextAppComponent(
                    value: letter,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: colors.text,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextAppComponent(
                    value: text,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
                if (state == OptionVisualState.correct)
                  const Icon(Icons.check_circle, color: QuizColors.correct),
                if (state == OptionVisualState.wrong)
                  const Icon(Icons.cancel, color: QuizColors.wrong),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
