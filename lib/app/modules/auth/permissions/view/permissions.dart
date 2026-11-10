import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../controller/permissions.controller.dart';

class PermissionsPage extends GetView<PermissionsController> {
  final double maxPercentSize = 0.66;

  const PermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    precacheImage(AssetImage("assets/images/login_background.jpg"), context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Color(0xFF069A5C),
        body: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: 0.9,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/unimed_bg.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        Image.asset("assets/images/logo_app.png", width: 45),
                        SizedBox(height: 20),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(fontSize: 32),
                            children: [
                              TextSpan(
                                text: "Colabora\n",
                                style: TextStyle(
                                  height: 0.96,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.pantone382C,
                                ),
                              ),
                              TextSpan(
                                text: "Unimed JP",
                                style: TextStyle(
                                  height: 0.96,
                                  fontSize: 16,
                                  color: Color(0xFFEEF4DA),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 30),
                        Obx(() {
                          return controller.loadContent.value == false
                              ? ProgressAppComponent()
                              : Container();
                        }),
                      ],
                    ),
                    Obx(() {
                      return AnimatedCrossFade(
                        crossFadeState: controller.loadContent.value
                            ? CrossFadeState.showFirst
                            : CrossFadeState.showSecond,
                        duration: const Duration(milliseconds: 950),
                        firstCurve: Curves.decelerate,
                        sizeCurve: Curves.linearToEaseOut,
                        secondChild: Container(),
                        firstChild: Column(
                          children: [
                            const SizedBox(height: 40),
                            Text(
                              "Precisamos da sua permissão",
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColor.pantone382C,
                                fontFamily: AppFont.UnimedSlab,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: Get.width * maxPercentSize,
                              child: Text(
                                "Para oferecer a melhor experiência, o app vai pedir acesso a:\n\n"
                                "• Notificações: avisos, campanhas de vacinação e exames.\n"
                                "• Câmera: foto cadastral, fotos de anúncios, documentos e código de barras.\n"
                                "• Agenda: lembretes de exames, vacinas e eventos.",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: 295,
                              height: 42,
                              child: ButtonAppComponent(
                                label: "Continuar",
                                padding: const EdgeInsets.all(0),
                                color: AppColor.pantone382C,
                                textColor: AppColor.secondary,
                                onPressed: () {
                                  controller.acceptPermissions();
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    SizedBox(height: 60),
                    Image.asset("assets/images/logo_unimedjp.png", width: 80),
                    SizedBox(height: 20),
                    Obx(() {
                        return Text(
                          "V. ${controller.configService.versionName.value}",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.pantone382C,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                        );
                      }
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
