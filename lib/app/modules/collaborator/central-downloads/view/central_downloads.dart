import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/central_donwloads.controller.dart';
import 'components/card_central_download.component.dart';

class CentralDownloadsPage extends GetView<CentralDownloadsController> {
  final ConfigService configService = Get.find<ConfigService>();

  CentralDownloadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedBack: () {
              Get.back();
            },
            onPressedMenu: () {},
            title: "Central de downloads",
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 30),
              Center(
                child: TextAppComponent(
                  value: 'Central de downloads',
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSlab,
                  fontSize: 24,
                  color: AppColor.pantone348C,
                ),
              ),
              SizedBox(height: 30),
              TabsAppComponent(
                fontSize: 16,
                titlesTabs: [
                  'Formulários',
                  'Cartilhas',
                  'Acordos Coletivos',
                  'Manuais',
                ],
                contentTabs: [
                  buildListDownloads(),
                  buildListDownloads(),
                  buildListDownloads(),
                  buildListDownloads(),
                ],
                onChangeIndex: (index) {
                  if (index == 0) {
                    controller.getFormularios();
                  } else if (index == 1) {
                    controller.getCartilhas();
                  } else if (index == 2) {
                    controller.getAcordosColetivos();
                  } else if (index == 3) {
                    controller.getManuais();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  buildListDownloads() {
    return Column(
      children: [
        Divider(height: 0, color: AppColor.neutral2),
        SizedBox(
          height: 600,
          child: ValueListenableBuilder(
            valueListenable: controller.listCentralDownloads,
            builder: (context, items, child) {
              return items.isNotEmpty
                  ? ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return CardCentralDownloadComponent(data: item);
                      },
                    )
                  : Obx(() {
                      final isLoading = configService.isLoading;
                      return Padding(
                        padding: EdgeInsetsGeometry.all(10),
                        child: isLoading
                            ? ProgressAppComponent()
                            : InfoListClearAppComponent(
                                message: 'Nenhum dado para exibir.',
                              ),
                      );
                    });
            },
          ),
        ),
        Divider(height: 0, color: AppColor.neutral2),
      ],
    );
  }
}
