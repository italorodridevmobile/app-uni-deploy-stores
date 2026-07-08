import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/data/models/game/questionnaire_header.model.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/view/components/toolbar_questionnaire.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/button_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/config.service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

class IntroQuestionnaire extends GetView<QuestionnaireController> {
  IntroQuestionnaire({super.key});

  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    if (controller.indexSelectedHeaderQuestionnaire == null)
      throw "No selected type questionnaire";

    QuestionnaireHeaderModel selectedHeader = controller
        .listQuestionnairesHeader[controller.indexSelectedHeaderQuestionnaire!];

    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColor.primary,
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                showShadow: false,
                onPressedMenu: () {},
                onPressedBack: () {
                  Get.back();
                },
                title: "Questionário",
                colorIcon: AppColor.background,
                colorText: AppColor.background,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ToolbarQuestionnaireComponent(
                    showbackButton: true,
                    screenName: "Questionário",
                    child: AnimatedBuilder(
                      animation: controller.controllerAnimationImage,
                      builder: (context, child) {
                        return Positioned(
                          right: 0,
                          left: 0,
                          bottom: controller.positionAnimation.value,
                          child: Opacity(
                            opacity: controller.opacityAnimation.value,
                            child: child,
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25.0),
                        child: Image.asset(
                          "assets/images/anxiety-intro-questionnaire.png",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 35,
                    ),
                    child: Column(
                      spacing: 22,
                      children: [
                        SvgPicture.asset(
                          "assets/svg/icon_logo.svg",
                          height: 80,
                          width: 80,
                          colorFilter: ColorFilter.mode(
                            selectedHeader.colorBackground,
                            BlendMode.srcIn,
                          ),
                        ),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: selectedHeader.title,
                            style: TextStyle(
                              color: AppColor.highlight9,
                              fontSize: 24,
                              fontFamily: AppFont.UnimedSlab,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: selectedHeader.description,
                            style: TextStyle(
                              color: AppColor.pantone7722C,
                              fontSize: 16,
                              fontFamily: AppFont.UnimedSans,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 295,
                          height: 42,
                          child: ButtonAppComponent(
                            padding: const EdgeInsets.all(0),
                            label: "Iniciar questionário",
                            onPressed: () {
                              controller.initQuestionnaire();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
