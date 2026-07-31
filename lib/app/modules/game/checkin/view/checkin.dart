import 'package:app_colabora_unimedjp/app/modules/collaborator/home/controller/home_collaborator.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/checkin/view/checkin_motion.dart';
import 'package:app_colabora_unimedjp/app/modules/game/checkin/view/checkin_physic.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/calendar.service.dart';
import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/snackbar.component.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../controller/checkin.controller.dart';
import 'components/progress_checkin.component.dart';

class CheckInPage extends GetView<CheckInController> {
  final HomeCollaboratorController homeController =
      Get.find<HomeCollaboratorController>();
  final CheckInsService checkInService = Get.find<CheckInsService>();
  final ConfigService configService = Get.find<ConfigService>();
  final CalendarService calendarService = Get.find<CalendarService>();

  CheckInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Obx(() {
        return LoadingOverlay(
          isLoading: configService.isLoading,
          progressIndicator: ProgressAppComponent(),
          child: Scaffold(
            appBar: checkInService.checkInsDay.isEmpty
                ? null
                : AppBar(
                    bottom: PreferredSize(
                      preferredSize: Size(double.infinity, 0),
                      child: ToolbarAppComponent(
                        title: 'Check-in',
                        onPressedMenu: () {},
                        onPressedBack: () {
                          Get.offAndToNamed(RoutesApp.TABS_MENU_COLLABORATOR);
                        },
                      ),
                    ),
                  ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    buildHeader(),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
                      child: Column(
                        children: [
                          Obx(() {
                            String? nextCheckinLimit;

                            if (homeController.durationToNextCheckIn.value !=
                                null) {
                              if (homeController
                                      .durationToNextCheckIn
                                      .value!
                                      .inHours >
                                  0) {
                                nextCheckinLimit =
                                    "${homeController.durationToNextCheckIn.value!.inHours} hora(s)";
                              } else {
                                nextCheckinLimit =
                                    "${homeController.durationToNextCheckIn.value!.inMinutes} minuto(s)";
                              }
                            }

                            final checkIns = checkInService.checkInsDay;
                            if (checkIns.length == 2) {
                              return Container();
                            } else {
                              return Row(
                                children: [
                                  Expanded(
                                    child: ButtonAppComponent(
                                      label: nextCheckinLimit == null
                                          ? 'Fazer check-in'
                                          : "Aguarde $nextCheckinLimit para realizar a saída.",
                                      padding: EdgeInsetsGeometry.symmetric(
                                        horizontal: 10,
                                      ),
                                      borderRadius: 12,
                                      onPressed: nextCheckinLimit == null
                                          ? () async {
                                              bool connected =
                                                  await checkInService
                                                      .hasConnection();
                                              if (connected) {
                                                controller.validNextStep(
                                                  context: context,
                                                  onNextCheckInMotion: () {
                                                    toScreenCheckInMotion(
                                                      context,
                                                    );
                                                  },
                                                  onNextCheckInPhysic: () {
                                                    toScreenCheckInPhysical(
                                                      context,
                                                    );
                                                  },
                                                );
                                              } else {
                                                await SnackbarComponent.show(
                                                  context,
                                                  text:
                                                      'Sem conexão com a internet!',
                                                  textColor: Colors.white,
                                                  backgroundColor:
                                                      AppColor.danger,
                                                );
                                              }
                                            }
                                          : null,
                                    ),
                                  ),
                                ],
                              );
                            }
                          }),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: ButtonOutlineAppComponent(
                                  label: 'Adicionar na minha agenda',
                                  padding: EdgeInsetsGeometry.symmetric(
                                    horizontal: 10,
                                  ),
                                  borderRadius: 12,
                                  onPressed: () {
                                    controller.addScheduleCheckIn();
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: ButtonOutlineAppComponent(
                                  label: 'Ver histórico',
                                  padding: EdgeInsetsGeometry.symmetric(
                                    horizontal: 10,
                                  ),
                                  borderRadius: 12,
                                  onPressed: () {
                                    Get.toNamed(RoutesApp.HISTORICO);
                                  },
                                ),
                              ),
                            ],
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
      }),
    );
  }

  Widget buildHeader() {
    return Column(
      children: [
        SizedBox(height: 80),
        Center(child: Image.asset('assets/images/logo_app.png', width: 50)),
        Center(
          child: TextAppComponent(
            value: 'Como você',
            color: AppColor.pantone348C,
            fontWeight: FontWeight.w300,
            fontSize: 24,
            height: 0,
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextAppComponent(
                  value: 'se sente',
                  height: 0,
                  color: AppColor.pantone348C,
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
                TextAppComponent(
                  value: ' agora?',
                  height: 0,
                  color: AppColor.pantone348C,
                  fontSize: 24,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 20),
          child: Center(
            child: Column(
              children: [
                Obx(() {
                  final checkins = checkInService.checkInsDay;
                  if (checkins.isEmpty) {
                    return Column(
                      children: [
                        TextAppComponent(
                          value:
                              'Registre como você está se sentindo. Leva menos de 1 minuto e auxilia no acompanhamento do clima organizacional.',
                          textAlign: TextAlign.center,
                          fontWeight: FontWeight.w400,
                          color: AppColor.pantone7722C,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextAppComponent(
                              value: 'Saiba como  tratamos seus dados',
                              textAlign: TextAlign.center,
                              fontWeight: FontWeight.w400,
                              color: AppColor.pantone7722C,
                            ),
                            InkWell(
                              onTap: () {
                                controller.showPopupTermsCheckIn();
                              },
                              child: TextAppComponent(
                                value: ' clique aqui.',
                                textAlign: TextAlign.center,
                                fontWeight: FontWeight.w800,
                                color: AppColor.pantone7722C,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  } else {
                    return Container();
                  }
                }),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
          child: ProgressCheckInComponent(),
        ),
        SizedBox(height: 50),
      ],
    );
  }

  void toScreenCheckInMotion(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckInMotionStep(ctrl: controller),
      ),
    );
  }

  void toScreenCheckInPhysical(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckInPhysicStep(ctrl: controller),
      ),
    );
  }
}
