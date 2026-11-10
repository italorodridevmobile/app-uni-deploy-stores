import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

import '../../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/quiz_play.controller.dart';
import 'game_button.component.dart';
import 'owl_speech.component.dart';
import 'quiz_colors.dart';

String resultTitle(QuizFinishResultModel result) {
  if (result.perfect) return 'Perfeito! Você gabaritou!';
  if (result.scorePercent >= 70) return 'Muito bem!';
  if (result.scorePercent >= 40) return 'Bom esforço!';
  return 'Continue praticando!';
}

class QuizResultView extends StatelessWidget {
  final QuizPlayController controller;

  const QuizResultView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final result = controller.result.value;
    if (result == null) return const SizedBox.shrink();
    final section = controller.section;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      OwlComponent(
                        size: 150,
                        animation: 'medical_anim.json',
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        header: true,
                        child: TextAppComponent(
                          value: resultTitle(result),
                          textAlign: TextAlign.center,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: result.perfect
                              ? QuizColors.goldShadow
                              : QuizColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextAppComponent(
                        value: result.title,
                        textAlign: TextAlign.center,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: QuizColors.mutedText,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _stat(
                            'box_acertos',
                            'Acertos',
                            '${result.correctCount}/${result.totalQuestions}',
                            QuizColors.primary,
                          ),
                          const SizedBox(width: 10),
                          _stat(
                            'box_total_xp',
                            'Pontos',
                            '+${result.pointsAwarded}',
                            QuizColors.goldShadow,
                          ),
                          const SizedBox(width: 10),
                          _stat(
                            'box_tempo',
                            'Tempo',
                            result.durationLabel,
                            const Color(0xFF1899D6),
                          ),
                        ],
                      ),
                      if (result.courseCompleted) ...[
                        const SizedBox(height: 16),
                        _courseCompleted(result),
                      ],
                      const SizedBox(height: 24),
                      _message(result, section.perfectBonus),
                    ],
                  ),
                ),
              ),
              GameButtonComponent(
                label: 'Voltar ao caminho',
                onPressed: controller.close,
              ),
            ],
          ),
        ),
        if (result.perfect || result.courseCompleted)
          IgnorePointer(
            child: Lottie.asset(
              'assets/animations/confetti.json',
              repeat: false,
              fit: BoxFit.cover,
            ),
          ),
      ],
    );
  }

  Widget _stat(String asset, String label, String value, Color color) {
    return Expanded(
      child: Semantics(
        label: '$label: $value',
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SvgPicture.asset('assets/animations/$asset.svg', height: 300),
              Positioned.fill(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsetsGeometry.only(left: 25, bottom: 20),
                        child: TextAppComponent(
                          value: value,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Banner shown once, when this section completed the course.
  Widget _courseCompleted(QuizFinishResultModel result) {
    final course = result.courseTitle ?? 'o curso';
    final bonus = result.courseBonusAwarded > 0
        ? ' +${result.courseBonusAwarded} pontos de bônus!'
        : '';
    return Semantics(
      liveRegion: true,
      label: 'Curso concluído: $course.$bonus',
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: QuizColors.gold,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: QuizColors.goldShadow, offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: Colors.white,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Curso concluído!',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Você terminou todas as sessões de $course.$bonus',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _message(QuizFinishResultModel result, int perfectBonus) {
    final lines = <String>[
      if (result.pointsAwarded > 0)
        'Você ganhou ${result.pointsAwarded} pontos! Eles já estão no seu histórico de pontuação.'
      else if (perfectBonus > 0)
        'Acerte todas as perguntas para ganhar o bônus de $perfectBonus pontos.'
      else
        'Obrigado por participar!',
      if (result.nextAvailableAt != null &&
          result.nextAvailableAt!.isAfter(DateTime.now()))
        'Você poderá jogar esta sessão de novo a partir de '
            '${DateFormat('dd/MM/yyyy').format(result.nextAvailableAt!)}.',
    ];
    return OwlSpeechComponent(
      text: lines.join(' '),
      animation: 'medical_anim.json',
      owlSize: 0,
      typewriter: false,
      fontSize: 15,
    );
  }
}
