import 'package:app_colabora_unimedjp/app/modules/utils/components/button_app.component.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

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
              Padding(
                padding: EdgeInsetsGeometry.only(left: 20, top: 8, bottom: 8),
                child: Row(
                  children: [
                    ButtonAppComponent(
                      padding: EdgeInsets.all(12),
                      label: 'Enviar cartão de vacina',
                      borderRadius: 16,
                      color: AppColor.pantone382C,
                      textColor: AppColor.pantone7722C,
                      onPressed: () {
                        controller.showInfoCardVaccines();
                      },
                    ),
                  ],
                ),
              ),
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

  bottomSheetMentalMed(BuildContext context) {
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: false,
      useSafeArea: false,
      backgroundColor: AppColor.neutral5,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextAppComponent(
                  value: 'Detalhes',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColor.pantone348C,
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Icon(Icons.close_outlined, color: AppColor.neutral1),
                ),
              ],
            ),
            Divider(color: AppColor.neutral3, height: 0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextAppComponent(
                  value: "Atualização de vacinas SSO",
                  color: AppColor.pantone7722C,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  fontFamily: AppFont.UnimedSlab,
                ),
                SizedBox(width: 8),
                Lottie.asset('assets/animations/vaccine_animation.json'),
              ],
            ),
            SizedBox(height: 8),
            TextAppComponent(
              value:
                  "Envie seu cartão de vacina para o whatsapp do SSO, assim podemos manter seu cartão de vacinas atualizado.",
              color: AppColor.pantone7722C,
              fontSize: 14,
              fontFamily: AppFont.UnimedSans,
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ButtonAppComponent(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                label: 'Enviar',
                onPressed: () {
                  controller.showInfoCardVaccines();
                },
              ),
            ),

            SizedBox(height: 100),
            Spacer(),
          ],
        ),
      ),
    );
  }
}
