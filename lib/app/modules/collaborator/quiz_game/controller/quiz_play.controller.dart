import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../data/repository/collaborator/quiz_game.repository.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../services/quiz_audio.service.dart';

enum QuizPhase { intro, loading, question, finishing, result }

/// One play of a section: owl introduction, questions with immediate feedback
/// and the final score. Every answer is saved by the backend, so leaving the
/// page and coming back resumes from the first unanswered question.
class QuizPlayController extends GetxController {
  final QuizGameRepository repo = QuizGameRepository();
  final QuizAudioService audio = Get.find<QuizAudioService>();

  /// Section opened from the path (title/intro are shown before starting).
  late final QuizPathSectionModel section;

  final Rx<QuizPhase> phase = QuizPhase.intro.obs;
  final Rxn<QuizAttemptModel> attempt = Rxn<QuizAttemptModel>();
  final RxInt currentIndex = 0.obs;
  final RxnInt selectedOptionId = RxnInt();
  final Rxn<QuizAnswerResultModel> answerResult = Rxn<QuizAnswerResultModel>();
  final RxInt correctCount = 0.obs;
  final RxBool isSending = false.obs;
  final Rxn<QuizFinishResultModel> result = Rxn<QuizFinishResultModel>();

  /// Set when the section was edited/removed: the play page closes back to the path.
  final RxnString blockedMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    section = Get.arguments as QuizPathSectionModel;
  }

  @override
  void onReady() {
    super.onReady();
    audio.fanfare();
  }

  bool get isResume => section.state == QuizSectionState.inProgress;

  QuizQuestionModel? get currentQuestion {
    final questions = attempt.value?.questions ?? const [];
    final index = currentIndex.value;
    return index < questions.length ? questions[index] : null;
  }

  int get totalQuestions => attempt.value?.questions.length ?? section.totalQuestions;

  /// 0..1, counting the question being answered once it has a result.
  double get progress {
    final total = totalQuestions;
    if (total == 0) return 0;
    final done = currentIndex.value + (answerResult.value != null ? 1 : 0);
    return (done / total).clamp(0, 1).toDouble();
  }

  // ------------------------------------------------------------------ flow

  Future<void> start() async {
    phase.value = QuizPhase.loading;
    try {
      final Response res = await repo.startAttempt(section.id);
      if (!_ok(res)) {
        phase.value = QuizPhase.intro;
        _handleError(res);
        return;
      }
      final data = QuizAttemptModel.fromJson(Map<String, dynamic>.from(res.body));
      attempt.value = data;
      correctCount.value = data.correctCount;
      _resetQuestion();
      currentIndex.value = data.firstUnansweredIndex;
      if (data.questions.isEmpty) {
        phase.value = QuizPhase.intro;
        _snack('Esta sessão ainda não tem perguntas.');
        return;
      }
      if (currentIndex.value >= data.questions.length) {
        await finish();
      } else {
        phase.value = QuizPhase.question;
      }
    } catch (_) {
      phase.value = QuizPhase.intro;
      _snack('Não foi possível iniciar o quiz. Verifique sua conexão e tente novamente.');
    }
  }

  void select(int optionId) {
    if (answerResult.value != null || isSending.value) return;
    HapticFeedback.selectionClick();
    selectedOptionId.value = optionId;
  }

  Future<void> check() async {
    final question = currentQuestion;
    final optionId = selectedOptionId.value;
    final current = attempt.value;
    if (question == null || optionId == null || current == null || isSending.value) return;

    isSending.value = true;
    try {
      final Response res = await repo.answer(
        attemptId: current.attemptId,
        questionId: question.id,
        optionId: optionId,
      );
      if (!_ok(res)) {
        if (_code(res) == 'QUIZ_QUESTION_ALREADY_ANSWERED') {
          // Answered from another device or a lost response: reload the saved progress.
          await start();
          return;
        }
        _handleError(res);
        return;
      }
      final answer = QuizAnswerResultModel.fromJson(Map<String, dynamic>.from(res.body));
      answerResult.value = answer;
      if (answer.correct) {
        correctCount.value++;
        HapticFeedback.lightImpact();
        audio.correct();
      } else {
        HapticFeedback.heavyImpact();
        audio.wrong();
      }
    } catch (_) {
      _snack('Não foi possível enviar sua resposta. Tente novamente.');
    } finally {
      isSending.value = false;
    }
  }

  Future<void> next() async {
    if (answerResult.value == null) return;
    if (currentIndex.value + 1 < totalQuestions) {
      currentIndex.value++;
      _resetQuestion();
    } else {
      await finish();
    }
  }

  Future<void> finish() async {
    final current = attempt.value;
    if (current == null) return;
    phase.value = QuizPhase.finishing;
    try {
      final Response res = await repo.finish(current.attemptId);
      if (!_ok(res)) {
        phase.value = QuizPhase.question;
        _handleError(res);
        return;
      }
      result.value = QuizFinishResultModel.fromJson(Map<String, dynamic>.from(res.body));
      phase.value = QuizPhase.result;
      audio.fanfare();
      HapticFeedback.mediumImpact();
    } catch (_) {
      phase.value = QuizPhase.question;
      _snack('Não foi possível finalizar o quiz. Seu progresso está salvo; tente novamente.');
    }
  }

  void close() => Get.back(result: phase.value == QuizPhase.result);

  void _resetQuestion() {
    selectedOptionId.value = null;
    answerResult.value = null;
  }

  // ---------------------------------------------------------------- errors

  bool _ok(Response res) =>
      (res.statusCode ?? 0) >= 200 && (res.statusCode ?? 0) < 300 && res.body is Map;

  String? _code(Response res) => res.body is Map ? res.body['code']?.toString() : null;

  String? _message(Response res) =>
      res.body is Map ? res.body['message']?.toString() : null;

  void _handleError(Response res) {
    if (res.statusCode == 1502) {
      _snack('Sua sessão expirou, por favor realize o login novamente!');
      return;
    }
    final code = _code(res);
    final changed = code == 'QUIZ_SECTION_CHANGED' || res.statusCode == 404;
    if (changed) {
      blockedMessage.value = res.statusCode == 404
          ? 'Esta sessão foi removida e não pode mais ser jogada.'
          : 'Esta sessão foi atualizada e o progresso anterior não vale mais. '
              'Volte ao caminho e comece a nova versão.';
      return;
    }
    _snack(_message(res) ?? 'Ocorreu um erro inesperado. Tente novamente.');
  }

  void _snack(String text) {
    SnackbarAppComponent.show(Get.context!, text: text);
  }
}
