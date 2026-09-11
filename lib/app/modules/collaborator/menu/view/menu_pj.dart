import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/mentalmed.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/text_app.component.dart';
import '../../home/controller/routes_menu.dart';
import '../../home/view/components/list_menu_home.component.dart';
import '../controller/menu.controller.dart';
import '../enums/type_menu_coop.enum.dart';
import 'components/card_item_menu.component.dart';

class MenuPJPage extends GetView<MenuOptionsController> {
  final ProfileService profileService = Get.find<ProfileService>();
  MenuOptionsController ctrl = Get.put(MenuOptionsController());

  MenuPJPage({super.key});

  @override
  Widget build(BuildContext context) {
    ctrl.context = context;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 20, left: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: profileService.dataProfileCoop,
                      builder: (context, data, child) {
                        if (data != null) {
                          return SizedBox(
                            width: 250,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextComponent(
                                  value: data.nomeUsuario.toString(),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone348C,
                                ),
                                TextComponent(
                                  value: data.cargo.toString(),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppFont.UnimedSlab,
                                  color: AppColor.pantone7722C,
                                ),
                              ],
                            ),
                          );
                        } else {
                          return TextComponent(
                            value: 'Menu',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: AppFont.UnimedSlab,
                            color: AppColor.pantone348C,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    for (var data in RoutesMenu.cooperados)
                      CardItemMenuComponent(
                        label: data.title,
                        description: data.subtitle,
                        icon: data.icon,
                        onPressed: () {
                          validTypeRouter(context: context, data: data);
                        },
                      ),
                    const SizedBox(height: 20),
                    CardItemMenuComponent(
                      label: 'Sair',
                      description: '',
                      icon: Icons.exit_to_app,
                      onPressed: () {
                        ctrl.showAlertSignOut();
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            openLink(
                              'https://termo-uso-colabora.unimedjp.com.br/termos-colaborajp',
                            );
                          },
                          child: TextAppComponent(
                            textAlign: TextAlign.left,
                            value: 'Termos de Uso e Privacidade',
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    Obx(() {
                      return TextComponent(
                        value:
                            "V. ${controller.configService.versionName.value}",
                        color: AppColor.neutral2,
                        fontSize: 16,
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  validTypeRouter({required BuildContext context, required CardModel data}) {
    final MentalMedService mentalMedService = Get.find<MentalMedService>();
    if (TypeMenuCoopEnum.MENTAL_MED == data.type) {
      mentalMedService.callWhatsapp(data.title.toString());
    } else if (TypeMenuCoopEnum.LINK == data.type) {
      openLink(data.router);
    } else if (TypeMenuCoopEnum.PDF == data.type) {
      toPreviewPDF(context, data.title, data.router, true);
    } else if (TypeMenuCoopEnum.ROUTER == data.type) {
      Get.toNamed(data.router);
    }
  }
}
