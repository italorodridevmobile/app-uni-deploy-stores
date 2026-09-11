import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/faq.controller.dart';
import 'components/card_faq.component.dart';

class FaqPage extends GetView<FaqController> {
  final ConfigService configService = Get.find<ConfigService>();

  FaqPage({super.key});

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
            title: "FAQ",
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 30),
            Center(child: Image.asset('assets/images/logo_faq.png')),
            Center(
              child: TextAppComponent(
                value: 'Pergunta \nfrequentes',
                textAlign: TextAlign.center,
                fontFamily: AppFont.UnimedSlab,
                fontSize: 24,
                color: AppColor.pantone348C,
              ),
            ),
            SizedBox(height: 30),
            Divider(height: 0, color: AppColor.neutral2),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: controller.listFAQs,
                builder: (context, items, child) {
                  return items.isNotEmpty
                      ? ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return CardFaqComponent(data: item);
                          },
                        )
                      : Obx(() {
                          final isLoading = configService.isLoading;
                          return Padding(
                            padding: EdgeInsetsGeometry.all(10),
                            child: isLoading
                                ? ProgressAppComponent()
                                : InfoListClearAppComponent(
                                    message:
                                        'Respostas indisponíveis no momento.',
                                  ),
                          );
                        });
                },
              ),
            ),
            Divider(height: 0, color: AppColor.neutral2),
          ],
        ),
      ),
    );
  }
}
