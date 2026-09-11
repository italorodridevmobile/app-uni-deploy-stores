import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/exam.model.dart';
import '../../../../services/config.service.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/card_profile_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/exams.controller.dart';
import 'components/card_item_menu_exams.component.dart';
import 'detail_exams.dart';

class ExamsPage extends GetView<ExamsController> {
  final ConfigService configService = Get.find<ConfigService>();
  final ProfileService profileService = Get.find<ProfileService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Exames",
            showMenu: false,
            showBackButton: true,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            CardProfileAppComponent(),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 33, vertical: 15),
              child: Row(
                children: [
                  TextAppComponent(
                    value: 'Histórico',
                    fontFamily: AppFont.UnimedSlab,
                    fontWeight: FontWeight.w600,
                    color: AppColor.pantone348C,
                    fontSize: 20,
                  ),
                ],
              ),
            ),
            Divider(height: 0, color: AppColor.neutral2),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: controller.listExams,
                builder: (context, items, child) {
                  return items.isNotEmpty
                      ? ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return CardItemMenuExamsComponent(
                              data: item,
                              onPressed: () {
                                showDetail(context, item);
                              },
                            );
                          },
                        )
                      : Obx(() {
                          final isLoading = configService.isLoading;
                          return isLoading
                              ? ProgressAppComponent()
                              : SizedBox(
                                  height: 500,
                                  child: Padding(
                                    padding: EdgeInsetsGeometry.all(10),
                                    child: ErrorScreen(
                                      showButtonBack: false,
                                      title:
                                          'Não foi possível carregar seu perfil.',
                                      tryAgainFunction: () {
                                        controller.getExams();
                                      },
                                    ),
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

  void showDetail(BuildContext context, ExamModel data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailExams(ctrl: controller, data: data),
      ),
    );
  }
}
