import 'package:app_colabora_unimedjp/app/data/models/collaborator/quiz_game.model.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/components/option_button.component.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/components/path_layout.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/components/path_node.component.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/components/quiz_question.view.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/components/quiz_result.view.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/quiz_courses.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/quiz_game/view/quiz_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _section(int id, String state, {bool completed = false}) =>
    {
      'id': id,
      'title': 'Sessao $id',
      'position': id,
      'totalQuestions': 4,
      'pointsPerCorrect': 0,
      'perfectBonus': 10,
      'maxPoints': 10,
      'state': state,
      'completed': completed,
      'answeredCount': state == 'IN_PROGRESS' ? 2 : 0,
    };

QuizFinishResultModel _result(int correct, int total) => QuizFinishResultModel(
  attemptId: 1,
  sectionId: 1,
  title: 'Consumo Consciente',
  correctCount: correct,
  totalQuestions: total,
  perfect: correct == total,
  pointsAwarded: correct == total ? 10 : 0,
);

void main() {
  group('models', () {
    test(
      'path parses states and points the owl to the section in progress',
      () {
        final path = QuizPathModel.fromJson({
          'totalSections': 3,
          'completedSections': 1,
          'totalPointsEarned': 10,
          'sections': [
            _section(1, 'COOLDOWN', completed: true),
            _section(2, 'IN_PROGRESS'),
            _section(3, 'LOCKED'),
          ],
        });

        expect(path.sections.map((s) => s.state), [
          QuizSectionState.cooldown,
          QuizSectionState.inProgress,
          QuizSectionState.locked,
        ]);
        expect(path.currentIndex, 1);
        expect(path.sections[1].progress, 0.5);
        expect(path.allCompleted, isFalse);
      },
    );

    test(
      'owl goes to the first section never played, then to a replayable one',
      () {
        final fresh = QuizPathModel.fromJson({
          'sections': [
            _section(1, 'COMPLETED', completed: true),
            _section(2, 'AVAILABLE'),
          ],
        });
        expect(fresh.currentIndex, 1);

        final replay = QuizPathModel.fromJson({
          'sections': [
            _section(1, 'COOLDOWN', completed: true),
            _section(2, 'COMPLETED', completed: true),
          ],
        });
        expect(replay.currentIndex, 1);
        expect(replay.allCompleted, isTrue);
      },
    );

    test(
      'unknown state is treated as locked and only playable states open',
      () {
        expect(QuizSectionState.fromApi('SOMETHING'), QuizSectionState.locked);
        expect(QuizSectionState.locked.playable, isFalse);
        expect(QuizSectionState.cooldown.playable, isFalse);
        expect(QuizSectionState.inProgress.playable, isTrue);
        expect(QuizSectionState.completed.playable, isTrue);
      },
    );

    test('resumed attempt continues from the first unanswered question', () {
      final attempt = QuizAttemptModel.fromJson({
        'attemptId': 9,
        'sectionId': 1,
        'title': 'Consumo Consciente',
        'totalQuestions': 3,
        'answeredCount': 1,
        'resumed': true,
        'questions': [
          {
            'id': 11,
            'statement':
                'Qual o percentual de energia consumido no modo stand by?',
            'options': [
              {'id': 111, 'text': '5% a 10%'},
              {'id': 112, 'text': '1% a 7%'},
              {'id': 113, 'text': '15% a 20%'},
            ],
            'answer': {
              'questionId': 11,
              'selectedOptionId': 111,
              'correct': true,
              'correctOptionId': 111,
            },
          },
          {'id': 12, 'statement': 'Pergunta 2', 'options': []},
          {'id': 13, 'statement': 'Pergunta 3', 'options': []},
        ],
      });

      expect(attempt.resumed, isTrue);
      expect(attempt.questions.first.options.length, 3);
      expect(attempt.questions.first.answer!.correct, isTrue);
      expect(attempt.firstUnansweredIndex, 1);
    });

    test(
      'attempt with everything answered resumes at the end (ready to finish)',
      () {
        final attempt = QuizAttemptModel.fromJson({
          'attemptId': 9,
          'sectionId': 1,
          'title': 'x',
          'questions': [
            {
              'id': 11,
              'statement': 'a',
              'answer': {'questionId': 11, 'correct': false},
            },
          ],
        });
        expect(attempt.firstUnansweredIndex, 1);
      },
    );

    test('finish result computes score and duration', () {
      final result = QuizFinishResultModel.fromJson({
        'attemptId': 9,
        'sectionId': 1,
        'title': 'Consumo Consciente',
        'correctCount': 3,
        'totalQuestions': 4,
        'perfect': false,
        'pointsAwarded': 0,
        'durationSeconds': 125,
        'nextAvailableAt': '2027-03-04T10:00:00',
      });

      expect(result.scorePercent, 75);
      expect(result.durationLabel, '02:05');
      expect(result.nextAvailableAt, DateTime(2027, 3, 4, 10));
    });
  });

  group('courses', () {
    test('courses parse progress and the pending completion bonus', () {
      final data = QuizCoursesModel.fromJson({
        'totalPointsEarned': 60,
        'courses': [
          {
            'id': 1,
            'title': 'Sustentabilidade',
            'description': 'Energia, água e lixo',
            'totalSections': 4,
            'completedSections': 1,
            'completionBonus': 50,
            'completed': false,
            'bonusReceived': false,
            'inProgress': true,
          },
          {
            'id': 2,
            'title': 'Segurança',
            'totalSections': 2,
            'completedSections': 2,
            'completed': true,
            'completionBonus': 50,
            'bonusReceived': true,
          },
        ],
      });

      expect(data.totalPointsEarned, 60);
      final started = data.courses.first;
      expect(started.progress, 0.25);
      expect(started.bonusPending, isTrue);
      expect(courseStatusLabel(started), 'Em andamento');
      final done = data.courses.last;
      expect(done.bonusPending, isFalse);
      expect(courseStatusLabel(done), 'Curso concluído');
      expect(
        courseStatusLabel(
          QuizCourseModel(id: 3, title: 'Novo', totalSections: 3),
        ),
        'Novo',
      );
    });

    test('card colors cycle by position', () {
      expect(courseCardColor(0), courseCardColors.first);
      expect(courseCardColor(courseCardColors.length), courseCardColors.first);
    });

    test(
      'path carries the course and the end of the journey tells about the bonus',
      () {
        final path = QuizPathModel.fromJson({
          'courseId': 1,
          'courseTitle': 'Sustentabilidade',
          'completionBonus': 50,
          'courseCompleted': false,
          'sections': [_section(1, 'AVAILABLE')],
        });
        expect(path.courseTitle, 'Sustentabilidade');
        expect(journeyEndLabel(path), contains('+50 pontos de bônus'));

        final done = QuizPathModel.fromJson({
          'courseCompleted': true,
          'sections': [_section(1, 'COOLDOWN', completed: true)],
        });
        expect(journeyEndLabel(done), 'Você concluiu o curso!');
      },
    );

    test('finish result tells when the course was completed', () {
      final result = QuizFinishResultModel.fromJson({
        'attemptId': 9,
        'sectionId': 4,
        'title': 'Lixo',
        'correctCount': 2,
        'totalQuestions': 2,
        'perfect': true,
        'pointsAwarded': 10,
        'courseId': 1,
        'courseTitle': 'Sustentabilidade',
        'courseCompleted': true,
        'courseBonusAwarded': 50,
      });
      expect(result.courseCompleted, isTrue);
      expect(result.courseBonusAwarded, 50);
      expect(_result(1, 2).courseCompleted, isFalse);
    });
  });

  group('game rules on screen', () {
    test(
      'options show selection before the answer and right/wrong after it',
      () {
        expect(
          optionState(optionId: 1, selectedOptionId: 1, result: null),
          OptionVisualState.selected,
        );
        expect(
          optionState(optionId: 2, selectedOptionId: 1, result: null),
          OptionVisualState.idle,
        );

        final wrong = QuizAnswerResultModel(
          questionId: 1,
          selectedOptionId: 2,
          correct: false,
          correctOptionId: 1,
        );
        expect(
          optionState(optionId: 1, selectedOptionId: 2, result: wrong),
          OptionVisualState.correct,
        );
        expect(
          optionState(optionId: 2, selectedOptionId: 2, result: wrong),
          OptionVisualState.wrong,
        );
        expect(
          optionState(optionId: 3, selectedOptionId: 2, result: wrong),
          OptionVisualState.disabled,
        );
      },
    );

    test('result headline follows the score', () {
      expect(resultTitle(_result(4, 4)), 'Perfeito! Você gabaritou!');
      expect(resultTitle(_result(3, 4)), 'Muito bem!');
      expect(resultTitle(_result(2, 4)), 'Bom esforço!');
      expect(resultTitle(_result(0, 4)), 'Continue praticando!');
    });

    test('path nodes reflect the section state', () {
      final cooldown = QuizPathSectionModel.fromJson({
        ..._section(1, 'COOLDOWN', completed: true),
        'daysRemaining': 1,
      });
      expect(PathNodeStyle.of(cooldown).caption, 'Disponível em 1 dia');
      expect(
        PathNodeStyle.of(
          QuizPathSectionModel.fromJson(_section(2, 'LOCKED')),
        ).icon,
        Icons.lock_rounded,
      );
      expect(
        PathNodeStyle.actionLabel(QuizSectionState.inProgress),
        'CONTINUAR',
      );
    });

    test(
      'cards alternate sides, stars zigzag around the middle and stay on screen',
      () {
        const width = 360.0;
        expect(PathLayout.starOnLeft(0), isTrue);
        expect(PathLayout.starOnLeft(1), isFalse);
        expect(PathLayout.center(0, width).dx, lessThan(width / 2));
        expect(PathLayout.center(1, width).dx, greaterThan(width / 2));
        expect(
          PathLayout.cardLeft(0, width),
          greaterThan(PathLayout.cardLeft(1, width)),
        );
        for (final i in [0, 1]) {
          expect(PathLayout.cardLeft(i, width), greaterThanOrEqualTo(0));
          expect(
            PathLayout.cardLeft(i, width) + PathLayout.cardWidth,
            lessThanOrEqualTo(width),
          );
        }
        expect(
          PathLayout.center(2, width).dy - PathLayout.center(1, width).dy,
          PathLayout.rowHeight,
        );
        expect(PathLayout.height(3), greaterThan(PathLayout.height(2)));
      },
    );

    test('card star turns yellow once the section was finished', () {
      final open = QuizPathSectionModel.fromJson(_section(1, 'AVAILABLE'));
      final done = QuizPathSectionModel.fromJson(
        _section(2, 'COOLDOWN', completed: true),
      );
      expect(
        PathNodeStyle.cardAsset(open, 0),
        'assets/animations/container_estrela_default_esquerda.riv',
      );
      expect(
        PathNodeStyle.cardAsset(open, 1),
        'assets/animations/container_estrela_default_direita.riv',
      );
      expect(
        PathNodeStyle.cardAsset(done, 0),
        'assets/animations/container_estrela_amarela_esquerdo.riv',
      );
      expect(
        PathNodeStyle.cardAsset(done, 1),
        'assets/animations/container_estrela_amarela_direito.riv',
      );
    });
  });
}
