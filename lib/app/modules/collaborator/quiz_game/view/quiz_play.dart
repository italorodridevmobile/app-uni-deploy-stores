import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/components/progress_app.component.dart';
import '../controller/quiz_play.controller.dart';
import 'components/game_button.component.dart';
import 'components/owl_speech.component.dart';
import 'components/quiz_colors.dart';
import 'components/quiz_intro.view.dart';
import 'components/quiz_question.view.dart';
import 'components/quiz_result.view.dart';

class QuizPlayPage extends GetView<QuizPlayController> {
  const QuizPlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final phase = controller.phase.value;
      final playing =
          phase == QuizPhase.question || phase == QuizPhase.finishing;
      return PopScope(
        canPop: !playing || controller.blockedMessage.value != null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmExit(context);
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(child: _body(context, phase)),
        ),
      );
    });
  }

  Widget _body(BuildContext context, QuizPhase phase) {
    final blocked = controller.blockedMessage.value;
    if (blocked != null) return _blocked(blocked);
    switch (phase) {
      case QuizPhase.intro:
        return QuizIntroView(controller: controller);
      case QuizPhase.loading:
        return const Center(child: ProgressAppComponent());
      case QuizPhase.question:
      case QuizPhase.finishing:
        return QuizQuestionView(
          controller: controller,
          onClose: () => _confirmExit(context),
        );
      case QuizPhase.result:
        return QuizResultView(controller: controller);
    }
  }

  Widget _blocked(String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          OwlSpeechComponent(
            text: message,
            typewriter: false,
            animation: 'medical_anim.json',
          ),
          const Spacer(),
          GameButtonComponent(
            label: 'Voltar ao caminho',
            onPressed: () => Get.back(result: true),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sair do quiz?'),
        content: const Text(
          'Seu progresso fica salvo. Quando voltar, você continua da próxima pergunta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Continuar jogando',
              style: TextStyle(color: QuizColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sair',
              style: TextStyle(color: QuizColors.wrong),
            ),
          ),
        ],
      ),
    );
    if (leave == true) Get.back(result: false);
  }
}
