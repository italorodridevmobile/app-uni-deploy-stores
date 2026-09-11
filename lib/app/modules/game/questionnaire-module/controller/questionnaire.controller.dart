import 'package:app_colabora_unimedjp/app/data/models/game/question.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/questionnaire_header.model.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/enums/state_questionnaire.enum.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../../data/repository/game/questionnaires.repository.dart';

class QuestionnaireController extends GetxController
    with GetSingleTickerProviderStateMixin {
  QuestionnairesRepository repo = QuestionnairesRepository();

  RxList<QuestionnaireHeaderModel> listQuestionnairesHeader =
      <QuestionnaireHeaderModel>[].obs;
  Rx<String?> loadHeaderError = Rx(null);
  int? indexSelectedHeaderQuestionnaire;

  RxList<QuestionModel> listQuestions = <QuestionModel>[].obs;
  final Rx<int?> idSelectedOption = Rx(null);
  final Rx<int?> indexSelectedQuestion = Rx(null);
  final Rx<bool> loadingQuestion = Rx(false);
  final Rx<bool> isBackingQuestion = Rx(false);
  final Rx<bool> loadingFeedback = Rx(false);
  final Rx<bool> showCompleteQuestionnaireWarning = Rx(false);

  late AnimationController controllerAnimationImage;
  late Animation<double> opacityAnimation;
  late Animation<double> positionAnimation;

  @override
  void onInit() {
    super.onInit();

    loadHeaderQuestionnaires();

    controllerAnimationImage = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controllerAnimationImage,
        curve: Curves.easeInOut,
      ),
    );

    positionAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(
        parent: controllerAnimationImage,
        curve: Curves.easeInOut,
      ),
    );

    ever(loadingQuestion, (value) {
      if (value == false) return;

      Future.delayed(const Duration(milliseconds: 200), () {
        loadingQuestion.value = false;
      });
    });

    ever(loadingFeedback, (value) {
      if (value == false) return;

      Future.delayed(const Duration(milliseconds: 500), () {
        controllerAnimationImage.duration = const Duration(milliseconds: 2100);
        controllerAnimationImage.reset();
        controllerAnimationImage.forward();
        loadingFeedback.value = false;
      });
    });

    ever(showCompleteQuestionnaireWarning, (value) {
      if (value) {
        Future.delayed(const Duration(seconds: 7), () {
          showCompleteQuestionnaireWarning.value = false;
        });
      }
    });
  }

  void loadHeaderQuestionnaires() async {
    try {
      final res = await repo.getHeaderQuestionnaires();

      await AuthStatusCode.getStatus(
        res,
        (message) {
          List<QuestionnaireHeaderModel> loadedQuestionnaires = [];

          for (var elem in res.body) {
            try {
              loadedQuestionnaires.add(QuestionnaireHeaderModel.fromMap(elem));
            } catch (e, stacktrace) {
              print(e);
              print(stacktrace);
            }
          }

          listQuestionnairesHeader.assignAll(loadedQuestionnaires);

          loadHeaderError.value = null;
        },
        (error) {
          loadHeaderError.value = error;
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      loadHeaderError.value =
          "Ocorreu um erro inesperado ao tentar carregar os questionários";
    }
  }

  void initQuestionnaire() async {
    try {
      if (indexSelectedHeaderQuestionnaire == null) {
        throw "Nenhum questionário selecionado";
      }

      final res = await repo.initQuestionnaire(
        listQuestionnairesHeader[indexSelectedHeaderQuestionnaire!].id,
      );

      await AuthStatusCode.getStatus(
        res,
        (message) {
          listQuestionnairesHeader[indexSelectedHeaderQuestionnaire!].state =
              StateQuestionnaireEnum.STARTED;

          List<QuestionModel> newQuestions = [];

          for (var elem in res.body) {
            newQuestions.add(QuestionModel.fromMap(elem));
          }

          int newIndexSelectedQuestion = newQuestions.length - 1;

          for (int i = 0; i < newQuestions.length; i++) {
            if (newQuestions[i].selectedOptionId.value == null) {
              newIndexSelectedQuestion = i;
              break;
            }
          }

          indexSelectedQuestion.value = newIndexSelectedQuestion;
          listQuestions.assignAll(newQuestions);

          Get.toNamed("${RoutesApp.INTRO_QUESTIONARIO}${RoutesApp.QUESTAO}");
        },
        (error) {
          SnackbarAppComponent.show(Get.context!, text: error);
        },
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);

      await SnackbarAppComponent.show(
        Get.context!,
        text: "Ocorreu um erro inesperado ao tentar iniciar o questionário",
      );
    }
  }

  void selectOption() async {
    try {
      if (indexSelectedQuestion.value == null) {
        throw "Nenhuma questão selecionada";
      }

      QuestionModel selectedQuestion =
          listQuestions[indexSelectedQuestion.value!];

      if (idSelectedOption.value == selectedQuestion.selectedOptionId.value) {
        advanceQuestion();
        return;
      }

      if (idSelectedOption.value == null) {
        throw "Nenhuma opção selecionada";
      }

      if (indexSelectedQuestion.value! < (listQuestions.length - 1)) {
        saveSelectedQuestion(selectedQuestion);
      } else {
        saveSelectedQuestionAndFinalize(selectedQuestion);
      }
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);

      await SnackbarAppComponent.show(
        Get.context!,
        text:
            "Ocorreu um erro inesperado ao tentar enviar a resposta da questão",
      );
    }
  }

  void saveSelectedQuestion(QuestionModel selectedQuestion) async {
    final res = await repo.selectOption(
      selectedQuestion.id,
      idSelectedOption.value!,
    );

    await AuthStatusCode.getStatus(
      res,
      (message) {
        selectedQuestion.selectedOptionId.value = idSelectedOption.value;
        advanceQuestion();
      },
      (error) {
        SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  void saveSelectedQuestionAndFinalize(QuestionModel selectedQuestion) async {
    final res = await repo.selectOptionAndFinalize(
      selectedQuestion.id,
      idSelectedOption.value!,
    );

    await AuthStatusCode.getStatus(
      res,
      (message) {
        listQuestionnairesHeader[indexSelectedHeaderQuestionnaire!].state =
            StateQuestionnaireEnum.FINISHED;

        selectedQuestion.selectedOptionId.value = idSelectedOption.value;
        loadingFeedback.value = true;
        Get.offNamed(
          "${RoutesApp.INTRO_QUESTIONARIO}${RoutesApp.FEEDBACK_QUESTAO}",
        );
      },
      (error) {
        SnackbarAppComponent.show(Get.context!, text: error);
      },
    );
  }

  void resetQuestionnaire() {
    for (var elem in listQuestions) {
      elem.selectedOptionId.value = null;
    }
    indexSelectedQuestion.value = null;
  }

  void navigateQuestionnaire(int idQuestionnaire) {
    indexSelectedHeaderQuestionnaire = idQuestionnaire;
    controllerAnimationImage.duration = const Duration(milliseconds: 1000);
    controllerAnimationImage.reset();
    controllerAnimationImage.forward();
    Get.toNamed(RoutesApp.INTRO_QUESTIONARIO);
  }

  void advanceQuestion() {
    isBackingQuestion.value = false;
    loadingQuestion.value = true;
    indexSelectedQuestion.value = (indexSelectedQuestion.value! + 1);
    idSelectedOption.value =
        listQuestions[indexSelectedQuestion.value!].selectedOptionId.value;
  }

  void setVariablesBackQuestion() {
    isBackingQuestion.value = true;
    loadingQuestion.value = true;
    indexSelectedQuestion.value = indexSelectedQuestion.value! - 1;
    idSelectedOption.value =
        listQuestions[indexSelectedQuestion.value!].selectedOptionId.value;
  }

  void backQuestion() {
    if (indexSelectedQuestion.value! > 0) {
      setVariablesBackQuestion();
      return;
    }
    Get.back();
  }

  void advanceFeedback() {
    resetQuestionnaire();
    Get.close(2);
  }
}
