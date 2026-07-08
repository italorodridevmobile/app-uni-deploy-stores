import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/questionnaire-module/controller/questionnaire.controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProgressBarQuestionnaire extends StatelessWidget {
  ProgressBarQuestionnaire({
    super.key,
    required this.actualProgress,
    required this.totalProgress,
    required this.color,
    this.increaseBottom = false,
  });

  final double MIN_WIDTH = 40;

  final QuestionnaireController ctrl = Get.find<QuestionnaireController>();

  final int actualProgress;
  final int totalProgress;
  final Color color;
  final bool increaseBottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 12,
        left: 18,
        right: 18,
        bottom: increaseBottom ? 26 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColor.info[100]!.withAlpha(128),
        borderRadius: BorderRadius.circular(200),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.background,
          borderRadius: BorderRadius.circular(200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return AnimatedContainer(
                        curve: Curves.easeOutCubic,
                        duration: const Duration(milliseconds: 600),
                        width:
                            MIN_WIDTH +
                            ((constraints.maxWidth - MIN_WIDTH) *
                                ((actualProgress + 1) / totalProgress)),
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(200),
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "${actualProgress + 1}/$totalProgress",
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: AppFont.UnimedSans,
                              color: AppColor.pantone7722C,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
