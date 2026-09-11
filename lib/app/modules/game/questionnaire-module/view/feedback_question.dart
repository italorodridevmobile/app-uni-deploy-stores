import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/button_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../historic/enums/status_emotion_checkin.enum.dart';

class FeedbackQuestion extends StatelessWidget {
  FeedbackQuestion({super.key});

  final QuestionnaireController ctrl = Get.find<QuestionnaireController>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {},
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
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Obx(() {
              return AnimatedBuilder(
                animation: ctrl.controllerAnimationImage,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, ctrl.positionAnimation.value),
                    child: Opacity(
                      opacity: ctrl.opacityAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: ctrl.loadingFeedback.value
                    ? Container()
                    : Column(
                        spacing: 24,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            StatusEmotionCheckInEnum.muitoBem.toIconImage()!,
                          ),
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              text: "Obrigado pela sua resposta!",
                              style: TextStyle(
                                color: AppColor.highlight9,
                                fontFamily: AppFont.UnimedSlab,
                                fontSize: 24,
                              ),
                            ),
                          ),
                          Text(
                            "Sua resposta nos ajuda a compreender melhor a necessidade de nossos colaboradores, muito obrigado.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColor.highlight10,
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: ButtonAppComponent(
                                    padding: const EdgeInsets.all(0),
                                    label: "Voltar aos questionários",
                                    onPressed: () {
                                      ctrl.advanceFeedback();
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
