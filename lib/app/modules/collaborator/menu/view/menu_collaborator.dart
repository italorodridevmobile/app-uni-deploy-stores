import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/app_version_check.dart';
import '../controller/menu.controller.dart';
import 'components/card_item_menu.component.dart';

class MenuCollaboratorPage extends GetView<MenuOptionsController> {
  final ProfileService profileService = Get.find<ProfileService>();
  MenuOptionsController ctrl = Get.put(MenuOptionsController());

  MenuCollaboratorPage({super.key});

  @override
  Widget build(BuildContext context) {
    ctrl.context = context;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Menu",
            showMenu: false,
          ),
        ),
      ),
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
                      valueListenable: profileService.dataProfile,
                      builder: (context, data, child) {
                        if (data != null) {
                          return SizedBox(
                            width: 250,
                            child: TextComponent(
                              value: data.nomeUsuario.toString(),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              fontFamily: AppFont.UnimedSlab,
                              color: AppColor.pantone348C,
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
                    CardItemMenuComponent(
                      label: 'FAQ',
                      description: 'Dúvidas sobre o app',
                      icon: Icons.chat_bubble_outline,
                      onPressed: () {
                        Get.toNamed(RoutesApp.FAQ);
                      },
                    ),
                    const SizedBox(height: 20),
                    CardItemMenuComponent(
                      label: 'Compatihar app',
                      description:
                          'Compartilhe o app com outros colaboradores.',
                      icon: Icons.share_outlined,
                      onPressed: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          AppVersionChecker.showShareAppBottomSheet();
                        });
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

  Future<void> openLink(url) async {
    await launchUrl(Uri.parse(url));
  }
}
