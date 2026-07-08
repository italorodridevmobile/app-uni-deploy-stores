import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/controller/conquest.controller.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/view/components/certificate_conquest.component.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/view/components/emblem_conquest.component.dart';
import 'package:app_colabora_unimedjp/app/modules/game/conquest/view/register_conquest.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/alerts/info_list_clear_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/tab_app.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/toolbars/toolbar_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../data/models/game/conquest.model.dart';
import '../../../../services/config.service.dart';
import '../../../collaborator/menu/view/menu_collaborator.dart';
import '../../../utils/components/progress_app.component.dart';

class ConquestPage extends GetView<ConquestController> {
  ConquestPage({super.key});

  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return LoadingOverlay(
        isLoading: configService.isLoading,
        progressIndicator: ProgressAppComponent(),
        child: Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppColor.pantone348C,
            onPressed: () {
              toScreenRegisterConquest(context);
            },
            child: const Icon(Icons.add, color: Colors.white,),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ToolbarAppComponent(
                    onPressedMenu: (showMenu),
                    title: 'Conquistas',
                  ),
                  const SizedBox(height: 30),
                  TabsAppComponent(
                    fontSize: 16,
                    titlesTabs: ['Emblemas', 'Certificados'],
                    contentTabs: [
                      ValueListenableBuilder(
                        valueListenable: controller.listEmblems,
                        builder: (context, List<ConquestModel> list, child) {
                          if (list.isNotEmpty) {
                            return EmblemConquestComponent(
                              listConquests: list,
                              controller: controller,
                            );
                          } else {
                            return message('Você ainda não possui emblemas.');
                          }
                        },
                      ),
                      ValueListenableBuilder(
                        valueListenable: controller.listCertificates,
                        builder: (context, List<ConquestModel> list, child) {
                          if (list.isNotEmpty) {
                            return CertificateConquestComponent(
                              listConquests: list,
                              controller: controller,
                            );
                          } else {
                            return message(
                              'Você ainda não possui certificados.',
                            );
                          }
                        },
                      ),
                    ],
                    onChangeIndex: (index) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget message(message) {
    return Obx(() {
      if (configService.isLoading == false) {
        return Center(child: InfoListClearAppComponent(message: message));
      } else {
        return Container();
      }
    });
  }

  showMenu(BuildContext context) {
    showBottomSheet(
      context: context,
      builder: (context) {
        return MenuCollaboratorPage();
      },
    );
  }

  void toScreenRegisterConquest(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterConquestPage()),
    );
  }
}
