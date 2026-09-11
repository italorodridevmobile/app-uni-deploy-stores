import 'package:app_colabora_unimedjp/app/modules/game/checkin/view/checkin_physic.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/alert_toast_screen_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/checkin.controller.dart';
import 'components/check_motion.component.dart';

class CheckInMotionStep extends StatefulWidget {
  CheckInController ctrl;

  CheckInMotionStep({super.key, required this.ctrl});

  @override
  State<CheckInMotionStep> createState() => _CheckInMotionStepState();
}

class _CheckInMotionStepState extends State<CheckInMotionStep> {
  final ConfigService configService = Get.find<ConfigService>();
  int indexCheck = 0;
  bool isShowError = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Obx(() {
        return LoadingOverlay(
          isLoading: configService.isLoading,
          progressIndicator: ProgressAppComponent(),
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: Size(double.infinity, 0),
                child: ToolbarAppComponent(
                  title: 'Check-in',
                  onPressedMenu: () {},
                ),
              ),
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.symmetric(vertical: 120),
                    child: Column(
                      children: [
                        Center(
                          child: TextAppComponent(
                            value: 'Como você está ',
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w300,
                            fontSize: 24,
                            height: 0,
                          ),
                        ),
                        Center(
                          child: Padding(
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: 30,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextAppComponent(
                                  value: 'emocionalmente',
                                  height: 0,
                                  color: AppColor.pantone348C,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 24,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Center(
                          child: TextAppComponent(
                            value: 'agora?',
                            color: AppColor.pantone348C,
                            fontWeight: FontWeight.w300,
                            fontSize: 24,
                            height: 0,
                          ),
                        ),
                        SizedBox(height: 10),
                        Padding(
                          padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
                          child: CheckMotionComponent(
                            onCheck: (index) {
                              indexCheck = index + 1;
                              widget.ctrl.setStatusCheckInMotion(indexCheck);
                              setState(() {});
                            },
                          ),
                        ),
                        indexCheck == 0 && isShowError == true
                            ? Padding(
                                padding: EdgeInsetsGeometry.all(30),
                                child: AlertToastScreenAppComponent(
                                  message:
                                      'Selecione uma das opções \nacima antes de continuar.',
                                  onClose: () {
                                    isShowError = false;
                                    setState(() {});
                                  },
                                ),
                              )
                            : SizedBox(height: 30),
                        SizedBox(height: 10),
                        Padding(
                          padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ButtonAppComponent(
                                      label: 'Continuar',
                                      padding: EdgeInsetsGeometry.symmetric(
                                        horizontal: 10,
                                      ),
                                      borderRadius: 12,
                                      onPressed: () {
                                        if (indexCheck != 0) {
                                          toScreenCheckInPhysical(context);
                                        } else {
                                          isShowError = true;
                                          setState(() {});
                                        }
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
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  void toScreenCheckInPhysical(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckInPhysicStep(ctrl: widget.ctrl),
      ),
    );
  }
}
