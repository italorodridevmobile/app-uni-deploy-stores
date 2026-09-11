import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/snackbar_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/progress_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/checkin.services.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../controller/historic.controller.dart';
import 'historic_emotional.dart';
import 'historic_physical.dart';

class HistoricPage extends GetView<HistoricController> {
  final ConfigService configService = Get.find<ConfigService>();
  final CheckInsService checkInService = Get.find<CheckInsService>();

  HistoricPage({super.key});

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
                  onPressedBack: () {
                    Get.offAndToNamed(RoutesApp.CHECKIN);
                  },
                  onPressedMenu: () {},
                  title: 'Histórico',
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsetsGeometry.all(25),
                  child: Column(
                    children: [
                      SizedBox(height: 100),
                      TextComponent(
                        textAlign: TextAlign.center,
                        fontSize: 24,
                        color: AppColor.pantone348C,
                        fontFamily: AppFont.UnimedSlab,
                        value: 'Acompanhe seu \n bem-estar',
                      ),
                      TextComponent(
                        textAlign: TextAlign.center,
                        color: AppColor.pantone7722C,
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                        value:
                            'Confira como seu bem-estar físico e \n emocional tem variado ao longo dos dias.\n Conhecer seu ritmo é o primeiro passo \n para cuidar melhor de você.',
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ButtonAppComponent(
                              label: 'Histórico emocional',
                              padding: EdgeInsetsGeometry.symmetric(
                                horizontal: 10,
                              ),
                              borderRadius: 12,
                              onPressed: () async {
                                await checkInService.getHistoricMonth(
                                  onSuccess: () {
                                    showHistoricMotion(context);
                                  },
                                  onError: () async {
                                    await SnackbarAppComponent.show(
                                      context,
                                      text:
                                          'Estamos processando seus checkins, volte mais tarde',
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ButtonAppComponent(
                              label: 'Histórico físico',
                              padding: EdgeInsetsGeometry.symmetric(
                                horizontal: 10,
                              ),
                              borderRadius: 12,
                              onPressed: () async {
                                await checkInService.getHistoricMonth(
                                  onSuccess: () {
                                    showHistoricPhysic(context);
                                  },
                                  onError: () async {
                                    await SnackbarAppComponent.show(
                                      context,
                                      text:
                                          'Estamos processando seus check-ins, volte mais tarde',
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  void showHistoricPhysic(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoricPhysical(ctrl: controller),
      ),
    );
  }

  void showHistoricMotion(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoricEmotional(ctrl: controller),
      ),
    );
  }
}
