import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../data/models/jobportal/education.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/education_item_card.component.dart';

class CareerEducationListPage extends GetView<JobPortalController> {
  const CareerEducationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Formação acadêmica',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingEducation.value,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: controller.careerProfile,
                  builder: (context, CareerProfileModel? profile, __) {
                    final list = profile?.formacoes ?? <EducationModel>[];

                    if (list.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: 60),
                          InfoListClearAppComponent(
                            message:
                                'Você ainda não adicionou formações acadêmicas.',
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = list[index];
                        return EducationItemCardComponent(
                          data: item,
                          onEdit: () {
                            controller.startEditEducation(item);
                            Get.toNamed(RoutesApp.JOBPORTAL_EDUCATION_FORM);
                          },
                          onRemove: () => controller.removeEducation(item.id),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ButtonAppComponent(
                    label: 'Adicionar formação',
                    padding: const EdgeInsets.all(0),
                    onPressed: () {
                      controller.startAddEducation();
                      Get.toNamed(RoutesApp.JOBPORTAL_EDUCATION_FORM);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }
}
