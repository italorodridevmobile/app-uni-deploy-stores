import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../controller/jobportal.controller.dart';

class ApplicationSuccessPage extends GetView<JobPortalController> {
  const ApplicationSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColor.pantone382C.withAlpha(40),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: AppColor.pantone348C,
                  size: 56,
                ),
              ),
              const SizedBox(height: 24),
              TextAppComponent(
                value: 'Candidatura enviada com sucesso!',
                textAlign: TextAlign.center,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFamily: AppFont.UnimedSlab,
                color: AppColor.pantone7722C,
              ),
              const SizedBox(height: 10),
              TextAppComponent(
                value:
                    'Você poderá acompanhar todas as etapas do processo seletivo em Minhas Candidaturas.',
                textAlign: TextAlign.center,
                fontSize: 14,
                color: AppColor.neutral1,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ButtonAppComponent(
                  label: 'Ver minhas candidaturas',
                  padding: const EdgeInsets.all(0),
                  onPressed: () =>
                      Get.offNamed(RoutesApp.JOBPORTAL_APPLICATIONS),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ButtonOutlineAppComponent(
                  label: 'Voltar para Minha Carreira',
                  padding: const EdgeInsets.all(0),
                  onPressed: () => Get.offNamed(RoutesApp.JOBPORTAL_HOME),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
