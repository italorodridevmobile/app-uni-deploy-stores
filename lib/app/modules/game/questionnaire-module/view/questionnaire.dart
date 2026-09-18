import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/view/components/button_navigate_questionnaire.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/alert_message_screen_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/error_screen.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/iterable_extensions.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../utils/components/progress_app.component.dart';

class QuestionnairePage extends GetView<QuestionnaireController> {
  final QuestionnaireController ctrl = Get.find<QuestionnaireController>();
  final ConfigService configService = Get.find<ConfigService>();

  QuestionnairePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.black.withAlpha(40),
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                title: "Questionário",
                showBackButton: false,
              ),
            ),
          ),
          body: SafeArea(
            child: Obx(() {
              if (ctrl.loadHeaderError.value != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ErrorScreen(
                    title: controller.loadHeaderError.value!,
                    tryAgainFunction: () {
                      controller.loadHeaderQuestionnaires();
                    },
                  ),
                );
              }

              return Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Como você tem\nse sentido?",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColor.highlight9,
                                fontSize: 24,
                                fontFamily: AppFont.UnimedSlab,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              "Responda aos questionários e acompanhe diferentes aspectos da sua saúde emocional e ganhe 120 pontos. Leva só alguns minutos.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColor.pantone7722C,
                                fontSize: 16,
                                fontFamily: AppFont.UnimedSans,
                              ),
                            ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                Get.toNamed(RoutesApp.FAQ);
                              },
                              child: Text(
                                "Dúvidas comuns",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.highlight9,
                                  decorationColor: AppColor.highlight9,
                                  fontSize: 16,
                                  fontFamily: AppFont.UnimedSans,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            Column(
                              spacing: 10,
                              children: controller.listQuestionnairesHeader
                                  .mapIndexed(
                                    (elem, index) =>
                                        ButtonNavigateQuestionnaire(
                                          position: index,
                                          typeQuestionnaire: elem.name,
                                          backgroundColor: elem.colorBackground,
                                          state: elem.state,
                                          daysToUnblock: elem.daysToUnblock,
                                        ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 700),
                      switchInCurve: Curves.fastEaseInToSlowEaseOut,
                      switchOutCurve: Curves.easeInOutBack,
                      transitionBuilder: (child, animation) {
                        final slide = Tween<Offset>(
                          begin: const Offset(0, -0.2),
                          end: Offset.zero,
                        ).animate(animation);

                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: slide, child: child),
                        );
                      },
                      child: ctrl.showCompleteQuestionnaireWarning.value
                          ? SizedBox(
                              width: 320,
                              height: 145,
                              child: AlertScreenApp(
                                title: "Formulário Concluido",
                                theme: ThemeAlert.warning,
                                onPressedClosed: () {
                                  ctrl.showCompleteQuestionnaireWarning(false);
                                },
                                description: [
                                  TextSpan(
                                    text:
                                        "Você já concluiu esse questionário. Aguarde o período indicado para responde-lo novamente!",
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      );
    });
  }
}
