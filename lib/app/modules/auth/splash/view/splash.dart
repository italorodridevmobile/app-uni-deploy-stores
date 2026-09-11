import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../utils/components/progress_app.component.dart';
import '../controller/splash.controller.dart';

class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    precacheImage(
      const AssetImage("assets/images/login_background.jpg"),
      context,
    );

    controller.initCountSplash();

    return Scaffold(
      backgroundColor: AppColor.pantone348C,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: 0.9,
            child: Container(
              decoration: const BoxDecoration(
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
                  Hero(
                    tag: "app_logo",
                    child: Image.asset(
                      "assets/images/logo_app.png",
                      width: 120,
                    ),
                  ),

                  const SizedBox(height: 24),

                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(fontSize: 32),
                      children: [
                        TextSpan(
                          text: "Colabora\n",
                          style: TextStyle(
                            height: 0.96,
                            fontWeight: FontWeight.w800,
                            color: AppColor.pantone382C,
                            fontFamily: AppFont.UnimedSlab,
                          ),
                        ),
                        const TextSpan(
                          text: "Unimed JP",
                          style: TextStyle(
                            height: 0.96,
                            color: Color(0xFFEEF4DA),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  ProgressAppComponent(),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Image.asset("assets/images/logo_unimedjp.png", width: 150),

                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
