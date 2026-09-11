import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../data/models/collaborator/vaccine.model.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/error_screen.dart';
import '../../../utils/components/card_profile_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/vacinnes.controller.dart';
import 'components/card_vaccine.component.dart';

class ListVaccinesPage extends GetView<VacinnesController> {
  final ConfigService configService = Get.find<ConfigService>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            onPressedMenu: () {},
            title: "Cartão de Vacinas",
            showMenu: false,
            showBackButton: true,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.errorMessageLoadVaccines.value != null) {
            return Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
              child: ErrorScreen(
                title: controller.errorMessageLoadVaccines.value!,
                tryAgainFunction: () {
                  controller.getVaccines();
                },
              ),
            );
          }

          return Column(
            children: [
              CardProfileAppComponent(),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 33,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    TextAppComponent(
                      value: 'Vacinas',
                      fontFamily: AppFont.UnimedSlab,
                      fontWeight: FontWeight.w600,
                      color: AppColor.pantone348C,
                      fontSize: 20,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 33, right: 33),
                child: TextAppComponent(
                  value:
                      'Recomendamos a realização de consulta em uma unidade de saúde antes de tomar qualquer dose de vacina.',
                  color: AppColor.neutral1,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 10),
              Divider(height: 0, color: AppColor.neutral2),
              Expanded(
                child: Obx(() {
                  if (configService.isLoading) {
                    return ProgressAppComponent();
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ListView.builder(
                      itemCount: controller.vaccines.length,
                      itemBuilder: (context, index) {
                        VaccineModel data = controller.vaccines[index];

                        return CardVaccineComponent(
                          ctrl: controller,
                          data: data,
                          onAddMyCalendar: () {
                            controller.addMyCalendar(data);
                          },
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          );
        }),
      ),
    );
  }
}
