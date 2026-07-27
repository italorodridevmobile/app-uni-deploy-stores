import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/alerts/alert_message_screen_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/inputs/input_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/switch_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../controller/login.controller.dart';

class LoginPage extends GetView<LoginController> {
  final double ratePositionLogo = 0.40;

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.sizeOf(context).height;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColor.highlight8,
        body: SafeArea(
          child: SingleChildScrollView(
            controller: controller.scrollController,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    bottom: height * -ratePositionLogo,
                    child: Opacity(
                      opacity: 0.6,
                      child: Image.asset(
                        "assets/images/logo_alt_green_outline.png",
                      ),
                    ),
                  ),

                  Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          ValueListenableBuilder(
                            valueListenable: controller.currentTypeLogin,
                            builder: (context, int value, child) {
                              return Column(
                                children: [
                                  ClipPath(
                                    clipper: ClipperBackgroundLogin(
                                      angleDegrees: -80,
                                    ),
                                    child: Image.asset(
                                      height: 200,
                                      width: double.infinity,
                                      value == 0
                                          ? "assets/images/login_background.jpg"
                                          : "assets/images/login_background_coop.png",
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 45),
                                ],
                              );
                            },
                          ),
                          Container(
                            width: 100,
                            height: 100,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColor.highlight2,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: FittedBox(
                              fit: BoxFit.fill,
                              child: Image.asset("assets/images/logo_app.png"),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 16, left: 16),
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            TabBar(
                              dividerColor: AppColor.neutral2,
                              controller: controller.tabController,
                              labelColor: AppColor.pantone348C,
                              unselectedLabelColor: AppColor.pantone7722C,
                              indicatorColor: AppColor.pantone348C,
                              labelStyle: TextStyle(
                                fontFamily: AppFont.UnimedSans,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              tabs: const [
                                Tab(text: "Colaborador"),
                                Tab(text: "Gestão / Cooperado"),
                              ],
                            ),
                            const SizedBox(height: 12),
                            InputTextAppComponent(
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z0-9._-]'),
                                ),
                                TextInputFormatter.withFunction((
                                  oldValue,
                                  newValue,
                                ) {
                                  return newValue.copyWith(
                                    text: newValue.text.toLowerCase(),
                                  );
                                }),
                              ],
                              onTap: () {
                                Future.delayed(
                                  const Duration(milliseconds: 550),
                                ).then((val) {
                                  controller.scrollController.animateTo(
                                    controller
                                        .scrollController
                                        .position
                                        .maxScrollExtent,
                                    duration: Duration(milliseconds: 600),
                                    curve: Curves.fastOutSlowIn,
                                  );
                                });
                              },
                              textEditingController: controller.editUserCtrl,
                              labelText: "Usuário",
                              hintText: "Informe seu usuário",
                              onChanged: (value) {
                                controller.editUserCtrl.text = value
                                    .toLowerCase();
                                controller.errorEvent.value = null;
                              },
                              validator: (value) {
                                return !(controller.errorEvent.value != null &&
                                    value.isEmpty);
                              },
                            ),
                            SizedBox(height: 16),
                            InputTextAppComponent(
                              onTap: () {
                                Future.delayed(
                                  const Duration(milliseconds: 550),
                                ).then((val) {
                                  controller.scrollController.animateTo(
                                    controller
                                        .scrollController
                                        .position
                                        .maxScrollExtent,
                                    duration: Duration(milliseconds: 600),
                                    curve: Curves.fastOutSlowIn,
                                  );
                                });
                              },
                              textEditingController:
                                  controller.editPasswordCtrl,
                              textInputAction: TextInputAction.next,
                              labelText: "Senha",
                              obscureText: true,
                              hintText: "Informe sua senha",
                              onChanged: (value) {
                                controller.errorEvent.value = null;
                              },
                              validator: (value) {
                                return !(controller.errorEvent.value != null &&
                                    value.isEmpty);
                              },
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: GestureDetector(
                                    onTap: () {
                                      controller.showDialogForgetPassword(
                                        context,
                                      );
                                    },
                                    child: TextAppComponent(
                                      value: "Esqueci a senha",
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColor.pantone348C,
                                      fontFamily: AppFont.UnimedSans,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            ValueListenableBuilder(
                              valueListenable: controller.isLoading,
                              builder: (context, isLoading, child) {
                                return Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 120,
                                        child:
                                            controller.isLoading.value == true
                                            ? ProgressAppComponent()
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Expanded(
                                                    child: ButtonAppComponent(
                                                      label: "Entrar",
                                                      color:
                                                          AppColor.pantone382C,
                                                      textColor:
                                                          AppColor.secondary,
                                                      padding:
                                                          const EdgeInsets.all(
                                                            0,
                                                          ),
                                                      onPressed: () {
                                                        controller.loginForm();
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            ValueListenableBuilder(
                              valueListenable: controller.errorEvent,
                              builder: (context, String? error, child) {
                                if (error != null) {
                                  return AnimatedCrossFade(
                                    duration: const Duration(milliseconds: 550),
                                    firstCurve: Curves.easeInOut,
                                    secondCurve: Curves.easeInOut,
                                    crossFadeState:
                                        controller.errorEvent.value != null
                                        ? CrossFadeState.showFirst
                                        : CrossFadeState.showSecond,
                                    firstChild: Column(
                                      children: [
                                        AlertScreenApp(
                                          title: "Falha no login",
                                          description: [
                                            TextSpan(
                                              text: controller.errorEvent.value,
                                            ),
                                          ],
                                          theme: ThemeAlert.error,
                                          onPressedClosed: () {
                                            controller.errorEvent.value = null;
                                          },
                                        ),
                                        SizedBox(height: 20),
                                      ],
                                    ),
                                    secondChild: Container(),
                                  );
                                }

                                return Container();
                              },
                            ),
                            SizedBox(height: 8),
                            ValueListenableBuilder(
                              valueListenable: controller.isLoading,
                              builder: (context, isLoading, child) {
                                if (isLoading) {
                                  return Container();
                                } else {
                                  return FutureBuilder<bool>(
                                    future: controller
                                        .getStatusToggleBiometric(),
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        bool isEnabledBiometric =
                                            snapshot.data!;
                                        return buildToggleBiometric(
                                          isEnabledBiometric,
                                        );
                                      } else {
                                        return buildToggleBiometric(false);
                                      }
                                    },
                                  );
                                }
                              },
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),

                      Image.asset("assets/images/logo_unimedjp.png"),
                      SizedBox(height: 30),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildToggleBiometric(bool isEnabled) {
    return isEnabled == false
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextAppComponent(
                value: "Deseja usar biometria?",
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColor.pantone7722C,
                fontFamily: AppFont.UnimedSans,
              ),
              SizedBox(
                width: 150,
                child: Row(
                  children: [
                    TextAppComponent(
                      value: "Não",
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColor.pantone7722C,
                      fontFamily: AppFont.UnimedSans,
                    ),
                    SizedBox(width: 8),
                    SwitchAppComponent(
                      initialValue: isEnabled,
                      color: AppColor.pantone348C,
                      onChanged: (change) {
                        controller.enableBiometric();
                      },
                    ),
                    SizedBox(width: 8),
                    TextAppComponent(
                      value: "Sim",
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColor.pantone7722C,
                      fontFamily: AppFont.UnimedSans,
                    ),
                  ],
                ),
              ),
            ],
          )
        : TextButton(
            onPressed: () {
              controller.sendLoginWithBiometric();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    TextAppComponent(
                      value: "Entrar com biometria",
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColor.pantone7722C,
                      fontFamily: AppFont.UnimedSans,
                    ),
                    Lottie.asset(
                      'assets/animations/faceid_animation.json',
                      width: 45,
                    ),
                  ],
                ),
              ],
            ),
          );
  }
}

class ClipperBackgroundLogin extends CustomClipper<Path> {
  final double angleDegrees;

  ClipperBackgroundLogin({required this.angleDegrees});

  @override
  Path getClip(Size size) {
    final path = Path();

    double startX = 0;
    double startY = size.height - 60;
    double endX = size.width;
    double endY = size.height - 60;

    double distance = 100; // Tamanho da "força" da curva
    double angleRadians = angleDegrees * (pi / 180);

    double controlX = size.width / 2;
    double controlY =
        startY - distance * sin(angleRadians); // ângulo afeta a altura

    path.moveTo(startX, 0);
    path.lineTo(startX, startY);
    path.quadraticBezierTo(controlX, controlY, endX, endY);
    path.lineTo(endX, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}
