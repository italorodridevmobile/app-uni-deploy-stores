import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/controller/attendance.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/model/types_attendance.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/view/components/container_day.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CalendarAttendance extends StatelessWidget {
  CalendarAttendance({super.key, required this.isLoading, required this.ctrl});

  final AttendanceController ctrl;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(44),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColor.info[100]?.withAlpha(77),
      ),
      child: Obx(() {
        DateTime showedMonth = ctrl.showedMonth.value;

        return Column(
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () async {
                    if (isLoading == false) {
                      await ctrl.backDateMonth();
                      await ctrl.getHistoricMonth();
                    }
                  },
                  icon: Icon(
                    Icons.keyboard_arrow_left_rounded,
                    color: AppColor.success,
                    size: 28,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return ScaleTransition(scale: animation, child: child);
                      },
                  child: Text(
                    "${showedMonth.toMonthPT().toUpperCase()} ${showedMonth.year}",
                    key: ValueKey<String>(
                      "${showedMonth.toMonthPT().toUpperCase()} ${showedMonth.year}",
                    ),
                    style: TextStyle(
                      color: AppColor.primary,
                      fontFamily: AppFont.UnimedSlab,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ctrl.isCurrentMonth()
                    ? Container(width: 28)
                    : IconButton(
                        onPressed: () async {
                          if (isLoading == false) {
                            await ctrl.nextDateMonth();
                            await ctrl.getHistoricMonth();
                          }
                        },
                        icon: Icon(
                          Icons.keyboard_arrow_right_rounded,
                          color: AppColor.success,
                          size: 28,
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 40),

            // CALENDAR
            AnimatedCrossFade(
              crossFadeState: isLoading == true
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 700),
              firstCurve: Curves.easeInOut,
              secondCurve: Curves.easeInOut,
              firstChild: SizedBox(
                height: 270,
                child: Center(child: ProgressAppComponent()),
              ),
              secondChild: GridView.count(
                primary: false,
                shrinkWrap: true,
                crossAxisSpacing: 2,
                mainAxisSpacing: 3,
                crossAxisCount: 7,
                children: [
                  ContainerDay(text: "D", isHeader: true),
                  ContainerDay(text: "S", isHeader: true),
                  ContainerDay(text: "T", isHeader: true),
                  ContainerDay(text: "Q", isHeader: true),
                  ContainerDay(text: "Q", isHeader: true),
                  ContainerDay(text: "S", isHeader: true),
                  ContainerDay(text: "S", isHeader: true),

                  // espaçadores antes do primeiro dia do mês
                  for (int i = 1; i < (showedMonth.weekday + 1); i++)
                    ContainerDay(text: ""),

                  // dias do mês
                  for (
                    DateTime indexDay = showedMonth;
                    indexDay.month == showedMonth.month;
                    indexDay = indexDay.add(const Duration(days: 1))
                  )
                    ContainerDay(
                      text: indexDay.day.toString(),
                      statusDay: ctrl.testFunctionDay(indexDay),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // LEGENDA
            Builder(
              builder: (context) {
                var listCaptions = [...StatusRoutineUser.values];
                listCaptions.remove(StatusRoutineUser.nd);

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: listCaptions
                      .map(
                        (elem) => renderCaptionItem(
                          elem.toColor(),
                          elem.toStringPT(),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  Row renderCaptionItem(Color color, String label) {
    return Row(
      spacing: 5,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: color,
          ),
        ),
        TextAppComponent(
          value: label,
          fontSize: 12,
          color: AppColor.pantone7722C,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}
