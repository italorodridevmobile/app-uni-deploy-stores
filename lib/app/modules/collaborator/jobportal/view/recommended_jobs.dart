import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../data/models/jobportal/recommended_job.model.dart';
import '../../../../routers/app_routers.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/locked_feature_overlay.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/jobportal.controller.dart';
import 'components/recommended_job_card.component.dart';

class RecommendedJobsPage extends GetView<JobPortalController> {
  const RecommendedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 0),
          child: ToolbarAppComponent(
            title: 'Vagas para você',
            showMenu: false,
            onPressedMenu: () {},
            onPressedBack: () => Get.back(),
          ),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.careerProfile,
        builder: (context, _, __) => LockedFeatureOverlayComponent(
          isLocked: !controller.isCareerProfileComplete,
          child: SafeArea(
            child: RefreshIndicator(
              color: AppColor.primary,
              onRefresh: controller.loadRecommendedJobs,
              child: Obx(() {
                if (controller.isLoadingRecommendedJobs.value) {
                  return const Center(child: ProgressAppComponent());
                }

                return ValueListenableBuilder(
                  valueListenable: controller.recommendedJobs,
                  builder: (context, List<RecommendedJobModel> list, __) {
                    if (list.isEmpty) {
                      return ListView(
                        children: [
                          const SizedBox(height: 60),
                          InfoListClearAppComponent(
                            message:
                                'Ainda não encontramos vagas compatíveis com seu perfil.',
                          ),
                        ],
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      children: [
                        TextAppComponent(
                          value:
                              'Com base no seu perfil profissional e nos seus interesses de carreira, encontramos estas oportunidades para você.',
                          fontSize: 13,
                          color: AppColor.neutral1,
                        ),
                        const SizedBox(height: 16),
                        ...list.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: RecommendedJobCardComponent(
                              data: item,
                              onTap: () {
                                controller.loadJobDetails(item.job.id!);
                                Get.toNamed(RoutesApp.JOBPORTAL_JOB_DETAILS);
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
