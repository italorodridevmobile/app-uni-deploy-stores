import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../data/models/jobportal/professional_experience.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/button_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/experience_item_card.component.dart';

class CareerExperienceListPage extends GetView<JobPortalController> {
  const CareerExperienceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Experiência profissional',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: Obx(() => LoadingOverlay(
        progressIndicator: ProgressAppComponent(),
        isLoading: controller.isSavingExperience.value,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: controller.careerProfile,
                  builder: (context, CareerProfileModel? profile, __) {
                    final list =
                        profile?.experiencias ??
                        <ProfessionalExperienceModel>[];

                    if (list.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: 60),
                          InfoListClearAppComponent(
                            message:
                                'Você ainda não adicionou experiências profissionais.',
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
                        return ExperienceItemCardComponent(
                          data: item,
                          onEdit: () {
                            controller.startEditExperience(item);
                            Get.toNamed(RoutesApp.JOBPORTAL_EXPERIENCE_FORM);
                          },
                          onRemove: () => controller.removeExperience(item.id),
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
                    label: 'Adicionar experiência',
                    padding: const EdgeInsets.all(0),
                    onPressed: () {
                      controller.startAddExperience();
                      Get.toNamed(RoutesApp.JOBPORTAL_EXPERIENCE_FORM);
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
