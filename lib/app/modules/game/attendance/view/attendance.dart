import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/model/types_attendance.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/view/components/calendar_attendance.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/view/components/card_status_achivement.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../../services/config.service.dart';
import '../../../utils/components/text_app.component.dart';
import '../controller/attendance.controller.dart';

class AttendancePage extends GetView<AttendanceController> {
  final ConfigService configService = Get.find<ConfigService>();

  AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Histórico de check-ins",
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 26,
              children: [
                TextAppComponent(
                  value: "Cada check-in conta",
                  color: AppColor.primary,
                  fontFamily: AppFont.UnimedSlab,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
                Obx(() {
                  return configService.isLoading == true
                      ? Shimmer(
                          duration: Duration(seconds: 5),
                          interval: Duration(seconds: 5),
                          colorOpacity: 0,
                          enabled: true,
                          direction: ShimmerDirection.fromLTRB(),
                          child: Container(
                            padding: const EdgeInsets.all(44),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              color: AppColor.info[100]?.withAlpha(77),
                            ),
                          ),
                        )
                      : ValueListenableBuilder(
                          valueListenable: controller.status,
                          builder: (context, StatusRoutineUser status, child) {
                            if (status == StatusRoutineUser.nd) {
                              return Obx(() {
                                return configService.isLoading == false
                                    ? TextComponent(
                                        value:
                                            'Nenhum check-in foi realizado neste mês.',
                                        color: AppColor.neutral1,
                                      )
                                    : Container();
                              });
                            } else {
                              return CardStatusAchivement(
                                statusRoutineUser: status,
                              );
                            }
                          },
                        );
                }),

                TextAppComponent(
                  value: "Calendário de assiduidade",
                  color: AppColor.primary,
                  fontFamily: AppFont.UnimedSlab,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
                Obx(() {
                  return CalendarAttendance(
                    ctrl: controller,
                    isLoading:
                        controller.calendarLoad.value ||
                        configService.isLoading,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
