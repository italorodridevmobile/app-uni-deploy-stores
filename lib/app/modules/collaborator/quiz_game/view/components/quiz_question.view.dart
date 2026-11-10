import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/quiz_play.controller.dart';
import 'game_button.component.dart';
import 'option_button.component.dart';
import 'owl_speech.component.dart';
import 'quiz_colors.dart';

/// Visual state of an option given the selection and the answer result.
OptionVisualState optionState({
  required int optionId,
  required int? selectedOptionId,
  required QuizAnswerResultModel? result,
}) {
  if (result == null) {
    return optionId == selectedOptionId
        ? OptionVisualState.selected
        : OptionVisualState.idle;
  }
  if (optionId == result.correctOptionId) return OptionVisualState.correct;
  if (optionId == result.selectedOptionId) return OptionVisualState.wrong;
  return OptionVisualState.disabled;
}

/// One question: progress bar, the owl asking, options and the feedback panel.
class QuizQuestionView extends StatelessWidget {
  final QuizPlayController controller;
  final VoidCallback onClose;

  const QuizQuestionView({
    super.key,
    required this.controller,
    required this.onClose,
  });

  static String letter(int index) => String.fromCharCode(65 + index);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final question = controller.currentQuestion;
      if (question == null) return const SizedBox.shrink();
      final result = controller.answerResult.value;
      final selected = controller.selectedOptionId.value;

      return Column(
        children: [
          _topBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OwlSpeechComponent(
                    key: ValueKey(question.id),
                    text: question.statement,
                    animation: 'medical_anim.json',
                    owlSize: 96,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 24),
                  for (var i = 0; i < question.options.length; i++) ...[
                    OptionButtonComponent(
                      letter: letter(i),
                      text: question.options[i].text,
                      state: optionState(
                        optionId: question.options[i].id,
                        selectedOptionId: selected,
                        result: result,
                      ),
                      onTap: result == null
                          ? () => controller.select(question.options[i].id)
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
            child: result == null
                ? _checkBar(selected != null)
                : _feedback(result),
          ),
        ],
      );
    });
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Sair do quiz',
            onPressed: onClose,
            icon: const Icon(
              Icons.close_rounded,
              color: QuizColors.lockedIcon,
              size: 30,
            ),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: controller.progress),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 16,
                  color: QuizColors.primary,
                  backgroundColor: QuizColors.locked,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextAppComponent(
            value:
                '${controller.currentIndex.value + 1}/${controller.totalQuestions}',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: QuizColors.mutedText,
          ),
        ],
      ),
    );
  }

  Widget _checkBar(bool hasSelection) {
    return Container(
      key: const ValueKey('check'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: QuizColors.border, width: 2)),
      ),
      child: GameButtonComponent(
        label: 'Verificar',
        isLoading: controller.isSending.value,
        onPressed: hasSelection ? controller.check : null,
      ),
    );
  }

  Widget _feedback(QuizAnswerResultModel result) {
    final correct = result.correct;
    final color = correct ? QuizColors.correct : QuizColors.wrong;
    final isLast =
        controller.currentIndex.value + 1 >= controller.totalQuestions;
    return Container(
      key: ValueKey('feedback-${result.questionId}'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      color: correct
          ? QuizColors.correctBackground
          : QuizColors.wrongBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color,
                  size: 30,
                ),
                const SizedBox(width: 8),
                TextAppComponent(
                  value: correct ? 'Correto!' : 'Não foi dessa vez',
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ],
            ),
          ),
          if (!correct && result.correctOptionText != null) ...[
            const SizedBox(height: 6),
            TextAppComponent(
              value: 'Resposta correta: ${result.correctOptionText}',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ],
          if (result.explanation != null) ...[
            const SizedBox(height: 6),
            TextAppComponent(
              value: result.explanation!,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: QuizColors.text,
            ),
          ],
          const SizedBox(height: 14),
          GameButtonComponent(
            label: isLast ? 'Ver resultado' : 'Continuar',
            color: correct ? QuizColors.correct : QuizColors.wrong,
            shadowColor: correct
                ? QuizColors.primaryShadow
                : QuizColors.wrongShadow,
            isLoading: controller.phase.value == QuizPhase.finishing,
            onPressed: controller.next,
          ),
        ],
      ),
    );
  }
}
