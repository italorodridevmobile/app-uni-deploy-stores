import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/enums/state_questionnaire.enum.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ButtonNavigateQuestionnaire extends StatelessWidget {
  ButtonNavigateQuestionnaire({
    super.key,
    required this.typeQuestionnaire,
    required this.backgroundColor,
    required this.position,
    required this.state,
    required this.daysToUnblock,
  });

  final QuestionnaireController ctrl = Get.find<QuestionnaireController>();

  final String typeQuestionnaire;
  final Color backgroundColor;
  final int position;
  final StateQuestionnaireEnum state;
  final int? daysToUnblock;

  @override
  Widget build(BuildContext context) {
    String? posText;

    if (state == StateQuestionnaireEnum.STARTED) {
      posText = " - Iniciado";
    } else if (state == StateQuestionnaireEnum.FINISHED) {
      posText = " - Finalizado";
    }

    return GestureDetector(
      onTap: () {
        if (state != StateQuestionnaireEnum.FINISHED) {
          ctrl.navigateQuestionnaire(position);
        } else {
          ctrl.showCompleteQuestionnaireWarning(true);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                spacing: 2,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 16, color: AppColor.pantone7722C),
                      children: [
                        TextSpan(text: typeQuestionnaire),
                        if (posText != null)
                          TextSpan(
                            text: posText,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (daysToUnblock != null) Text(
                    "$daysToUnblock dia(s) para reiniciar",
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColor.primary,
                      fontFamily: AppFont.UnimedSans
                    ),
                  )
                ],
              ),
            ),
            if (state == StateQuestionnaireEnum.FINISHED)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColor.highlight9, width: 1.5),
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
                padding: const EdgeInsets.all(3),
                child: Icon(Icons.done, color: AppColor.highlight9, size: 16),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: AppColor.highlight9,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
