import 'dart:io';

import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:new_version_plus/new_version_plus.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/colors/colors.dart';
import '../components/button_app.component.dart';

class AppVersionChecker {
  static const String androidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.colabora.unimedjp';

  static const String iosStoreUrl =
      'https://apps.apple.com/br/app/colabora-unimedjp/id6758106817';

  static Future<void> checkVersion() async {
    final newVersion = NewVersionPlus(
      androidId: 'com.colabora.unimedjp',
      iOSId: '6758106817',
    );

    final status = await newVersion.getVersionStatus();

    if (status == null) return;

    if (status.canUpdate) {
      _showUpdateBottomSheet();
    }
  }

  static void _showUpdateBottomSheet() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Image.asset(
                    Platform.isAndroid
                        ? 'assets/images/playstore.png'
                        : 'assets/images/appstore.png',
                    width: 100,
                  ),
                  const SizedBox(height: 20),
                  TextAppComponent(
                    value: 'Nova atualização disponível',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 12),
                  TextAppComponent(
                    value:
                        'Existe uma nova versão do aplicativo disponível.\n'
                        'Atualize agora para continuar usando o app.',
                    fontSize: 16,
                    color: AppColor.pantone7722C,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ButtonAppComponent(
                          label: "Baixar nova versão",
                          color: AppColor.pantone382C,
                          textColor: AppColor.secondary,
                          padding: const EdgeInsets.all(0),
                          onPressed: () {
                            _openStore();
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static void showShareAppBottomSheet() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 24),
                  QrImageView(
                    data: Platform.isAndroid ? androidStoreUrl : iosStoreUrl,
                    version: QrVersions
                        .auto, 
                    size: 200.0, 
                  ),
                  const SizedBox(height: 20),
                  TextAppComponent(
                    value: 'Escaneie o QR-Code',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                    color: AppColor.pantone7722C,
                  ),
                  const SizedBox(height: 12),
                  TextAppComponent(
                    value:
                        'Compartilhe o app colabora com um colega de trabalho.',
                    fontSize: 16,
                    color: AppColor.pantone7722C,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ButtonAppComponent(
                          label: "Voltar",
                          color: AppColor.pantone348C,
                          textColor: Colors.white,
                          padding: const EdgeInsets.all(0),
                          onPressed: () {
                            Navigator.pop(Get.context!);
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> _openStore() async {
    final url = Platform.isAndroid ? androidStoreUrl : iosStoreUrl;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
