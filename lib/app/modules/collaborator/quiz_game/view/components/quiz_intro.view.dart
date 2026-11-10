import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/components/text_app.component.dart';
import '../../controller/quiz_play.controller.dart';
import 'game_button.component.dart';
import 'owl_speech.component.dart';
import 'quiz_colors.dart';

/// The owl presents the section before the first question.
class QuizIntroView extends StatelessWidget {
  final QuizPlayController controller;

  const QuizIntroView({super.key, required this.controller});

  String get _speech {
    final section = controller.section;
    if (controller.isResume) {
      return 'Que bom te ver de novo! Você parou na pergunta '
          '${section.answeredCount + 1} de ${section.totalQuestions}. Vamos continuar?';
    }
    return section.description ??
        'Vamos começar "${section.title}"? Responda com atenção: são ${section.totalQuestions} perguntas.';
  }

  @override
  Widget build(BuildContext context) {
    final section = controller.section;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Voltar',
              onPressed: () => Get.back(result: false),
              icon: const Icon(
                Icons.close_rounded,
                color: QuizColors.lockedIcon,
                size: 30,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  TextAppComponent(
                    value: section.title,
                    textAlign: TextAlign.center,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: QuizColors.text,
                  ),
                  const SizedBox(height: 24),
                  OwlSpeechComponent(
                    text: _speech,
                    owlSize: 120,
                    animation: 'medical_anim.json',
                  ),
                  const SizedBox(height: 28),
                  _rules(),
                ],
              ),
            ),
          ),
          Obx(
            () => GameButtonComponent(
              label: controller.isResume
                  ? 'Continuar de onde parei'
                  : 'Começar',
              isLoading: controller.phase.value == QuizPhase.loading,
              onPressed: controller.start,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rules() {
    final section = controller.section;
    final items = <(IconData, String)>[
      (
        Icons.arrow_forward_ios,
        '${section.totalQuestions} perguntas de múltipla escolha',
      ),
      if (section.pointsPerCorrect > 0)
        (
          Icons.arrow_forward_ios,
          '${section.pointsPerCorrect} ponto(s) por resposta certa',
        ),
      if (section.perfectBonus > 0)
        (
          Icons.arrow_forward_ios,
          '${section.perfectBonus} pontos de bônus acertando 100%',
        ),
      if (section.cooldownDays > 0)
        (
          Icons.arrow_forward_ios,
          'Depois de concluir, jogue de novo em ${section.cooldownDays} dias',
        ),
      (
        Icons.arrow_forward_ios,
        'Seu progresso fica salvo se você sair no meio',
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QuizColors.border, width: 2),
      ),
      child: Column(
        children: [
          for (final (icon, text) in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(icon, color: QuizColors.primary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextAppComponent(
                      value: text,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: QuizColors.text,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
