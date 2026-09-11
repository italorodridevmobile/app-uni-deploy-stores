import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';

class ProgressBarUpdateProfile extends StatelessWidget {
  const ProgressBarUpdateProfile({
    super.key,
    required this.actualProgress,
    required this.totalProgress,
    required this.color,
    this.increaseBottom = false,
  });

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
                            constraints.maxWidth *
                            ((actualProgress + 1) / totalProgress),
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
