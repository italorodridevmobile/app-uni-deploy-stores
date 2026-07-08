import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../config/colors/colors.dart';
import '../../../../services/config.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/mydata.controller.dart';
import 'components/card_wallet.componet.dart';

class MyDataPage extends GetView<MyDataController> {
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();
  ValueNotifier<bool> isCopied = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        color: Colors.white,
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          appBar: AppBar(
            bottom: PreferredSize(
              preferredSize: Size(double.infinity, 0),
              child: ToolbarAppComponent(
                onPressedMenu: () {},
                showMenu: false,
                title: 'Meus dados',
              ),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: ValueListenableBuilder(
                  valueListenable: profileService.dataProfile,
                  builder: (context, data, child) {
                    if (data != null) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: TabsAppComponent(
                          fontSize: 16,
                          titlesTabs: ['Meus dados', 'QR-Code'],
                          contentTabs: [
                            CardWalletComponent(data: data),
                            buildQRCode(code: data.matricula.toString()),
                          ],
                          onChangeIndex: (index) {
                            if (index == 1) {
                              controller.closeModals();
                            }
                          },
                        ),
                      );
                    } else {
                      return Container();
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget buildQRCode({required String code}) {
    return Container(
      height: 800,
      margin: EdgeInsets.all(10),
      child: Column(
        children: [
          Icon(Icons.check, size: 45, color: AppColor.pantone382C),
          TextAppComponent(
            value: 'QR-Code gerado com sucesso!',
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: AppColor.pantone7722C,
          ),
          SizedBox(height: 8),
          TextAppComponent(
            value: 'Apresente este QR-Code caso necessário.',
            color: AppColor.mediumSecondary,
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Container(
              height: 300,
              width: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColor.pantone382C.withAlpha(60),
              ),
              child: Column(
                children: [
                  const Spacer(),
                  TextAppComponent(
                    value: removePrimaryLetter(code.toString()),
                    color: AppColor.pantone7722C,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                  QrImageView(
                    data: code, // The data to encode in the QR code
                    version: QrVersions
                        .auto, // Automatically determines the QR code version
                    size: 200.0, // The size of the QR code image
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: isCopied,
                    builder: (context, bool isCopiedEvent, child) {
                      return ButtonOutlineAppComponent(
                        label: isCopiedEvent
                            ? 'Copiado com sucesso!'
                            : 'Copiar número da matrícula',
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: removePrimaryLetter(code.toString()) ),
                          ).then((c) {
                            isCopied.value = true;
                            Future.delayed(
                              Duration(seconds: 3),
                            ).then((t) => isCopied.value = false);
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String removePrimaryLetter(String text) {
    if (text.isEmpty) return text;
    return text.substring(1);
  }
}
