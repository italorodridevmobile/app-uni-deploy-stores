import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/question.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/questionnaire_header.model.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/view/components/option_questionnaire.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/view/components/progress_bar_questionnaire.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/button_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/iterable_extensions.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

class QuestionPage extends GetView<QuestionnaireController> {
  QuestionPage({super.key});

  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {

    QuestionnaireHeaderModel questionnaire = controller
                                      .listQuestionnairesHeader[controller
                                          .indexSelectedHeaderQuestionnaire!];

    if (controller.indexSelectedHeaderQuestionnaire == null) {
      throw "No selected type questionnaire";
    }
      
    if (controller.indexSelectedQuestion.value == null) {
      throw "No selected question";
    }
      
    return Obx(() {
      return PopScope(
        canPop: controller.indexSelectedQuestion.value! == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            controller.setVariablesBackQuestion();
          }
        },
        child: LoadingOverlay(
          isLoading: configService.isLoading,
          progressIndicator: ProgressAppComponent(),
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: Size(double.infinity, 0),
                child: ToolbarAppComponent(
                  onPressedMenu: () {},
                  onPressedBack: () {
                    controller.backQuestion();
                  },
                  title: "Questionário",
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 30,
                  ),
                  child: Obx(() {
                    QuestionModel selectedQuestion = controller
                        .listQuestions[controller.indexSelectedQuestion.value!];

                    return Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Column(
                              children: [
                                ProgressBarQuestionnaire(
                                  color: questionnaire
                                      .colorBackground,
                                  actualProgress:
                                      controller.indexSelectedQuestion.value!,
                                  totalProgress:
                                      controller.listQuestions.length,
                                  // increaseBottom: selectedQuestion.subgroup != null,
                                ),
                                // if (selectedQuestion.subgroup != null) SizedBox(
                                //   height: 10,
                                // )
                              ],
                            ),
                            // if (selectedQuestion.subgroup != null) Positioned(
                            //   child: Container(
                            //     padding: const EdgeInsets.symmetric(
                            //       horizontal: 17,
                            //       vertical: 3,
                            //     ),
                            //     decoration: BoxDecoration(
                            //       color: controller.listQuestionnairesHeader[controller.indexSelectedHeaderQuestionnaire!].colorBackground,
                            //       borderRadius: BorderRadius.circular(60)
                            //     ),
                            //     child: Text(
                            //       selectedQuestion.subgroup!,
                            //       style: TextStyle(
                            //         fontSize: 12,
                            //         fontWeight: FontWeight.bold,
                            //         color: AppColor.pantone7722C
                            //       ),
                            //     ),
                            //   )
                            // )
                          ],
                        ),
                        const SizedBox(height: 30),
                        AnimatedSwitcher(
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeOutCubic,
                          duration: const Duration(milliseconds: 900),
                          transitionBuilder: (child, animation) {
                            return SlideTransition(
                              position: Tween(
                                begin: Offset(
                                  controller.isBackingQuestion.value
                                      ? -1.0
                                      : 1.0,
                                  0.0,
                                ),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            );
                          },
                          child: controller.loadingQuestion.value
                              ? Container()
                              : Column(
                                  children: [
                                    Container(
                                      color: AppColor.background,
                                      child: Column(
                                        children: [
                                          if (questionnaire.preText != null) Column(
                                            children: [
                                              ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  maxWidth: 200,
                                                ),
                                                child: RichText(
                                                  textAlign: TextAlign.center,
                                                  text: TextSpan(
                                                    text: questionnaire
                                                        .preText,
                                                    style: TextStyle(
                                                      color: AppColor.highlight9,
                                                      fontSize: 16,
                                                      fontFamily:
                                                          AppFont.UnimedSlab,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                            ],
                                          ),
                                          Text(
                                            selectedQuestion.title,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColor.highlight9,
                                              fontSize: 22,
                                              fontFamily: AppFont.UnimedSlab,
                                            ),
                                          ),
                                          if (selectedQuestion.description != null) Column(
                                            children: [
                                              const SizedBox(height: 20),
                                              ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  maxWidth: 350,
                                                ),
                                                child: RichText(
                                                  textAlign: TextAlign.center,
                                                  text: TextSpan(
                                                    text: selectedQuestion
                                                        .description,
                                                    style: TextStyle(
                                                      color: AppColor.highlight9,
                                                      fontSize: 16,
                                                      fontFamily:
                                                          AppFont.UnimedSlab,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 26),
                                          Column(
                                            spacing: 16,
                                            children: selectedQuestion.options
                                                .mapIndexed(
                                                  (
                                                    elem,
                                                    index,
                                                  ) => OptionQuestionnaire(
                                                    value: index,
                                                    text:
                                                        "${elem.points} - ${elem.text}",
                                                    onPress: () {
                                                      controller
                                                              .idSelectedOption
                                                              .value =
                                                          elem.id;
                                                    },
                                                    isSelected:
                                                        controller
                                                            .idSelectedOption
                                                            .value ==
                                                        elem.id,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 26),
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ButtonAppComponent(
                            padding: const EdgeInsets.all(0),
                            label: "Continuar",
                            onPressed: controller.idSelectedOption.value == null
                                ? null
                                : () {
                                    controller.selectOption();
                                  },
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
